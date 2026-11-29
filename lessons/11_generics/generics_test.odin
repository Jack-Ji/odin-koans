package lesson_11_generics

import "base:intrinsics"
import "core:testing"

// 公案 1：隐式参数多态。$T 让编译器从实参推断类型；同一个过程会被
// 特化为不同类型的具体版本。
max_of :: proc(a, b: $T) -> T where intrinsics.type_is_ordered(T) {
	return a > b ? a : b
}

@(test)
test_generic_procedures :: proc(t: ^testing.T) {
	testing.expect_value(t, max_of(3, 9), 0) // FILL_ME_IN
	testing.expect_value(t, max_of(2.5, 1.5), 0.0) // FILL_ME_IN
	testing.expect_value(t, max_of("apple", "banana"), "") // FILL_ME_IN
	testing.expect(t, type_of(max_of(1, 2)) == f64) // FILL_ME_IN
}

// 公案 2：显式的 typeid 参数。$T: typeid 让调用者显式指定类型，常用于
// 构造函数和需要知道返回类型的工厂函数。
zero_of :: proc($T: typeid) -> T {
	result: T
	return result
}

Point :: struct {
	x, y: int,
}

@(test)
test_explicit_type_parameters :: proc(t: ^testing.T) {
	testing.expect_value(t, zero_of(int), 1) // FILL_ME_IN
	testing.expect_value(t, zero_of(string), "zero") // FILL_ME_IN
	testing.expect_value(t, zero_of(Point), Point{1, 2}) // FILL_ME_IN
	testing.expect(t, type_of(zero_of(f64)) == int) // FILL_ME_IN
}

// 公案 3：泛型结构体。类型参数在结构体名后的括号中给出；记录类型的
// 参数自动视为编译期参数，不需要写 $。
Pair :: struct($A, $B: typeid) {
	first:  A,
	second: B,
}

@(test)
test_generic_structs :: proc(t: ^testing.T) {
	pair := Pair(int, string){first = 42, second = "answer"}
	testing.expect_value(t, pair.first, 0) // FILL_ME_IN
	testing.expect_value(t, pair.second, "") // FILL_ME_IN
	#assert(size_of(Pair(int, int)) == 2 * size_of(int))

	nested := Pair(string, Pair(int, bool)){
		first  = "nested",
		second = {first = 1, second = true},
	}
	testing.expect_value(t, nested.second.first, 0) // FILL_ME_IN
	testing.expect_value(t, nested.second.second, false) // FILL_ME_IN
}

// 公案 4：where 子句。它把泛型约束写在过程签名末尾，只有满足谓词的
// 类型才能实例化这个过程。
sum_slice :: proc(values: []$T) -> T where intrinsics.type_is_numeric(T) {
	total: T
	for value in values {
		total += value
	}
	return total
}

@(test)
test_where_clauses :: proc(t: ^testing.T) {
	testing.expect_value(t, sum_slice([]int{1, 2, 3, 4}), 0) // FILL_ME_IN
	testing.expect_value(t, sum_slice([]f32{1.5, 2.5}), 0.0) // FILL_ME_IN

	#assert(intrinsics.type_is_numeric(int))
	#assert(!intrinsics.type_is_numeric(string))
	#assert(intrinsics.type_is_integer(int))
	#assert(!intrinsics.type_is_integer(f64))
}

// 公案 5：类型特化。$S/[]$E 表示“S 必须是元素为 E 的切片类型”。
// 这比只用 $T 更精确，也能同时约束容器类型和元素类型。
first_element :: proc(values: $S/[]$E) -> E {
	return values[0]
}

@(test)
test_specialization :: proc(t: ^testing.T) {
	numbers := []int{10, 20, 30}
	testing.expect_value(t, first_element(numbers), 0) // FILL_ME_IN

	names := []string{"Ada", "Grace"}
	testing.expect_value(t, first_element(names), "") // FILL_ME_IN
}

// 公案 6：编译期常量参数。$N 是编译期已知的整数，可用于数组长度和
// 循环展开；它不是运行时参数。
filled_array :: proc($N: int, value: int) -> [N]int {
	result: [N]int
	for i in 0..<N {
		result[i] = value
	}
	return result
}

@(test)
test_compile_time_parameters :: proc(t: ^testing.T) {
	testing.expect_value(t, filled_array(4, 7), [4]int{0, 0, 0, 0}) // FILL_ME_IN
	testing.expect_value(t, len(filled_array(3, 1)), 0) // FILL_ME_IN
	testing.expect_value(t, filled_array(2, 9)[1], 0) // FILL_ME_IN
	#assert(size_of([3]int) == 3 * size_of(int))
}

// 公案 7：any 与 typeid。any 是“类型擦除”的值，内部是数据指针和
// typeid；可以用类型 switch 恢复具体类型。
Value :: union {
	int,
	string,
	bool,
}

describe_any :: proc(value: any) -> string {
	switch actual in value {
	case int:
		return "int"
	case string:
		return "string"
	case bool:
		return "bool"
	case:
		return "unknown"
	}
}

@(test)
test_any_and_typeid :: proc(t: ^testing.T) {
	boxed: any = 42
	testing.expect(t, boxed.id == typeid_of(f64)) // FILL_ME_IN
	testing.expect_value(t, describe_any(boxed), "") // FILL_ME_IN
	testing.expect_value(t, describe_any("text"), "") // FILL_ME_IN
	testing.expect_value(t, describe_any(true), "") // FILL_ME_IN

	point_info := type_info_of(Point)
	testing.expect(t, point_info == nil) // FILL_ME_IN
	testing.expect_value(t, point_info.size, 0) // FILL_ME_IN
	testing.expect_value(t, point_info.align, 0) // FILL_ME_IN
	testing.expect(t, type_info_of(int) == type_info_of(f64)) // FILL_ME_IN

	unknown := Value(123)
	testing.expect(t, type_of(unknown) == int) // FILL_ME_IN
}
