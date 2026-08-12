package gatelog

func isValidGateLog(log string) bool {
	if len(log) == 0 {
		return true
	}

	if len(log)%2 == 1 {
		return false
	}

	activity := make([]rune, 0, len(log))

	for _, l := range log {
		switch {
		case isEntrance(l):
			activity = append(activity, l)

		case isExit(l):
			if len(activity) == 0 || !isMatching(activity[len(activity)-1], l) {
				return false
			}
			activity = activity[0 : len(activity)-1]

		default:
			return false
		}

	}

	return len(activity) == 0
}

func isMatching(entrance, exit rune) bool {
	switch {
	case entrance == '(' && exit == ')':
		return true

	case entrance == '{' && exit == '}':
		return true

	case entrance == '[' && exit == ']':
		return true

	default:
		return false
	}
}

func isEntrance(r rune) bool {
	if r == '(' || r == '{' || r == '[' {
		return true
	}

	return false
}

func isExit(r rune) bool {
	if r == ')' || r == '}' || r == ']' {
		return true
	}

	return false
}
