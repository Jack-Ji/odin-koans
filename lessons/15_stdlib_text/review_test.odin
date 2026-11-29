package lesson_15_stdlib_text

import "core:bytes"
import "core:strconv"
import "core:strings"
import "core:testing"

// 混合复习：拆分、解析、大小写与 bytes.Buffer。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	parts := strings.split("a,b,c", ",")
	defer delete(parts)
	testing.expect_value(t, len(parts), 0) // FILL_ME_IN
	testing.expect_value(t, parts[1], "") // FILL_ME_IN

	number, ok := strconv.parse_int("42")
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, number, 0) // FILL_ME_IN
	upper := strings.to_upper("odin")
	defer delete(upper)
	testing.expect_value(t, upper, "") // FILL_ME_IN

	buf: bytes.Buffer
	defer bytes.buffer_destroy(&buf)
	bytes.buffer_write_string(&buf, "ok")
	testing.expect_value(t, bytes.buffer_to_string(&buf), "") // FILL_ME_IN
}
