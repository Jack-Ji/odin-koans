package lesson_32_attributes

import "core:fmt"
import "core:strings"
import "core:testing"

// 公案 1：变量与初始化属性。@(init) 在 main/测试之前运行；
// @(static) 让局部变量拥有静态存储；@(rodata) 放入只读段；
// @(align=N) 提高对齐要求。
init_value: int

@(init)
set_init_value :: proc "contextless" () {
	init_value = 42
}

@(rodata)
RO_VALUE: int = 123

@(align=64)
aligned_buffer: [8]u8

next_counter :: proc() -> int {
	@(static) counter: int = 0
	counter += 1
	return counter
}

@(test)
test_variable_attributes :: proc(t: ^testing.T) {
	testing.expect_value(t, init_value, 0) // FILL_ME_IN
	testing.expect_value(t, RO_VALUE, 0) // FILL_ME_IN
	testing.expect_value(t, uintptr(&aligned_buffer) % 64, 0) // FILL_ME_IN
	testing.expect_value(t, next_counter(), 0) // FILL_ME_IN
	testing.expect_value(t, next_counter(), 0) // FILL_ME_IN
	testing.expect_value(t, next_counter(), 0) // FILL_ME_IN
}

// 公案 2：延迟属性。被标记的过程在“调用者作用域”结束时自动调用：
// deferred_none 不接收参数，deferred_in 接收被调用过程的参数，
// deferred_out 接收返回值，deferred_in_out 两者都接收。
events: [8]string
event_count: int

record :: proc(s: string) {
	if event_count < len(events) {
		events[event_count] = s
		event_count += 1
	}
}

note_none :: proc() {
	record("none")
}

@(deferred_none=note_none)
do_none :: proc() {}

unlock :: proc(flag: ^bool) {
	flag^ = false
	record("unlock")
}

@(deferred_in=unlock)
lock :: proc(flag: ^bool) {
	flag^ = true
	record("lock")
}

record_result :: proc(value: int) {
	record(fmt.tprintf("result=%d", value))
}

@(deferred_out=record_result)
produce :: proc() -> int {
	record("produce")
	return 99
}

@(test)
test_deferred_attributes :: proc(t: ^testing.T) {
	event_count = 0

	{
		do_none()
		testing.expect_value(t, event_count, 0) // FILL_ME_IN
	}
	testing.expect_value(t, event_count, 0) // FILL_ME_IN
	testing.expect_value(t, events[0], "") // FILL_ME_IN

	flag := false
	{
		lock(&flag)
		testing.expect_value(t, flag, false) // FILL_ME_IN
	}
	testing.expect_value(t, flag, false) // FILL_ME_IN

	{
		value := produce()
		testing.expect_value(t, value, 0) // FILL_ME_IN
		testing.expect_value(t, event_count, 0) // FILL_ME_IN
	}
	testing.expect_value(t, events[event_count-1], "") // FILL_ME_IN
}

// 公案 3：参数指令。#any_int 允许调用时隐式转换为声明的整数类型；
// #caller_location 注入调用位置；#caller_expression 注入实参表达式文本；
// #optional_ok / #optional_allocator_error 允许调用者省略最后一个返回值。
@(test)
test_parameter_directives :: proc(t: ^testing.T) {
	add_one :: proc(#any_int value: int) -> int {
		return value + 1
	}
	testing.expect_value(t, add_one(u8(4)), 0) // FILL_ME_IN
	testing.expect_value(t, add_one(i64(9)), 0) // FILL_ME_IN

	where_am_i :: proc(loc := #caller_location) -> (line: i32, file: string, procedure: string) {
		return loc.line, loc.file_path, loc.procedure
	}
	line, file, procedure := where_am_i()
	testing.expect_value(t, line > 0, false) // FILL_ME_IN
	testing.expect_value(t, strings.contains(file, "attributes_test.odin"), false) // FILL_ME_IN
	testing.expect_value(t, strings.contains(procedure, "test_parameter_directives"), false) // FILL_ME_IN

	expression_of :: proc(value: int, expression := #caller_expression(value)) -> string {
		return expression
	}
	testing.expect_value(t, expression_of(1 + 2), "") // FILL_ME_IN

	half :: proc(value: int) -> (result: int, ok: bool) #optional_ok {
		if value % 2 != 0 {
			return 0, false
		}
		return value / 2, true
	}
	testing.expect_value(t, half(8), 0) // FILL_ME_IN
	testing.expect_value(t, half(7), 0) // FILL_ME_IN
}

// 公案 4：编译期内置指令。#config 允许命令行覆盖；#defined 检查标识符；
// #file/#line/#procedure 在编译期替换为当前源码信息；
// #assert 在编译期失败；#branch_location 记录最近分支的位置。
VERSION :: #config(KOAN_ATTR_VERSION, 7)
#assert(VERSION > 0, "VERSION must be positive")

@(test)
test_compile_time_directives :: proc(t: ^testing.T) {
	testing.expect_value(t, VERSION, 0) // FILL_ME_IN
	testing.expect_value(t, #defined(ODIN_OS), false) // FILL_ME_IN
	testing.expect_value(t, #line > 0, false) // FILL_ME_IN
	testing.expect_value(t, strings.contains(#file, "attributes_test.odin"), false) // FILL_ME_IN
	testing.expect_value(t, #procedure, "") // FILL_ME_IN

	branch_line: i32 = 0
	{
		defer branch_line = #branch_location.line
	}
	testing.expect_value(t, branch_line > 0, false) // FILL_ME_IN

	My_Proc :: #type proc(int) -> int
	testing.expect_value(t, size_of(My_Proc) == size_of(rawptr), false) // FILL_ME_IN
}

// 公案 5：布局与稀疏枚举数组。#packed 去掉字段间填充；#align 提高
// 结构体对齐；#raw_union 让字段共享内存；#sparse 允许离散枚举值做索引。
Normal :: struct {
	tag: u8,
	value: u32,
}

Packed :: struct #packed {
	tag: u8,
	value: u32,
}

Over_Aligned :: struct #align(16) {
	value: u32,
}

Raw :: struct #raw_union {
	as_u32: u32,
	as_i32: i32,
}

Key :: enum {
	Bronze = 1,
	Silver = 5,
	Gold   = 10,
}

Descriptions :: #sparse[Key]string {
	.Bronze = "blocky",
	.Silver = "shiny",
	.Gold   = "glittering",
}

@(test)
test_layout_and_sparse :: proc(t: ^testing.T) {
	testing.expect_value(t, size_of(Normal), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(Packed), 0) // FILL_ME_IN
	testing.expect_value(t, align_of(Over_Aligned), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(Raw), 0) // FILL_ME_IN

	raw := Raw{as_u32 = 0x01020304}
	testing.expect_value(t, raw.as_i32, 0) // FILL_ME_IN

	testing.expect_value(t, Descriptions[.Gold], "") // FILL_ME_IN
	testing.expect_value(t, Descriptions[.Bronze], "") // FILL_ME_IN
	testing.expect_value(t, int(Key.Gold), 0) // FILL_ME_IN

	// #partial switch 只要求处理列出的分支。
	describe :: proc(key: Key) -> string {
		#partial switch key {
		case .Gold:
			return Descriptions[.Gold]
		case:
			return "other"
		}
	}
	testing.expect_value(t, describe(.Silver), "") // FILL_ME_IN
	testing.expect_value(t, describe(.Gold), "") // FILL_ME_IN
}
