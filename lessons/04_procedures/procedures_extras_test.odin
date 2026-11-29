package lesson_04_procedures

import "core:testing"

// 公案 7：selector call 表达式 x->f(args) 等价于 x.f(x, args)。
// 这让存放在结构体里的过程字段可以像“方法”一样调用，是 vtable/COM
// 风格 API 的基础。
Vector :: struct {
	x:         int,
	y:         int,
	length_sq: proc(v: Vector) -> int,
}

vector_length_sq :: proc(v: Vector) -> int {
	return v.x * v.x + v.y * v.y
}

dot :: proc(a, b: Vector) -> int {
	return a.x * b.x + a.y * b.y
}

@(test)
test_selector_calls :: proc(t: ^testing.T) {
	v := Vector{x = 3, y = 4, length_sq = vector_length_sq}
	testing.expect_value(t, v->length_sq(), 0) // FILL_ME_IN
	testing.expect_value(t, v.length_sq(v), 0) // FILL_ME_IN
	testing.expect_value(t, dot(v, Vector{x = 1, y = 2, length_sq = vector_length_sq}), 0) // FILL_ME_IN

	// 过程字段可以替换，调用点不变。
	v.length_sq = proc(v: Vector) -> int {
		return abs(v.x) + abs(v.y)
	}
	testing.expect_value(t, v->length_sq(), 0) // FILL_ME_IN
}

// 公案 8：调用约定与内联指令。默认 "odin" 约定会传递隐式 context；
// "contextless" 不允许访问 context，可用于中断/信号处理等低层代码。
// #force_inline 要求编译器内联（无法内联时会静默忽略）。
@(test)
test_calling_conventions_and_inline :: proc(t: ^testing.T) {
	contextless_add :: proc "contextless" (a, b: int) -> int {
		return a + b
	}
	testing.expect_value(t, contextless_add(20, 22), 0) // FILL_ME_IN

	forced_square :: #force_inline proc(value: int) -> int {
		return value * value
	}
	testing.expect_value(t, forced_square(9), 0) // FILL_ME_IN

	// 过程类型也必须带上调用约定；"odin" 与 "contextless" 不能互赋。
	Ctx_Proc :: proc(a, b: int) -> int
	No_Ctx_Proc :: proc "contextless" (a, b: int) -> int

	with_context: Ctx_Proc = proc(a, b: int) -> int {
		return a - b
	}
	without_context: No_Ctx_Proc = contextless_add
	testing.expect_value(t, with_context(10, 4), 0) // FILL_ME_IN
	testing.expect_value(t, without_context(10, 4), 0) // FILL_ME_IN
}
