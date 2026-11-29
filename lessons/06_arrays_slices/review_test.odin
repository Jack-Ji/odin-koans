package lesson_06_arrays_slices

import "core:testing"

// 混合复习：数组值复制、切片别名与动态数组。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	arr := [3]int{1, 2, 3}
	view := arr[:]
	view[0] = 9
	testing.expect_value(t, arr[0], 0) // FILL_ME_IN

	copied := arr
	copied[1] = 8
	testing.expect_value(t, arr[1], 0) // FILL_ME_IN
	testing.expect_value(t, copied[1], 0) // FILL_ME_IN

	list: [dynamic]int
	defer delete(list)
	append(&list, 4, 5)
	testing.expect_value(t, len(list), 0) // FILL_ME_IN
	testing.expect_value(t, list[1], 0) // FILL_ME_IN
}

