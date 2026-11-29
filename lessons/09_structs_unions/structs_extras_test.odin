#+feature using-stmt
package lesson_09_structs_unions

import "core:testing"

// 公案 7：using 语句与子类型多态。struct 里的 using 字段会把子字段
// 提升到外层；同时该 struct 可以隐式当作被 using 的类型使用。
Base :: struct {
	x: int,
	y: int,
}

Frog :: struct {
	using base: Base,
	name:       string,
}

base_sum :: proc(value: Base) -> int {
	return value.x + value.y
}

using_scope :: proc(value: Base) -> int {
	using value
	return x * 10 + y
}

@(test)
test_using_statement_and_subtyping :: proc(t: ^testing.T) {
	frog := Frog{base = Base{x = 3, y = 4}, name = "kermit"}
	testing.expect_value(t, frog.x, 0) // FILL_ME_IN
	testing.expect_value(t, frog.base.y, 0) // FILL_ME_IN
	testing.expect_value(t, base_sum(frog), 0) // FILL_ME_IN
	testing.expect_value(t, using_scope(frog.base), 0) // FILL_ME_IN

	// 子字段仍可用完整名字访问，using 只是增加了一条捷径。
	frog.base.x = 30
	testing.expect_value(t, frog.x, 0) // FILL_ME_IN
}

// 公案 8：#subtype 字段允许“子类型转换”但不把字段名提升到外层。
Wrapped :: struct {
	#subtype base: Base,
	label:        string,
}

@(test)
test_subtype_field :: proc(t: ^testing.T) {
	w := Wrapped{base = Base{x = 5, y = 6}, label = "wrapped"}
	testing.expect_value(t, w.base.x, 0) // FILL_ME_IN
	testing.expect_value(t, base_sum(w), 0) // FILL_ME_IN

	// 没有 using 的字段提升，因此不能写 w.x；必须 w.base.x。
	testing.expect_value(t, w.label, "") // FILL_ME_IN
}
