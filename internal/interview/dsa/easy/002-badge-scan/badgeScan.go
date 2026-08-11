package badgescan

type badge string

func badgeScan(badges []badge) (badge, bool) {
	if badges == nil || len(badges) < 2 {
		return "", false
	}

	// Set of previously seen badges, exit when scanning a badge that has
	// previously been seen
	seenBadges := make(map[badge]struct{})

	for _, scannedBadge := range badges {
		_, found := seenBadges[scannedBadge]
		if found {
			return scannedBadge, true
		}

		seenBadges[scannedBadge] = struct{}{}
	}

	return "", false
}
