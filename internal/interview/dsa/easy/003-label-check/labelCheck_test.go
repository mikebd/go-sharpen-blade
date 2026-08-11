package labelcheck

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

func Test_stripAndLower(t *testing.T) {
	t.Parallel()

	tests := []struct {
		label label
		want  label
	}{
		{"abcDef", "abcdef"},
		{"= abcDef!7", "abcdef7"},
	}
	for _, tt := range tests {
		t.Run(tt.label, func(t *testing.T) {
			t.Parallel()

			if got := stripAndLower(tt.label); got != tt.want {
				t.Errorf("stripAndLower() = %v, want %v", got, tt.want)
			}
		})
	}
}

func Test_isValidlabel(t *testing.T) {
	t.Parallel()

	tests := []struct {
		label label
		want  bool
	}{
		{"", true},
		{"-", true},
		{"x", true},
		{"xX", true},
		{"xaX", true},
		{"2a2", true},
		{"bl1ahha1lb", true},
		{"Blah-Halb", true},
		{"Biah-Halb", false},
	}
	for _, tt := range tests {
		t.Run(tt.label, func(t *testing.T) {
			t.Parallel()

			if got := isValidlabel(tt.label); got != tt.want {
				assert.Equal(t, tt.want, got, "isValidLabel()")
			}
		})
	}
}
