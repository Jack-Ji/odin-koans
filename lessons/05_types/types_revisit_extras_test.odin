package lesson_05_types

import "core:testing"

// 公案 9：Maybe(^T) 与隐式 selector。指针的 Maybe 不需要 tag，
// 零值就是 nil；枚举值可以省略类型名写成 .Member。
@(test)
test_maybe_pointer_and_implicit_selectors :: proc(t: ^testing.T) {
	p: Maybe(^int)
	testing.expect_value(t, p == nil, false) // FILL_ME_IN
	testing.expect_value(t, size_of(Maybe(^int)) == size_of(^int), false) // FILL_ME_IN

	value := 7
	p = &value
	got, ok := p.?
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, got^, 0) // FILL_ME_IN

	Color :: enum {Red, Green, Blue}
	color: Color = .Green
	testing.expect_value(t, color == .Green, false) // FILL_ME_IN

	allowed := bit_set[Color]{.Red, .Blue}
	testing.expect_value(t, .Blue in allowed, false) // FILL_ME_IN
	testing.expect_value(t, .Green in allowed, false) // FILL_ME_IN

	names := make(map[Color]string)
	defer delete(names)
	names[.Red] = "red"
	testing.expect_value(t, names[.Red], "") // FILL_ME_IN
	testing.expect_value(t, names[Color.Blue], "") // FILL_ME_IN
}

// 公案 10：枚举数组的范围初始化。`.A ..= .C = 1` 把一段枚举成员
// 初始化为同一个值；#sparse 数组用于不连续的枚举值。
Level :: enum {
	Low,
	Medium,
	High,
	Extreme,
}

Sparse_Key :: enum {
	A = 1,
	B = 10,
}

@(test)
test_enum_range_array_literals :: proc(t: ^testing.T) {
	levels := [Level]int{.Low ..= .High = 1, .Extreme = 16}
	testing.expect_value(t, levels[.Low], 0) // FILL_ME_IN
	testing.expect_value(t, levels[.Medium], 0) // FILL_ME_IN
	testing.expect_value(t, levels[.High], 0) // FILL_ME_IN
	testing.expect_value(t, levels[.Extreme], 0) // FILL_ME_IN
	testing.expect_value(t, len(levels), 0) // FILL_ME_IN

	sparse := #sparse[Sparse_Key]string{
		.A = "a",
		.B = "b",
	}
	testing.expect_value(t, sparse[.A], "") // FILL_ME_IN
	testing.expect_value(t, sparse[.B], "") // FILL_ME_IN
	testing.expect_value(t, len(sparse) > len(Sparse_Key), false) // FILL_ME_IN

	// 部分 switch：只处理关心的枚举成员，其余保持默认值。
	describe :: proc(level: Level) -> string {
		#partial switch level {
		case .Extreme:
			return "extreme"
		}
		return "ordinary"
	}
	testing.expect_value(t, describe(.Medium), "") // FILL_ME_IN
	testing.expect_value(t, describe(.Extreme), "") // FILL_ME_IN
}
