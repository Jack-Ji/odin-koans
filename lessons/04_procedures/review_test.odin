package lesson_04_procedures

import "core:testing"

review_divmod :: proc(a, b: int) -> (int, int) {
	return a / b, a % b
}

review_sum :: proc(values: ..int) -> int {
	total := 0
	for value in values {
		total += value
	}
	return total
}

// 混合复习：多返回值、可变参数与过程值。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	q, r := review_divmod(17, 5)
	testing.expect_value(t, q, 0) // FILL_ME_IN
	testing.expect_value(t, r, 0) // FILL_ME_IN
	testing.expect_value(t, review_sum(1, 2, 3), 0) // FILL_ME_IN

	add :: proc(a, b: int) -> int {
		return a + b
	}
	op := add
	testing.expect_value(t, op(2, 5), 0) // FILL_ME_IN
}
