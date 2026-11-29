package lesson_09_structs_unions

import "core:reflect"
import "core:testing"

// 公案 1：结构体。所有字段都可以在字面量中按位置写，也可以只写部分
// 字段；未写字段保持零值。结构体赋值是值复制。
Point :: struct {
	x, y: int,
}

@(test)
test_struct_basics :: proc(t: ^testing.T) {
	p := Point{1, 2}
	testing.expect_value(t, p.x, 0) // FILL_ME_IN
	testing.expect_value(t, p.y, 0) // FILL_ME_IN

	partial := Point{y = 7}
	testing.expect_value(t, partial.x, 7) // FILL_ME_IN
	testing.expect_value(t, partial.y, 0) // FILL_ME_IN

	copied := p
	copied.x = 100
	testing.expect_value(t, p.x, 100) // FILL_ME_IN
	testing.expect_value(t, copied.x, 1) // FILL_ME_IN
	testing.expect(t, p == Point{0, 0}) // FILL_ME_IN

	zero: Point
	testing.expect_value(t, zero, Point{1, 2}) // FILL_ME_IN
}

// 公案 2：嵌套结构体与 using 字段提升。using 把内层字段“提升”到外层，
// 可以写 entity.x 而不是 entity.position.x。
Vector2 :: struct {
	x, y: f32,
}

Entity :: struct {
	id: int,
	using position: Vector2,
	name: string,
}

@(test)
test_nested_structs_and_using :: proc(t: ^testing.T) {
	e := Entity{
		id = 7,
		position = {x = 3, y = 4},
		name = "player",
	}
	testing.expect_value(t, e.x, 0) // FILL_ME_IN
	testing.expect_value(t, e.y, 0) // FILL_ME_IN
	testing.expect_value(t, e.position.x, 0) // FILL_ME_IN
	testing.expect_value(t, e.name, "") // FILL_ME_IN

	e.x = 10
	testing.expect_value(t, e.position.x, 10)
	testing.expect_value(t, e.position, Vector2{0, 0}) // FILL_ME_IN
}

// 公案 3：内存布局。普通结构体会按对齐填充；#packed 移除填充。
// offset_of 和 size_of 都是编译期常量。
Padded :: struct {
	a: u8,
	b: u32,
}

Packed :: struct #packed {
	a: u8,
	b: u32,
}

@(test)
test_layout_control :: proc(t: ^testing.T) {
	testing.expect_value(t, size_of(Padded), 0) // FILL_ME_IN
	testing.expect_value(t, offset_of(Padded, b), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(Packed), 0) // FILL_ME_IN
	testing.expect_value(t, offset_of(Packed, b), 0) // FILL_ME_IN
	testing.expect_value(t, offset_of(Packed, a), 1) // FILL_ME_IN
}

// 公案 4：结构体字段标签。标签字符串可以通过反射在运行时读取，
// 序列化库（JSON、TOML、flags 等）依赖它们。
Config :: struct {
	host: string `json:"host"`,
	port: int    `json:"port,omitempty"`,
}

@(test)
test_struct_tags :: proc(t: ^testing.T) {
	host := reflect.struct_field_by_name(Config, "host")
	testing.expect_value(t, host.name, "") // FILL_ME_IN
	testing.expect_value(t, string(host.tag), "") // FILL_ME_IN

	port := reflect.struct_field_by_name(Config, "port")
	testing.expect_value(t, string(port.tag), "") // FILL_ME_IN

	names := reflect.struct_field_names(Config)
	testing.expect_value(t, len(names), 0) // FILL_ME_IN
	testing.expect_value(t, names[0], "") // FILL_ME_IN
	testing.expect_value(t, names[1], "") // FILL_ME_IN
}

// 公案 5：union（带标签联合）。union 的零值是 nil；一次只能保存一种
// 类型。类型断言 v.(T) 在类型不符时 panic，v.(T) 的逗号 ok 形式不会。
Value :: union {
	int,
	string,
	bool,
}

@(test)
test_unions_and_type_assertions :: proc(t: ^testing.T) {
	v: Value
	testing.expect(t, v != nil) // FILL_ME_IN

	v = 42
	n := v.(int)
	testing.expect_value(t, n, 0) // FILL_ME_IN

	_, is_string := v.(string)
	testing.expect(t, is_string) // FILL_ME_IN
	_, is_int := v.(int)
	testing.expect(t, !is_int) // FILL_ME_IN

	v = "odin"
	text := v.(string)
	testing.expect_value(t, text, "") // FILL_ME_IN
}

// 公案 6：类型 switch。switch v in union_value 会按实际保存的类型分支。
@(test)
test_type_switch :: proc(t: ^testing.T) {
	summarize :: proc(value: Value) -> string {
		switch inner in value {
		case int:
			if inner > 0 {
				return "positive int"
			}
			return "non-positive int"
		case string:
			return "string"
		case bool:
			return "bool"
		case:
			return "nil"
		}
	}

	testing.expect_value(t, summarize(5), "") // FILL_ME_IN
	testing.expect_value(t, summarize(-1), "") // FILL_ME_IN
	testing.expect_value(t, summarize("hello"), "") // FILL_ME_IN
	testing.expect_value(t, summarize(true), "") // FILL_ME_IN
	testing.expect_value(t, summarize(nil), "") // FILL_ME_IN
}
