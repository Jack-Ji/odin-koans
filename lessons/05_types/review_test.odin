package lesson_05_types

import "core:testing"

// 混合复习：枚举、bit_set、Maybe 与 distinct 转换。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	Color :: enum {Red, Green, Blue}
	color: Color = .Blue
	testing.expect_value(t, int(color), 0) // FILL_ME_IN

	Perm :: enum {Read, Write}
	allowed := bit_set[Perm]{.Read, .Write}
	testing.expect_value(t, card(allowed), 0) // FILL_ME_IN
	testing.expect_value(t, .Read in allowed, false) // FILL_ME_IN

	missing: Maybe(int)
	testing.expect_value(t, missing.? or_else 99, 0) // FILL_ME_IN
	found := Maybe(int)(42)
	value, ok := found.?
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, value, 0) // FILL_ME_IN

	User_Id :: distinct int
	user := User_Id(7)
	testing.expect_value(t, int(user), 0) // FILL_ME_IN
}
