package lesson_02_variables

import "core:testing"

// 混合复习：变量交换、类型推断与字符串字节访问。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	x, y := 10, 3
	testing.expect_value(t, x / y, 0) // FILL_ME_IN
	testing.expect_value(t, x % y, 0) // FILL_ME_IN
	testing.expect_value(t, type_of(x) == int, false) // FILL_ME_IN

	a, b := 1, 2
	a, b = b, a
	testing.expect_value(t, a, 0) // FILL_ME_IN
	testing.expect_value(t, b, 0) // FILL_ME_IN

	text := "Odin"
	testing.expect_value(t, len(text), 0) // FILL_ME_IN
	testing.expect_value(t, text[0] == u8('O'), false) // FILL_ME_IN
}
