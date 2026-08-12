package cartonlimit

type count int
type weight int

func hasPairEqualToLimit(weights []weight, limit weight) bool {
	if len(weights) == 0 {
		return false
	}

	weightCounts := make(map[weight]count, len(weights))

	for _, w := range weights {
		if w > limit {
			continue
		}

		c, found := weightCounts[w]
		if found {
			weightCounts[w] = c + 1
		} else {
			weightCounts[w] = 1
		}
	}

	for w, c := range weightCounts {
		if c > 1 && w+w == limit {
			return true
		}

		for w2, _ := range weightCounts {
			if w == w2 && c == 1 {
				// a carton may not pair with itself
				continue
			}

			if w == limit && w2 == 0 {
				return true
			}

			if w+w2 == limit {
				return true
			}
		}
	}

	return false
}
