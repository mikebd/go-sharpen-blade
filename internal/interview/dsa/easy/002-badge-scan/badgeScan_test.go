package badgescan

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

func Test_badgeScan(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		badges    []badge
		wantBadge badge
		wantFound bool
	}{
		{"first", []badge{"A1", "B2", "C3", "A1"}, "A1", true},
		{"none", []badge{"A1", "B2", "C3"}, "", false},
		{"empty", []badge{}, "", false},
		{"multiple_repeats", []badge{"A1", "B2", "B2", "A1"}, "B2", true},
		{"repeat_at_end", []badge{"X1", "Y2", "Z3", "X1"}, "X1", true},
		{"consecutive_repeats", []badge{"A1", "A1", "B2", "B2"}, "A1", true},
		{"found_empty", []badge{"A1", "", "C3", ""}, "", true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			gotBadge, gotFound := badgeScan(tt.badges)
			assert.Equal(t, tt.wantBadge, gotBadge, "badgeScan() badge")
			assert.Equal(t, tt.wantFound, gotFound, "badgeScan() found")
		})
	}
}
