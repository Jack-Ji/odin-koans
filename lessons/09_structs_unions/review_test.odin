package lesson_09_structs_unions

import "core:testing"

// 混合复习：using 字段提升、结构体数组与 union 类型 switch。
Review_Point :: struct {
	x, y: int,
}

Review_Entity :: struct {
	using point: Review_Point,
	name:        string,
}

@(test)
test_mixed_review :: proc(t: ^testing.T) {
	e := Review_Entity{point = {3, 4}, name = "player"}
	testing.expect_value(t, e.x, 0) // FILL_ME_IN
	testing.expect_value(t, e.point.y, 0) // FILL_ME_IN
	testing.expect_value(t, e.name, "") // FILL_ME_IN

	Value :: union {
		int,
		string,
	}
	v: Value = 42
	switch inner in v {
	case int:
		testing.expect_value(t, inner, 0) // FILL_ME_IN
	case string:
		testing.expect(t, false)
	}
}
