package lesson_02_variables

import "core:testing"

// 公案 1：零值。Odin 变量在未显式初始化时会被清零，而不是像 C 那样
// 留下垃圾值。指针、切片、map 的零值都是 nil。
@(test)
test_zero_values :: proc(t: ^testing.T) {
	an_int: int
	a_float: f64
	a_bool: bool
	a_string: string
	a_pointer: ^int
	a_slice: []int
	a_map: map[string]int

	testing.expect_value(t, an_int, 1) // FILL_ME_IN
	testing.expect_value(t, a_float, 1.0) // FILL_ME_IN
	testing.expect_value(t, a_bool, true) // FILL_ME_IN
	testing.expect_value(t, a_string, "zero") // FILL_ME_IN
	testing.expect(t, a_pointer == nil)
	testing.expect(t, a_slice == nil)
	testing.expect(t, a_map == nil)
	testing.expect_value(t, len(a_slice), 1) // FILL_ME_IN
	testing.expect_value(t, len(a_map), 1) // FILL_ME_IN
}

// 公案 2：声明、赋值与复合赋值。:= 是声明并初始化，= 是赋值。
// Odin 支持多重赋值，交换变量不需要临时变量。
@(test)
test_assignment_and_compound_operators :: proc(t: ^testing.T) {
	left, right := 1, 2
	left, right = right, left
	testing.expect_value(t, left, 1) // FILL_ME_IN
	testing.expect_value(t, right, 2) // FILL_ME_IN

	counter: int = 5
	counter += 2
	counter *= 3
	counter -= 1
	testing.expect_value(t, counter, 0) // FILL_ME_IN

	bitmask := 0b1010
	bitmask |= 0b0101
	bitmask &= 0b1100
	testing.expect_value(t, bitmask, 0b0000) // FILL_ME_IN

	_, discarded := 99, "ignored"
	testing.expect_value(t, discarded, "") // FILL_ME_IN
}

// 公案 3：常量是编译期值。无类型常量（untyped constant）可以按上下文
// 隐式转换成合适的类型，但不能在运行时改变。
MAX_ATTEMPTS :: 3
GREETING :: "Hellope"
ANSWER: int : 42

@(test)
test_constants :: proc(t: ^testing.T) {
	#assert(MAX_ATTEMPTS == 3)
	#assert(GREETING == "Hellope")
	#assert(ANSWER + 1 == 43)

	as_float: f64 = MAX_ATTEMPTS
	testing.expect_value(t, as_float, 0.0) // FILL_ME_IN

	big := MAX_ATTEMPTS * 1_000_000
	testing.expect_value(t, big, 0) // FILL_ME_IN

	array: [MAX_ATTEMPTS]int
	testing.expect_value(t, len(array), 0) // FILL_ME_IN
}

// 公案 4：作用域与遮蔽。花括号创建新作用域；内层可以用 := 声明同名
// 变量遮蔽外层变量，外层变量不会被改变。
@(test)
test_scope_and_shadowing :: proc(t: ^testing.T) {
	value := 1
	{
		value := 2
		testing.expect_value(t, value, 0) // FILL_ME_IN
		{
			value := 3
			testing.expect_value(t, value, 0) // FILL_ME_IN
		}
		testing.expect_value(t, value, 0) // FILL_ME_IN
	}
	testing.expect_value(t, value, 0) // FILL_ME_IN

	if scoped := 10; scoped > 5 {
		testing.expect_value(t, scoped, 0) // FILL_ME_IN
	}
}

// 公案 5：类型推断与转换。:= 推断出变量的具体类型；整数无类型字面量
// 可以直接赋给 f64，但两个不同类型的有类型变量之间必须显式转换。
@(test)
test_inference_and_conversion :: proc(t: ^testing.T) {
	inferred := 7
	testing.expect(t, type_of(inferred) == int)

	floating: f64 = 7
	testing.expect_value(t, floating, 0.0) // FILL_ME_IN

	converted := f64(inferred)
	testing.expect_value(t, converted, 0.0) // FILL_ME_IN
	testing.expect(t, type_of(converted) == f64)

	back: int = auto_cast converted
	testing.expect(t, type_of(back) == f64) // FILL_ME_IN
	testing.expect_value(t, back, 0) // FILL_ME_IN

	almost_four := 3.99
	truncated := int(almost_four)
	testing.expect_value(t, truncated, 0) // FILL_ME_IN
}

// 公案 6：when 是编译期分支；块内声明不会创建新的运行时作用域。
// 这里的 when 会由编译器在编译时消除。
@(test)
test_when_is_compile_time :: proc(t: ^testing.T) {
	PICK :: #config(KOAN_PICK, 2)

	result: int
	when PICK == 1 {
		result = 100
	} else when PICK == 2 {
		result = 200
	} else {
		result = 300
	}
	testing.expect_value(t, result, 0) // FILL_ME_IN

	when ODIN_ARCH == .amd64 || ODIN_ARCH == .arm64 {
		testing.expect(t, size_of(int) >= size_of(uintptr))
	}
}
