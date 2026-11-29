#+feature dynamic-literals
package lesson_06_arrays_slices

import "core:testing"

// 公案 9：带下标与范围的复合字面量。数组/切片/动态数组都可以用
// `index = value` 和 `low..=high = value` 初始化；未提到的元素是零值。
@(test)
test_indexed_and_ranged_literals :: proc(t: ^testing.T) {
	indexed := [?]int{3 = 16, 1 = 4, 2 = 9, 0 = 1}
	testing.expect_value(t, len(indexed), 0) // FILL_ME_IN
	testing.expect_value(t, indexed[0], 0) // FILL_ME_IN
	testing.expect_value(t, indexed[3], 0) // FILL_ME_IN

	ranged := [?]int{
		0       = 123,
		5..=9   = 54,
		10..<16 = 5,
	}
	testing.expect_value(t, len(ranged), 0) // FILL_ME_IN
	testing.expect_value(t, ranged[0], 0) // FILL_ME_IN
	testing.expect_value(t, ranged[4], 0) // FILL_ME_IN
	testing.expect_value(t, ranged[5], 0) // FILL_ME_IN
	testing.expect_value(t, ranged[9], 0) // FILL_ME_IN
	testing.expect_value(t, ranged[10], 0) // FILL_ME_IN
	testing.expect_value(t, ranged[15], 0) // FILL_ME_IN

	part := []int{0 = 1, 2..=3 = 7}
	testing.expect_value(t, len(part), 0) // FILL_ME_IN
	testing.expect_value(t, part[1], 0) // FILL_ME_IN
	testing.expect_value(t, part[2], 0) // FILL_ME_IN

	list := [dynamic]int{0 = 1, 2..=3 = 7}
	defer delete(list)
	testing.expect_value(t, len(list), 0) // FILL_ME_IN
	testing.expect_value(t, list[3], 0) // FILL_ME_IN
}

// 公案 10：常量复合字面量。结构体、数组、字符串都可以在编译期构造；
// 常量里的 using 字段仍然提供字段提升，但值不可修改。
Bar :: struct {
	x, y: int,
}

Foo :: struct {
	a, b: int,
	using c: Bar,
}

FOO_CONST :: Foo{b = 2, a = 1, c = {3, 4}}
ARRAY_CONST :: [3]int{1 = 4, 2 = 9, 0 = 1}
STRING_CONST :: "Hellope!"

@(test)
test_constant_compound_literals :: proc(t: ^testing.T) {
	testing.expect_value(t, FOO_CONST.a, 0) // FILL_ME_IN
	testing.expect_value(t, FOO_CONST.b, 0) // FILL_ME_IN
	testing.expect_value(t, FOO_CONST.c.x, 0) // FILL_ME_IN
	testing.expect_value(t, FOO_CONST.x, 0) // FILL_ME_IN
	testing.expect_value(t, FOO_CONST.y, 0) // FILL_ME_IN

	testing.expect_value(t, ARRAY_CONST[0], 0) // FILL_ME_IN
	testing.expect_value(t, ARRAY_CONST[1], 0) // FILL_ME_IN
	testing.expect_value(t, ARRAY_CONST[2], 0) // FILL_ME_IN

	testing.expect_value(t, STRING_CONST[0:5], "") // FILL_ME_IN
	testing.expect_value(t, len(STRING_CONST), 0) // FILL_ME_IN
}
