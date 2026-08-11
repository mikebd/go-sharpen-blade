package badgescan

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

func Test_badgeScan(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name       string
		badges     []badge
		wantResult result
	}{
		{"first", []badge{"A1", "B2", "C3", "A1"}, result{badge: "A1", found: true, firstScanPosition: 0, repeatPosition: 3}},
		{"no_match", []badge{"A1", "B2", "C3"}, result{firstScanPosition: -1, repeatPosition: -1}},
		{"nil", nil, result{firstScanPosition: -1, repeatPosition: -1}},
		{"empty", []badge{}, result{firstScanPosition: -1, repeatPosition: -1}},
		{"multiple_repeats", []badge{"A1", "B2", "B2", "A1"}, result{badge: "B2", found: true, firstScanPosition: 1, repeatPosition: 2}},
		{"repeat_at_end", []badge{"X1", "Y2", "Z3", "X1"}, result{badge: "X1", found: true, firstScanPosition: 0, repeatPosition: 3}},
		{"consecutive_repeats", []badge{"A1", "A1", "B2", "B2"}, result{badge: "A1", found: true, firstScanPosition: 0, repeatPosition: 1}},
		{"found_empty", []badge{"A1", "", "C3", ""}, result{found: true, firstScanPosition: 1, repeatPosition: 3}},
		{"case_sensitive", []badge{"A1", "a1", "C3", "A1"}, result{badge: "A1", found: true, firstScanPosition: 0, repeatPosition: 3}},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			gotResult := badgeScan(tt.badges)
			assert.Equal(t, tt.wantResult, gotResult, "badgeScan() result")
		})
	}
}
