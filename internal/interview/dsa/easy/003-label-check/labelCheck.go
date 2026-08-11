package labelcheck

import "strings"

type label = string

func isValidlabel(label label) bool {
	stripped := stripAndLower(label)
	if len(stripped) == 0 {
		return true
	}

	backOffset := 0
	if len(stripped)%2 == 1 {
		backOffset = 1
	}

	middle := len(stripped) / 2
	front := stripped[0:middle]
	back := stripped[middle+backOffset : len(stripped)]

	for i := range middle {
		if front[i] != back[middle-i-1] {
			return false
		}
	}

	return true
}

// stripAndLower removes invalid characters and normalizes the
// result to lowercase.  Accepted characters are [A-Za-z0-9].
// Input is expected to be printable ASCII only.
func stripAndLower(label label) label {
	lowerLabel := strings.ToLower(label)
	result := make([]rune, 0, len(lowerLabel))

	for _, char := range lowerLabel {
		if (char >= 'a' && char <= 'z') ||
			(char >= '0' && char <= '9') {
			result = append(result, char)
		}
	}

	return string(result)
}
