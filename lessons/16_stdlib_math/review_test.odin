package lesson_16_stdlib_math

import "core:math"
import "core:slice"
import "core:testing"

// 混合复习：数学函数与切片排序。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, math.sqrt(f64(81)), 0.0) // FILL_ME_IN
	testing.expect_value(t, math.abs(-5), 0) // FILL_ME_IN
	testing.expect_value(t, math.max(3, 7), 0) // FILL_ME_IN

	values := []int{3, 1, 2}
	slice.sort(values)
	testing.expect_value(t, values[0], 0) // FILL_ME_IN
	testing.expect_value(t, values[2], 0) // FILL_ME_IN
}
