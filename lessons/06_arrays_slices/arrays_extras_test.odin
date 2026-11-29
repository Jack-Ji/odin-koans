package lesson_06_arrays_slices

import "core:testing"

// 公案 7：数组编程。定长数组支持逐元素算术、比较和 swizzle；
// 结果是同长度数组。distinct 数组保留这些运算，并可用 .x/.y 访问。
@(test)
test_array_programming :: proc(t: ^testing.T) {
	a := [3]int{1, 2, 3}
	b := [3]int{10, 20, 30}

	sum := a + b
	testing.expect_value(t, sum[0], 0) // FILL_ME_IN
	testing.expect_value(t, sum[1], 0) // FILL_ME_IN
	testing.expect_value(t, sum[2], 0) // FILL_ME_IN

	quotient := b / a
	testing.expect_value(t, quotient[0], 0) // FILL_ME_IN
	testing.expect_value(t, quotient[2], 0) // FILL_ME_IN

	negated := -a
	testing.expect_value(t, negated[1], 0) // FILL_ME_IN
	testing.expect_value(t, a * 2 == [3]int{2, 4, 6}, false) // FILL_ME_IN

	reversed := swizzle(a, 2, 1, 0)
	testing.expect_value(t, reversed[0], 0) // FILL_ME_IN
	testing.expect_value(t, reversed[2], 0) // FILL_ME_IN
	duplicated := swizzle(a, 0, 0)
	testing.expect_value(t, duplicated[1], 0) // FILL_ME_IN

	Vector3 :: distinct [3]int
	v := Vector3{1, 2, 3}
	w := Vector3{4, 5, 6}
	combined := v + w
	testing.expect_value(t, combined.z, 0) // FILL_ME_IN
	testing.expect_value(t, sum == b, false) // FILL_ME_IN
	testing.expect_value(t, a == [3]int{1, 2, 3}, false) // FILL_ME_IN
}

// 公案 8：nil 切片。nil 切片长度/容量都为 0，可以和 nil 比较；
// 需要增长时使用 [list]T，append 接收其地址。
@(test)
test_nil_slices :: proc(t: ^testing.T) {
	empty: []int
	testing.expect_value(t, empty == nil, false) // FILL_ME_IN
	testing.expect_value(t, len(empty), 0) // FILL_ME_IN

	list: [dynamic]int
	defer delete(list)
	append(&list, 7)
	testing.expect_value(t, len(list), 0) // FILL_ME_IN
	testing.expect_value(t, list[0], 0) // FILL_ME_IN
	testing.expect_value(t, list[:] == nil, false) // FILL_ME_IN

	literal: []int
	testing.expect_value(t, literal == nil, false) // FILL_ME_IN
}
