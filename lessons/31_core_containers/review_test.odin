package lesson_31_core_containers

import "core:container/small_array"
import "core:testing"

// 混合复习：Small_Array 的定长容量与栈上操作。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	a: small_array.Small_Array(4, int)
	testing.expect_value(t, small_array.push_back(&a, 10), false) // FILL_ME_IN
	small_array.push_back(&a, 20)
	small_array.push_back(&a, 30)
	testing.expect_value(t, small_array.len(a), 0) // FILL_ME_IN
	testing.expect_value(t, small_array.get(a, 1), 0) // FILL_ME_IN
	testing.expect_value(t, small_array.space(a), 0) // FILL_ME_IN

	last, ok := small_array.pop_back_safe(&a)
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, last, 0) // FILL_ME_IN
}
