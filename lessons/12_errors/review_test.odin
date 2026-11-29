package lesson_12_errors

import "core:testing"

review_digit :: proc(text: string) -> (value: int, ok: bool) {
	if len(text) != 1 || text[0] < '0' || text[0] > '9' {
		return 0, false
	}
	return int(text[0] - '0'), true
}

// 混合复习：comma-ok、or_else 与错误分支。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, review_digit("7") or_else 0, 0) // FILL_ME_IN
	value, ok := review_digit("x")
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, value, 0) // FILL_ME_IN

	fallback := review_digit("?") or_else 42
	testing.expect_value(t, fallback, 0) // FILL_ME_IN
}
