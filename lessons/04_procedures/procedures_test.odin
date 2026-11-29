package lesson_04_procedures

import "core:testing"

// 公案 1：多返回值。Odin 的过程可以返回多个值，调用处可以一次声明多个变量。
divmod :: proc(a, b: int) -> (int, int) {
	return a / b, a % b
}

@(test)
test_multiple_results :: proc(t: ^testing.T) {
	quotient, remainder := divmod(17, 5)
	testing.expect_value(t, quotient, 0) // FILL_ME_IN
	testing.expect_value(t, remainder, 0) // FILL_ME_IN

	sum := 0
	sum += quotient
	sum += remainder
	testing.expect_value(t, sum, 0) // FILL_ME_IN
}

// 公案 2：命名返回值。命名结果在函数体内就是变量；也可以给结果设置
// 默认值，并使用裸 return。
stats :: proc(values: []int) -> (minimum, maximum: int) {
	minimum = values[0]
	maximum = values[0]
	for value in values[1:] {
		minimum = min(minimum, value)
		maximum = max(maximum, value)
	}
	return
}

color :: proc(red: bool) -> (color := "blue") {
	if red {
		return "red"
	}
	return
}

@(test)
test_named_results :: proc(t: ^testing.T) {
	lo, hi := stats([]int{7, -2, 9, 4})
	testing.expect_value(t, lo, 0) // FILL_ME_IN
	testing.expect_value(t, hi, 0) // FILL_ME_IN

	testing.expect_value(t, color(true), "") // FILL_ME_IN
	testing.expect_value(t, color(false), "") // FILL_ME_IN
}

// 公案 3：默认参数和命名参数。命名参数可以让调用点更清晰，也可以跳过
// 中间带默认值的参数。
Person :: struct {
	name:   string,
	age:    int,
	active: bool,
}

make_person :: proc(name: string, age := 18, active := true) -> Person {
	return Person{name = name, age = age, active = active}
}

@(test)
test_default_and_named_arguments :: proc(t: ^testing.T) {
	ada := make_person("Ada")
	testing.expect_value(t, ada.age, 0) // FILL_ME_IN
	testing.expect_value(t, ada.active, false) // FILL_ME_IN

	bob := make_person("Bob", age = 30, active = false)
	testing.expect_value(t, bob.name, "") // FILL_ME_IN
	testing.expect_value(t, bob.age, 0) // FILL_ME_IN
	testing.expect_value(t, bob.active, true) // FILL_ME_IN

	cy := make_person("Cy", active = false)
	testing.expect_value(t, cy.age, 0) // FILL_ME_IN
	testing.expect_value(t, cy.active, true) // FILL_ME_IN
}

// 公案 4：可变参数。参数类型写作 ..T，调用时用 ..slice 展开切片。
sum_all :: proc(values: ..int) -> int {
	total := 0
	for value in values {
		total += value
	}
	return total
}

@(test)
test_variadic_parameters :: proc(t: ^testing.T) {
	testing.expect_value(t, sum_all(), 1) // FILL_ME_IN
	testing.expect_value(t, sum_all(1, 2, 3), 0) // FILL_ME_IN

	values := []int{4, 5, 6}
	testing.expect_value(t, sum_all(..values), 0) // FILL_ME_IN
}

// 公案 5：过程是值。可以把过程赋给变量、作为参数传递，也可以把同名
// 过程放进显式的重载组（procedure group）。
Binary_Op :: proc(a, b: int) -> int

add :: proc(a, b: int) -> int { return a + b }
multiply :: proc(a, b: int) -> int { return a * b }

apply :: proc(op: Binary_Op, a, b: int) -> int {
	return op(a, b)
}

describe_int :: proc(value: int) -> string {
	return value > 0 ? "positive" : "non-positive"
}

describe_string :: proc(value: string) -> string {
	return len(value) > 0 ? "non-empty" : "empty"
}

describe :: proc {
	describe_int,
	describe_string,
}

@(test)
test_procedure_values_and_overloading :: proc(t: ^testing.T) {
	testing.expect_value(t, apply(add, 3, 4), 0) // FILL_ME_IN
	testing.expect_value(t, apply(multiply, 3, 4), 0) // FILL_ME_IN

	op := add
	testing.expect_value(t, op(10, 5), 0) // FILL_ME_IN

	testing.expect_value(t, describe(9), "") // FILL_ME_IN
	testing.expect_value(t, describe("odin"), "") // FILL_ME_IN
}

// 公案 6：递归。递归过程可以直接调用自身。
factorial :: proc(n: int) -> int {
	if n <= 1 {
		return 1
	}
	return n * factorial(n - 1)
}

fibonacci :: proc(n: int) -> int {
	if n <= 1 {
		return n
	}
	a, b := 0, 1
	for _ in 1..<n {
		a, b = b, a + b
	}
	return b
}

@(test)
test_recursion :: proc(t: ^testing.T) {
	testing.expect_value(t, factorial(0), 0) // FILL_ME_IN
	testing.expect_value(t, factorial(1), 0) // FILL_ME_IN
	testing.expect_value(t, factorial(5), 0) // FILL_ME_IN
	testing.expect_value(t, fibonacci(0), 1) // FILL_ME_IN
	testing.expect_value(t, fibonacci(1), 0) // FILL_ME_IN
	testing.expect_value(t, fibonacci(10), 0) // FILL_ME_IN
}
