package badgescan

type badge string

func badgeScan(badges []badge) (badge, int, bool) {
	if badges == nil || len(badges) < 2 {
		return "", -1, false
	}

	// Set of previously seen badges, exit when scanning a badge that has
	// previously been seen
	seenBadges := make(map[badge]struct{})

	for position, scannedBadge := range badges {
		_, found := seenBadges[scannedBadge]
		if found {
			return scannedBadge, position, true
		}

		seenBadges[scannedBadge] = struct{}{}
	}

	return "", -1, false
}
