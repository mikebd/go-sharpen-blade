package badgescan

type badge string

type result struct {
	badge             badge
	found             bool
	firstScanPosition int // zero-based, -1 if not found
	repeatPosition    int // zero-based, -1 if not found
}

var notFound = result{
	firstScanPosition: -1,
	repeatPosition:    -1,
}

func badgeScan(badges []badge) result {
	if badges == nil || len(badges) < 2 {
		return notFound
	}

	seenBadges := make(map[badge]int)

	for position, scannedBadge := range badges {
		firstScanPosition, found := seenBadges[scannedBadge]
		if found {
			return result{scannedBadge, true, firstScanPosition, position}
		}

		seenBadges[scannedBadge] = position
	}

	return notFound
}
