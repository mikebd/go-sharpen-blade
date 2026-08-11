package badgescan

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

func Test_badgeScan(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name         string
		badges       []badge
		wantBadge    badge
		wantPosition int
		wantFound    bool
	}{
		{"first", []badge{"A1", "B2", "C3", "A1"}, "A1", 3, true},
		{"none", []badge{"A1", "B2", "C3"}, "", -1, false},
		{"empty", []badge{}, "", -1, false},
		{"multiple_repeats", []badge{"A1", "B2", "B2", "A1"}, "B2", 2, true},
		{"repeat_at_end", []badge{"X1", "Y2", "Z3", "X1"}, "X1", 3, true},
		{"consecutive_repeats", []badge{"A1", "A1", "B2", "B2"}, "A1", 1, true},
		{"found_empty", []badge{"A1", "", "C3", ""}, "", 3, true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			t.Parallel()

			gotBadge, gotPosition, gotFound := badgeScan(tt.badges)
			assert.Equal(t, tt.wantBadge, gotBadge, "badgeScan() badge")
			assert.Equal(t, tt.wantPosition, gotPosition, "badgeScan() position")
			assert.Equal(t, tt.wantFound, gotFound, "badgeScan() found")
		})
	}
}
