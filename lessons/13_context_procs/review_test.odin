package lesson_13_context_procs

import "core:testing"

review_read_index :: proc() -> int {
	return context.user_index
}

// 混合复习：context 的作用域与恢复。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	context.user_index = 5
	testing.expect_value(t, review_read_index(), 0) // FILL_ME_IN

	{
		context.user_index = 9
		testing.expect_value(t, review_read_index(), 0) // FILL_ME_IN
	}

	testing.expect_value(t, review_read_index(), 0) // FILL_ME_IN
	testing.expect_value(t, context.user_index, 0) // FILL_ME_IN
}
