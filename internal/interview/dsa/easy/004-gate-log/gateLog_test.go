package gatelog

import "testing"

func Test_isValidGateLog(t *testing.T) {
	tests := []struct {
		log  string
		want bool
	}{
		{"", true},
		{" ", false},
		{"()", true},
		{"((", false},
		{"(}", false},
		{"}{", false},
		{"[]", true},
		{"{}", true},
		{"{a}", false},
		{"aa", false},
		{"{()}", true},
		{"{()", false},
		{"{([])}", true},
		{"{([][])}", true},
		{"{([][]{})}", true},
		{"{([][]({)})}", false},
	}
	for _, tt := range tests {
		t.Run(tt.log, func(t *testing.T) {
			if got := isValidGateLog(tt.log); got != tt.want {
				t.Errorf("isValidGateLog() = %v, want %v", got, tt.want)
			}
		})
	}
}
