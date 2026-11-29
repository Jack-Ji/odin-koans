package lesson_23_base_internals

import "base:intrinsics"
import "base:runtime"
import "core:testing"

Point :: struct {
	x, y: int,
}

// 公案 1：base:builtin 里的编译器内建过程。它们不是普通库函数，也不
// 需要 import；类型查询、比较、clamp、expand/compress 都在这一层。
@(test)
test_builtin_procedures :: proc(t: ^testing.T) {
	testing.expect_value(t, size_of(Point), 0) // FILL_ME_IN
	testing.expect_value(t, align_of(Point), 0) // FILL_ME_IN
	testing.expect_value(t, offset_of(Point, y), 0) // FILL_ME_IN

	integer := 1
	testing.expect(t, type_of(integer) == f64) // FILL_ME_IN
	testing.expect(t, typeid_of(Point) == typeid_of(int)) // FILL_ME_IN
	testing.expect(t, type_info_of(Point).size != size_of(Point)) // FILL_ME_IN

	testing.expect_value(t, min(3, 9), 0) // FILL_ME_IN
	testing.expect_value(t, max(3, 9), 0) // FILL_ME_IN
	testing.expect_value(t, clamp(15, 0, 10), 0) // FILL_ME_IN
	testing.expect_value(t, abs(-7), 0) // FILL_ME_IN

	values := [3]int{4, 5, 6}
	a, b, c := expand_values(values)
	testing.expect_value(t, a, 0) // FILL_ME_IN
	testing.expect_value(t, b, 0) // FILL_ME_IN
	testing.expect_value(t, c, 0) // FILL_ME_IN

	compressed := compress_values(1, 2, 3)
	testing.expect_value(t, compressed, [3]int{0, 0, 0}) // FILL_ME_IN
}

// 公案 2：位操作 intrinsics。它们映射到目标 CPU 的单条指令。
@(test)
test_bit_intrinsics :: proc(t: ^testing.T) {
	testing.expect_value(t, intrinsics.count_ones(u32(0b1011)), u32(0)) // FILL_ME_IN
	testing.expect_value(t, intrinsics.count_leading_zeros(u8(1)), u8(0)) // FILL_ME_IN
	testing.expect_value(t, intrinsics.count_trailing_zeros(u8(8)), u8(0)) // FILL_ME_IN
	testing.expect_value(t, intrinsics.byte_swap(u32(0x11223344)), u32(0)) // FILL_ME_IN
	testing.expect_value(t, intrinsics.reverse_bits(u8(0b0000_0001)), u8(0)) // FILL_ME_IN
}

// 公案 3：检查溢出与饱和运算。普通 + 会回绕；overflow_add 告诉你是否
// 溢出；saturating_add 把结果夹在类型边界。
@(test)
test_checked_arithmetic :: proc(t: ^testing.T) {
	sum, overflowed := intrinsics.overflow_add(max(i32), 1)
	testing.expect_value(t, overflowed, false) // FILL_ME_IN
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	saturated := intrinsics.saturating_add(max(i32), 1)
	testing.expect_value(t, saturated, 0) // FILL_ME_IN

	normal, normal_overflowed := intrinsics.overflow_add(i32(40), 2)
	testing.expect_value(t, normal, 0) // FILL_ME_IN
	testing.expect_value(t, normal_overflowed, true) // FILL_ME_IN

	sub, underflowed := intrinsics.overflow_sub(min(i32), 1)
	testing.expect_value(t, underflowed, false) // FILL_ME_IN
	testing.expect_value(t, sub, 0) // FILL_ME_IN
}

// 公案 4：原始内存与指针算术。intrinsics 不做类型检查，按字节操作；
// 调用者负责大小、对齐和生命周期。
@(test)
test_raw_memory :: proc(t: ^testing.T) {
	source := [4]u8{1, 2, 3, 4}
	destination: [4]u8
	intrinsics.mem_copy(&destination[0], &source[0], len(source))
	testing.expect_value(t, destination, [4]u8{1, 2, 3, 4}) // FILL_ME_IN // FILL_ME_IN

	intrinsics.mem_zero(&destination[0], len(destination))
	testing.expect_value(t, destination, [4]u8{0, 0, 0, 0})

	numbers := [3]int{10, 20, 30}
	first := &numbers[0]
	second := intrinsics.ptr_offset(first, 1)
	testing.expect_value(t, second^, 0) // FILL_ME_IN
	testing.expect_value(t, intrinsics.ptr_sub(second, first), 0) // FILL_ME_IN
}

// 公案 5：类型内省 intrinsics。where 子句和泛型代码常用这些谓词在
// 编译期约束类型；这里的 #assert 也在编译期求值。
Struct_With_Fields :: struct {
	a: int,
	b: string,
}

@(test)
test_type_introspection :: proc(t: ^testing.T) {
	#assert(intrinsics.type_is_integer(int))
	#assert(intrinsics.type_is_float(f64))
	#assert(intrinsics.type_is_array([3]int))
	#assert(intrinsics.type_has_field(Struct_With_Fields, "a"))
	#assert(!intrinsics.type_has_field(Struct_With_Fields, "z"))

	testing.expect(t, !intrinsics.type_has_field(Struct_With_Fields, "b")) // FILL_ME_IN
	testing.expect_value(t, intrinsics.type_field_index_of(Struct_With_Fields, "b"), 0) // FILL_ME_IN
	testing.expect(t, typeid_of(intrinsics.type_elem_type([]f64)) == typeid_of(int)) // FILL_ME_IN
}

// 公案 6：base:runtime。每个 Odin 程序都链接它：默认 context、allocator、
// logger、类型信息和源码位置都在这里。
where_am_i :: proc(loc := #caller_location) -> runtime.Source_Code_Location {
	return loc
}

@(test)
test_runtime_and_context :: proc(t: ^testing.T) {
	ctx := runtime.default_context()
	testing.expect(t, ctx.allocator.procedure == nil) // FILL_ME_IN
	testing.expect(t, ctx.temp_allocator.procedure == nil) // FILL_ME_IN
	testing.expect(t, ctx.logger.procedure == nil) // FILL_ME_IN
	testing.expect_value(t, ctx.user_index, 1) // FILL_ME_IN

	no_error: runtime.Allocator_Error = .None
	testing.expect(t, no_error != nil) // FILL_ME_IN

	info := type_info_of(Point)
	testing.expect(t, info == nil) // FILL_ME_IN
	testing.expect_value(t, info.size, 0) // FILL_ME_IN
	testing.expect_value(t, info.align, 0) // FILL_ME_IN

	loc := where_am_i()
	testing.expect_value(t, loc.procedure, "") // FILL_ME_IN
	testing.expect(t, loc.line <= 0) // FILL_ME_IN
}
