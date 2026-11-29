package lesson_11_generics

import "core:testing"

// 公案 8：隐式参数多态。$T 直接出现在参数类型里，调用点根据实参推断；
// 不需要显式传 typeid。编译期常量 $N 仍可显式传入。
identity :: proc(value: $T) -> T {
	return value
}

array_of :: proc($N: int, value: $T) -> [N]T {
	result: [N]T
	for i in 0..<N {
		result[i] = value
	}
	return result
}

@(test)
test_implicit_polymorphism :: proc(t: ^testing.T) {
	testing.expect_value(t, identity(42), 0) // FILL_ME_IN
	testing.expect_value(t, identity("odin"), "") // FILL_ME_IN
	testing.expect_value(t, identity(true), false) // FILL_ME_IN

	numbers := array_of(3, 7)
	testing.expect_value(t, len(numbers), 0) // FILL_ME_IN
	testing.expect_value(t, numbers[2], 0) // FILL_ME_IN

	words := array_of(2, "hi")
	testing.expect_value(t, words[1], "") // FILL_ME_IN
}

// 公案 9：where 子句可以用类型等价或类型集合表达约束。只有满足
// 约束的类型才能实例化；不满足会在编译期报错。
larger_of :: proc(a, b: $T) -> T where T == int || T == f32 {
	return a > b ? a : b
}

sum_constrained :: proc(values: []$T) -> T where T == int || T == f64 {
	total: T
	for value in values {
		total += value
	}
	return total
}

@(test)
test_where_type_constraints :: proc(t: ^testing.T) {
	testing.expect_value(t, larger_of(3, 7), 0) // FILL_ME_IN
	testing.expect_value(t, larger_of(f32(2.5), f32(1.5)), f32(0.0)) // FILL_ME_IN
	testing.expect_value(t, larger_of(-1, -9), 0) // FILL_ME_IN

	testing.expect_value(t, sum_constrained([]int{1, 2, 3}), 0) // FILL_ME_IN
	testing.expect_value(t, sum_constrained([]f64{1.5, 2.5}), 0.0) // FILL_ME_IN
}
