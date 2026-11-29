package lesson_10_pointers_memory

import "core:testing"

// 混合复习：指针解引用、数组元素指针与 new/free。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	x := 42
	p := &x
	p^ = 7
	testing.expect_value(t, x, 0) // FILL_ME_IN

	arr := [4]int{1, 2, 3, 4}
	element := &arr[1]
	element^ = 9
	testing.expect_value(t, arr[1], 0) // FILL_ME_IN
	testing.expect_value(t, arr[3], 0) // FILL_ME_IN

	q := new(int)
	defer free(q)
	q^ = 5
	testing.expect_value(t, q^, 0) // FILL_ME_IN
}
