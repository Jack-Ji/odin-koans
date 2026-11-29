package lesson_21_toolchain

import "core:strings"
import "core:testing"

REVIEW_VERSION :: #config(KOAN_REVIEW_VERSION, 3)
#assert(REVIEW_VERSION > 0, "REVIEW_VERSION must be positive")

// 混合复习：编译期常量、#defined、#file/#line 与字符串查询。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, REVIEW_VERSION, 0) // FILL_ME_IN
	testing.expect_value(t, #defined(ODIN_OS), false) // FILL_ME_IN
	testing.expect_value(t, #line > 0, false) // FILL_ME_IN
	testing.expect_value(t, strings.contains(#file, "review_test.odin"), false) // FILL_ME_IN
}
