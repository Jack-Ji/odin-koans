package lesson_33_vendor

import "core:math"
import "core:slice"
import "core:strings"
import "core:testing"

// 混合复习：在 vendor 章回看数学、排序与字符串。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, math.sqrt(f64(81)), 0.0) // FILL_ME_IN
	values := []int{3, 1, 2}
	slice.sort(values)
	testing.expect_value(t, values[0], 0) // FILL_ME_IN
	testing.expect_value(t, values[2], 0) // FILL_ME_IN
	testing.expect_value(t, strings.contains("vendor", "end"), false) // FILL_ME_IN
}
