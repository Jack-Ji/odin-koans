package lesson_05_types

import "core:testing"

// 公案 7：cast、transmute 与数组转换。cast(T)x 是普通类型转换；
// transmute(T)x 是“同尺寸位重解释”；定长数组的转换是逐元素进行的。
@(test)
test_casts_and_transmute :: proc(t: ^testing.T) {
	n := 300
	testing.expect_value(t, u8(n), 0) // FILL_ME_IN
	testing.expect_value(t, cast(u8)n, 0) // FILL_ME_IN
	testing.expect_value(t, int(u8(n)), 0) // FILL_ME_IN

	one := f32(1.0)
	bits := transmute(u32)one
	testing.expect_value(t, bits, 0) // FILL_ME_IN
	back := transmute(f32)bits
	testing.expect_value(t, back == 1.0, false) // FILL_ME_IN

	signed := [2]i32{-1, 2}
	as_unsigned := cast([2]u32)signed
	testing.expect_value(t, as_unsigned[0], 0) // FILL_ME_IN
	testing.expect_value(t, as_unsigned[1], 0) // FILL_ME_IN
	testing.expect_value(t, size_of(signed) == size_of(as_unsigned), false) // FILL_ME_IN
}

// 公案 8：#no_nil union 不能是 nil，零值使用第一个成员类型。
// 这适合“一定有一个值”的协议/状态建模。
No_Nil :: union #no_nil {
	int,
	string,
}

@(test)
test_no_nil_union :: proc(t: ^testing.T) {
	value: No_Nil
	testing.expect_value(t, value.(int), 0) // FILL_ME_IN

	value = "odin"
	text, ok := value.(string)
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, text, "") // FILL_ME_IN

	// 与普通 union 不同，No_Nil 不能与 nil 比较，也不能赋 nil。
	Ordinary :: union {
		int,
		string,
	}
	ordinary: Ordinary
	testing.expect_value(t, ordinary == nil, false) // FILL_ME_IN
}
