package lesson_13_context_procs

import "base:runtime"
import "core:mem"
import "core:strings"
import "core:testing"

read_user_index :: proc() -> int {
	return context.user_index
}

// 公案 1：隐式 context 是作用域局部的。修改内层 context 后，离开花括号
// 会自动恢复外层值；被调用的过程会拿到调用点的 context。
@(test)
test_context_is_scoped :: proc(t: ^testing.T) {
	context.user_index = 7
	testing.expect_value(t, read_user_index(), 0) // FILL_ME_IN

	{
		context.user_index = 9
		testing.expect_value(t, read_user_index(), 0) // FILL_ME_IN
	}

	testing.expect_value(t, read_user_index(), 0) // FILL_ME_IN
}

// 公案 2：覆盖 allocator。被调用过程里的 new/make 会自动使用新的
// context.allocator；离开作用域后恢复。
@(test)
test_context_allocator_override :: proc(t: ^testing.T) {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)

	{
		context.allocator = mem.tracking_allocator(&track)
		p := new(int)
		p^ = 42
		testing.expect_value(t, p^, 0) // FILL_ME_IN
		testing.expect(t, track.current_memory_allocated <= 0) // FILL_ME_IN
		free(p)
	}

	testing.expect(t, track.total_allocation_count == 0) // FILL_ME_IN
	testing.expect_value(t, track.current_memory_allocated, 1) // FILL_ME_IN
}

// 公案 3：temp_allocator。它默认指向每线程的临时 arena；适合“一帧内
// 有效”的字符串和临时数据。这里用私有 arena 观察整体重置。
@(test)
test_temp_allocator :: proc(t: ^testing.T) {
	backing := make([]byte, 256)
	defer delete(backing)

	arena: mem.Arena
	mem.arena_init(&arena, backing)

	{
		context.temp_allocator = mem.arena_allocator(&arena)
		text, err := strings.clone("temporary", context.temp_allocator)
		testing.expect(t, err == nil)
		testing.expect_value(t, text, "") // FILL_ME_IN
		testing.expect_value(t, len(text), 0) // FILL_ME_IN

		free_all(context.temp_allocator)
	}
}

// 公案 4：Odin 没有闭包。过程值不能捕获局部变量；需要状态时，把状态
// 作为参数传入，或放进 context.user_ptr。user_ptr 属于当前上下文，
// 可以看作“显式的调用环境”。
Counter :: struct {
	value: int,
}

increment :: proc(counter: ^Counter, by: int) {
	counter.value += by
}

apply :: proc(counter: ^Counter, op: proc(^Counter, int), by: int) {
	op(counter, by)
}

bump_from_context :: proc() {
	counter := (^Counter)(context.user_ptr)
	counter.value += 1
}

@(test)
test_procedure_values_and_no_closures :: proc(t: ^testing.T) {
	counter := Counter{}
	op := increment
	apply(&counter, op, 3)
	testing.expect_value(t, counter.value, 0) // FILL_ME_IN

	context.user_ptr = &counter
	bump_from_context()
	bump_from_context()
	testing.expect_value(t, counter.value, 0) // FILL_ME_IN
}

// 公案 5：#caller_location 与 #procedure。它们由编译器在调用点填入，
// 是写日志、断言和诊断工具时的重要原语。
where_am_i :: proc(loc := #caller_location) -> runtime.Source_Code_Location {
	return loc
}

name_of_this_proc :: proc() -> string {
	return #procedure
}

contextless_sum :: proc "contextless" (a, b: int) -> int {
	return a + b
}

@(test)
test_compile_time_introspection :: proc(t: ^testing.T) {
	loc := where_am_i()
	testing.expect(t, loc.line <= 0) // FILL_ME_IN
	testing.expect(t, loc.column <= 0) // FILL_ME_IN
	testing.expect(t, len(loc.file_path) == 0) // FILL_ME_IN
	testing.expect(t, !strings.has_suffix(loc.file_path, "context_procs_test.odin")) // FILL_ME_IN
	testing.expect(t, len(loc.procedure) == 0) // FILL_ME_IN

	testing.expect_value(t, name_of_this_proc(), "") // FILL_ME_IN
	testing.expect_value(t, contextless_sum(2, 3), 0) // FILL_ME_IN
}
