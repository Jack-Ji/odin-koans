package lesson_09_structs_unions

import "core:testing"

// 公案 9：union 的 #partial switch。完整类型 switch 必须覆盖所有成员和
// nil；#partial 只处理列出的类型，其余走后续代码或 case:。
Choice :: union {
	int,
	bool,
}

partial_kind :: proc(value: Choice) -> string {
	#partial switch _ in value {
	case int:
		return "int"
	}
	return "other"
}

full_kind :: proc(value: Choice) -> string {
	switch inner in value {
	case int:
		return inner > 0 ? "positive int" : "non-positive int"
	case bool:
		return inner ? "true" : "false"
	case:
		return "nil"
	}
}

@(test)
test_partial_union_switch :: proc(t: ^testing.T) {
	testing.expect_value(t, partial_kind(123), "") // FILL_ME_IN
	testing.expect_value(t, partial_kind(true), "") // FILL_ME_IN
	testing.expect_value(t, partial_kind(nil), "") // FILL_ME_IN

	testing.expect_value(t, full_kind(42), "") // FILL_ME_IN
	testing.expect_value(t, full_kind(-1), "") // FILL_ME_IN
	testing.expect_value(t, full_kind(false), "") // FILL_ME_IN
	testing.expect_value(t, full_kind(nil), "") // FILL_ME_IN
}
