package cartonlimit

import "testing"

func Test_hasPairEqualToLimit(t *testing.T) {
	tests := []struct {
		name    string
		weights []weight
		limit   weight
		want    bool
	}{
		{
			name:    "empty list",
			weights: nil,
			limit:   10,
			want:    false,
		},
		{
			name:    "one carton cannot form a pair",
			weights: []weight{5},
			limit:   10,
			want:    false,
		},
		{
			name:    "example pair exists",
			weights: []weight{4, 9, 2},
			limit:   11,
			want:    true,
		},
		{
			name:    "equal weights from separate cartons form a pair",
			weights: []weight{3, 3},
			limit:   6,
			want:    true,
		},
		{
			name:    "a carton cannot be reused",
			weights: []weight{5, 1},
			limit:   10,
			want:    false,
		},
		{
			name:    "pair uses two non-adjacent cartons",
			weights: []weight{1, 8, 4, 7},
			limit:   12,
			want:    true,
		},
		{
			name:    "pair is found regardless of order",
			weights: []weight{9, 2, 4},
			limit:   11,
			want:    true,
		},
		{
			name:    "carton equal to limit can pair with zero",
			weights: []weight{0, 11},
			limit:   11,
			want:    true,
		},
		{
			name:    "carton equal to limit can pair with zero",
			weights: []weight{11, 0},
			limit:   11,
			want:    true,
		},
		{
			name:    "carton equal to limit can be part of another pair",
			weights: []weight{11, 4, 7},
			limit:   11,
			want:    true,
		},
		{
			name:    "single carton equal to limit is not enough",
			weights: []weight{11, 2},
			limit:   11,
			want:    false,
		},
		{
			name:    "two zero-weight cartons meet zero limit",
			weights: []weight{0, 0},
			limit:   0,
			want:    true,
		},
		{
			name:    "one zero-weight carton cannot be reused",
			weights: []weight{0},
			limit:   0,
			want:    false,
		},
		{
			name:    "zero limit has no pair with positive cartons",
			weights: []weight{0, 1, 2},
			limit:   0,
			want:    false,
		},
		{
			name:    "no pair reaches limit",
			weights: []weight{2, 4, 6},
			limit:   20,
			want:    false,
		},
		{
			name:    "cartons over the limit do not form a pair",
			weights: []weight{12, 13, 20},
			limit:   10,
			want:    false,
		},
		{
			name:    "one valid pair among irrelevant cartons",
			weights: []weight{20, 6, 2, 15, 8},
			limit:   10,
			want:    true,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := hasPairEqualToLimit(tt.weights, tt.limit); got != tt.want {
				t.Errorf("hasPairEqualToLimit(%v, %d) = %v, want %v", tt.weights, tt.limit, got, tt.want)
			}
		})
	}
}
