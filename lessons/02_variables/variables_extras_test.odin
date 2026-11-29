package lesson_02_variables

import "core:testing"

// 公案 7：多重赋值与空白标识符。右侧全部求值后才写入左侧，因此
// a, b = b, a 可以交换；_ 表示“丢弃这个值”。
pair :: proc() -> (number: int, word: string) {
	return 7, "seven"
}

@(test)
test_multiple_assignment_and_blank :: proc(t: ^testing.T) {
	a, b := 1, 2
	a, b = b, a
	testing.expect_value(t, a, 0) // FILL_ME_IN
	testing.expect_value(t, b, 0) // FILL_ME_IN

	number, _ := pair()
	testing.expect_value(t, number, 0) // FILL_ME_IN
	_, word := pair()
	testing.expect_value(t, word, "") // FILL_ME_IN

	sum := 0
	values := []int{3, 4, 5}
	for value, _ in values {
		sum += value
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	// 先声明，后赋值；右侧可以引用旧值。
	x: int
	y: int
	x, y = 10, x + 1
	testing.expect_value(t, x, 0) // FILL_ME_IN
	testing.expect_value(t, y, 0) // FILL_ME_IN
}
