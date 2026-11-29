package lesson_13_context_procs

import "base:runtime"
import "core:testing"

read_index_from_context :: proc() -> int {
	return context.user_index
}

// 公案 5：C 调用约定没有隐式 context。proc "c" 里必须先显式设置
// context，才能安全调用按 Odin 约定接收 context 的过程。
c_entry :: proc "c" () -> (before: int, after: int) {
	context = runtime.default_context()

	before = read_index_from_context()
	context.user_index = 99
	after = read_index_from_context()
	return
}

@(test)
test_explicit_context_in_c_proc :: proc(t: ^testing.T) {
	context.user_index = 7
	testing.expect_value(t, read_index_from_context(), 0) // FILL_ME_IN

	before, after := c_entry()
	testing.expect_value(t, before, 0) // FILL_ME_IN
	testing.expect_value(t, after, 0) // FILL_ME_IN

	// c_entry 使用的是它自己的显式 context，不会改写调用者的 context。
	testing.expect_value(t, read_index_from_context(), 0) // FILL_ME_IN
}
