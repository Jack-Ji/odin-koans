package lesson_32_attributes

import "core:testing"

review_init_value: int

@(init)
review_set_init :: proc "contextless" () {
	review_init_value = 7
}

review_next_counter :: proc() -> int {
	@(static) counter: int = 0
	counter += 1
	return counter
}

// 混合复习：@(init)、@(static)、#defined 与 #line。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, review_init_value, 0) // FILL_ME_IN
	testing.expect_value(t, review_next_counter(), 0) // FILL_ME_IN
	testing.expect_value(t, review_next_counter(), 0) // FILL_ME_IN
	testing.expect_value(t, #defined(ODIN_OS), false) // FILL_ME_IN
	testing.expect_value(t, #line > 0, false) // FILL_ME_IN
}
