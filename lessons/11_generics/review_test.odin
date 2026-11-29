package lesson_11_generics

import "base:intrinsics"
import "core:testing"

review_sum :: proc(values: []$T) -> T where intrinsics.type_is_numeric(T) {
	total: T
	for value in values {
		total += value
	}
	return total
}

review_identity :: proc(value: $T) -> T {
	return value
}

// 混合复习：隐式参数多态、where 约束与切片操作。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, review_sum([]int{1, 2, 3}), 0) // FILL_ME_IN
	testing.expect_value(t, review_sum([]f32{1.5, 2.5}), f32(0.0)) // FILL_ME_IN
	testing.expect_value(t, review_identity("odin"), "") // FILL_ME_IN
	testing.expect_value(t, len([]int{1, 2, 3}), 0) // FILL_ME_IN
}
