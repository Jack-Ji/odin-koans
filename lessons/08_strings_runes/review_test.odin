package lesson_08_strings_runes

import "core:testing"
import "core:unicode/utf8"

// 混合复习：UTF-8 字节长度、rune 数量与字节下标。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	text := "A世界"
	testing.expect_value(t, len(text), 0) // FILL_ME_IN
	testing.expect_value(t, utf8.rune_count(text), 0) // FILL_ME_IN

	last_offset := -1
	for _, byte_index in text {
		last_offset = byte_index
	}
	testing.expect_value(t, last_offset, 0) // FILL_ME_IN
	testing.expect_value(t, text[:1], "") // FILL_ME_IN
	testing.expect_value(t, text[1:], "") // FILL_ME_IN
}
