package lesson_23_base_internals

import "base:intrinsics"
import "core:testing"

// 混合复习：intrinsics、size_of 与类型查询。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, intrinsics.count_ones(u32(0b1011)), 0) // FILL_ME_IN
	testing.expect_value(t, size_of([4]u8), 0) // FILL_ME_IN
	value := 1.0
	testing.expect_value(t, type_of(value) == f64, false) // FILL_ME_IN
	testing.expect_value(t, intrinsics.type_is_integer(int), false) // FILL_ME_IN
}
