package lesson_05_types

import "core:testing"

// 公案 1：整数宽度、符号与范围。byte 是 u8 的别名。需要明确宽度时使用
// i8/u16/i64 等类型；一般用途优先选择 int。
@(test)
test_integer_widths :: proc(t: ^testing.T) {
	testing.expect_value(t, size_of(i8), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(u16), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(i32), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(i64), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(i128), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(byte), size_of(u8))

	testing.expect_value(t, min(i8), 0) // FILL_ME_IN
	testing.expect_value(t, max(i8), 0) // FILL_ME_IN
	testing.expect_value(t, min(u8), 1) // FILL_ME_IN
	testing.expect_value(t, max(u8), 0) // FILL_ME_IN

	big := u16(250) + 10
	testing.expect_value(t, big, 0) // FILL_ME_IN
	narrow := u8(big)
	testing.expect_value(t, narrow, 0) // FILL_ME_IN
}

// 公案 2：类型别名与 distinct 类型。别名 (Alias :: int) 与底层类型完全
// 相同；distinct 会创建新的类型，不能与底层类型直接混用。
Alias_Int :: int
User_Id :: distinct int

@(test)
test_aliases_and_distinct_types :: proc(t: ^testing.T) {
	alias_value: Alias_Int = 5
	plain: int = alias_value
	testing.expect_value(t, plain, 0) // FILL_ME_IN
	testing.expect(t, type_of(alias_value) == User_Id) // FILL_ME_IN

	user := User_Id(42)
	raw := int(user)
	testing.expect_value(t, raw, 0) // FILL_ME_IN
	testing.expect(t, type_of(user) == User_Id) // FILL_ME_IN
	testing.expect(t, type_of(user) != int) // FILL_ME_IN
	#assert(size_of(User_Id) == size_of(int))
}

// 公案 3：枚举。枚举成员从 0 开始，也可以显式赋值；枚举会自动获得
// 对应类型的 min/max。
Direction :: enum {
	North,
	East,
	South,
	West,
}

Status :: enum {
	Ok       = 200,
	NotFound = 404,
}

@(test)
test_enums :: proc(t: ^testing.T) {
	testing.expect_value(t, int(Direction.North), 1) // FILL_ME_IN
	testing.expect_value(t, int(Direction.West), 0) // FILL_ME_IN
	testing.expect_value(t, int(Status.Ok), 0) // FILL_ME_IN
	testing.expect_value(t, min(Direction), Direction.West) // FILL_ME_IN
	testing.expect_value(t, max(Direction), Direction.North) // FILL_ME_IN

	ordinals := 0
	for direction, index in Direction {
		ordinals += index
		testing.expect(t, direction == Direction(index))
	}
	testing.expect_value(t, ordinals, 0) // FILL_ME_IN
}

// 公案 4：枚举值也可以作为固定长度数组的下标，得到“枚举数组”。
Direction_Vector :: [Direction][2]int

@(test)
test_enumerated_arrays :: proc(t: ^testing.T) {
	vectors := Direction_Vector{
		.North = {0, -1},
		.East  = {1, 0},
		.South = {0, 1},
		.West  = {-1, 0},
	}
	testing.expect_value(t, vectors[.North], [2]int{0, 0}) // FILL_ME_IN
	testing.expect_value(t, vectors[.West], [2]int{0, 0}) // FILL_ME_IN
	testing.expect_value(t, vectors[Direction.South][1], 0) // FILL_ME_IN
	testing.expect_value(t, len(vectors), 4)
}

// 公案 5：bit_set 是位集合，元素类型可以是枚举或整数范围。集合支持
// 并、交、差、对称差，以及 in / not_in 和 card。
Permission :: enum {
	Read,
	Write,
	Execute,
}

Permissions :: bit_set[Permission]

@(test)
test_bit_sets :: proc(t: ^testing.T) {
	p := Permissions{.Read, .Write}
	testing.expect_value(t, card(p), 0) // FILL_ME_IN
	testing.expect(t, .Read not_in p) // FILL_ME_IN
	testing.expect(t, .Execute in p) // FILL_ME_IN

	p += {.Execute}
	testing.expect_value(t, card(p), 0) // FILL_ME_IN

	read_only := p & {.Read}
	testing.expect_value(t, card(read_only), 0) // FILL_ME_IN

	difference := p - {.Read}
	testing.expect(t, .Read not_in difference)
	testing.expect(t, .Write in difference)

	p = p ~ {.Write, .Execute}
	testing.expect(t, p == {.Read})
}

// 公案 6：Maybe(T) 表示“可能有值”。零值是 nil；取值用 .?，可以配合
// or_else 提供默认值。
@(test)
test_maybe :: proc(t: ^testing.T) {
	missing: Maybe(int)
	testing.expect(t, missing == nil)
	testing.expect_value(t, missing.? or_else 99, 0) // FILL_ME_IN

	found := Maybe(int)(42)
	testing.expect(t, found == nil) // FILL_ME_IN
	value, ok := found.?
	testing.expect(t, ok)
	testing.expect_value(t, value, 0) // FILL_ME_IN

	other: Maybe(string)
	text, has_text := other.?
	testing.expect(t, has_text) // FILL_ME_IN
	testing.expect_value(t, text, "maybe") // FILL_ME_IN
}
