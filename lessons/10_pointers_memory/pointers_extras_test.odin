package lesson_10_pointers_memory

import "core:testing"

// 公案 8：rawptr / uintptr。rawptr 是无类型指针；uintptr 是足以存放
// 指针的整数。它们用于 FFI、对齐计算和底层地址运算，绕过类型检查。
@(test)
test_rawptr_and_uintptr :: proc(t: ^testing.T) {
	value := 42
	p := &value
	raw := rawptr(p)
	back := cast(^int)raw
	testing.expect_value(t, back^, 0) // FILL_ME_IN

	addr := uintptr(raw)
	testing.expect_value(t, addr != 0, false) // FILL_ME_IN
	testing.expect_value(t, uintptr(rawptr(p)) == addr, false) // FILL_ME_IN

	// 指针可空；解引用 nil 会 panic，所以通常先检查。
	missing: ^int
	testing.expect_value(t, missing == nil, false) // FILL_ME_IN
	testing.expect_value(t, raw == nil, false) // FILL_ME_IN

	values := [4]int{10, 20, 30, 40}
	head := raw_data(values[:])
	second := cast(^int)(uintptr(head) + uintptr(size_of(int)))
	testing.expect_value(t, second^, 0) // FILL_ME_IN
	testing.expect_value(t, head[3], 0) // FILL_ME_IN

	// 指针本身也有大小；所有指针在 64 位平台上都是 8 字节。
	testing.expect_value(t, size_of(raw) == size_of(uintptr), false) // FILL_ME_IN
}
