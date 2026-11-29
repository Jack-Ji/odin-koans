package lesson_01_expressions

import "core:testing"

// 公案 8：内建过程。min/max/clamp/abs 由编译器提供，对整数和浮点
// 都有重载；它们参与类型检查，不需要 import。
@(test)
test_builtin_procedures :: proc(t: ^testing.T) {
	testing.expect_value(t, min(3, 7), 0) // FILL_ME_IN
	testing.expect_value(t, max(3, 7), 0) // FILL_ME_IN
	testing.expect_value(t, clamp(15, 0, 10), 0) // FILL_ME_IN
	testing.expect_value(t, clamp(-5, 0, 10), 0) // FILL_ME_IN
	testing.expect_value(t, abs(-5), 0) // FILL_ME_IN
	testing.expect_value(t, abs(5), 0) // FILL_ME_IN

	testing.expect_value(t, min(f32(2.5), f32(1.5)), f32(0.0)) // FILL_ME_IN
	testing.expect_value(t, abs(i64(-99)), i64(0)) // FILL_ME_IN
}
