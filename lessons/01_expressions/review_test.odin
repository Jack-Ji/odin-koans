package lesson_01_expressions

import "core:testing"
import "core:unicode/utf8"

// 混合复习：运算符、整数除法、UTF-8 字节长度与 rune 数量。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, 2 + 3 * 4, 0) // FILL_ME_IN
	testing.expect_value(t, 7 / 2, 0) // FILL_ME_IN
	testing.expect_value(t, -7 %% 2, 0) // FILL_ME_IN

	text := "A世界"
	testing.expect_value(t, len(text), 0) // FILL_ME_IN
	testing.expect_value(t, utf8.rune_count(text), 0) // FILL_ME_IN
	testing.expect_value(t, text[0] == u8('A'), false) // FILL_ME_IN
}
