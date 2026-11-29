package lesson_14_fmt_io_os

import "core:fmt"
import "core:strings"
import "core:testing"

// 混合复习：格式化字符串与 strings 查询。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	text := fmt.tprintf("%s-%d", "odin", 42)
	testing.expect_value(t, text, "") // FILL_ME_IN
	testing.expect_value(t, strings.contains(text, "odin"), false) // FILL_ME_IN
	testing.expect_value(t, strings.has_prefix(text, "odin"), false) // FILL_ME_IN
	testing.expect_value(t, len(text), 0) // FILL_ME_IN
}
