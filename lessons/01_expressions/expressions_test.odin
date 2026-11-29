package lesson_01_expressions

import "core:testing"
import "core:unicode/utf8"

// 公案 1：数字字面量。Odin 支持十进制、二进制 (0b)、八进制 (0o) 和
// 十六进制 (0x) 字面量；下划线 _ 可以放在数字之间提高可读性。
@(test)
test_integer_literals :: proc(t: ^testing.T) {
	testing.expect_value(t, 0b1010, 0) // FILL_ME_IN
	testing.expect_value(t, 0o17, 0) // FILL_ME_IN
	testing.expect_value(t, 0x1F, 0) // FILL_ME_IN
	testing.expect_value(t, 1_000_000, 1_000_000)
	testing.expect_value(t, 0b1111_0000, 0) // FILL_ME_IN
	testing.expect_value(t, 'A', 0) // FILL_ME_IN
}

// 公案 2：算术运算。Odin 的整数除法向零截断，% 是余数，%% 是
// “向下取整”的余数（总是与除数同号）。注意运算符优先级。
@(test)
test_arithmetic :: proc(t: ^testing.T) {
	testing.expect_value(t, 7 / 2, 0) // FILL_ME_IN
	testing.expect_value(t, 7 % 2, 0) // FILL_ME_IN
	testing.expect_value(t, -7 / 2, 0) // FILL_ME_IN
	testing.expect_value(t, -7 % 2, 0) // FILL_ME_IN
	testing.expect_value(t, -7 %% 2, 0) // FILL_ME_IN
	testing.expect_value(t, 2 + 3 * 4, 0) // FILL_ME_IN
	testing.expect_value(t, (2 + 3) * 4, 20)
}

// 公案 3：布尔运算和短路求值。&& 与 || 只在必要时计算右侧。
@(test)
test_booleans_and_short_circuit :: proc(t: ^testing.T) {
	calls := 0
	bump :: proc(counter: ^int) -> bool {
		counter^ += 1
		return true
	}

	false_and := false && bump(&calls)
	testing.expect(t, !false_and)
	testing.expect_value(t, calls, 1) // FILL_ME_IN

	true_or := true || bump(&calls)
	testing.expect(t, true_or)
	testing.expect_value(t, calls, 1) // FILL_ME_IN

	true_and := true && bump(&calls)
	testing.expect(t, true_and)
	testing.expect_value(t, calls, 0) // FILL_ME_IN

	testing.expect_value(t, 3 < 4, true)
	testing.expect_value(t, 3 >= 4, false)
	testing.expect_value(t, 3 != 4, true)
	testing.expect(t, !(3 == 4))
}

// 公案 4：按位运算。~ 是二元异或（不是 C 的按位取反），&~ 是
// “与非/差集”，<< 和 >> 是移位。
@(test)
test_bitwise_operators :: proc(t: ^testing.T) {
	a := 0b1100
	b := 0b1010

	testing.expect_value(t, a & b, 0) // FILL_ME_IN
	testing.expect_value(t, a | b, 0) // FILL_ME_IN
	testing.expect_value(t, a ~ b, 0) // FILL_ME_IN
	testing.expect_value(t, a &~ b, 0) // FILL_ME_IN
	testing.expect_value(t, a << 2, 0) // FILL_ME_IN
	testing.expect_value(t, a >> 2, 0) // FILL_ME_IN
	testing.expect_value(t, 1 << 3 | 1, 0) // FILL_ME_IN
}

// 公案 5：浮点字面量与精度。默认浮点字面量是 f64；f32/f64 之间的
// 赋值需要显式转换。浮点数一般不要用 == 比较。
@(test)
test_floats :: proc(t: ^testing.T) {
	scale := 1.5e3
	testing.expect_value(t, scale, 0.0) // FILL_ME_IN

	third := 1.0 / 3.0
	testing.expect(t, third > 0.333 && third < 0.334)

	tenth := 0.1
	fifth := 0.2
	three_tenths := 0.3
	tenth_plus_fifth := tenth + fifth
	testing.expect(t, tenth_plus_fifth != three_tenths)
	testing.expect(t, abs(tenth_plus_fifth - three_tenths) < 0.000001)

	narrow := f32(0.1)
	testing.expect(t, f64(narrow) != 0.1)
	testing.expect_value(t, size_of(narrow), 0) // FILL_ME_IN
	testing.expect_value(t, size_of(1.0), 0) // FILL_ME_IN
}

// 公案 6：字符串、rune 与 UTF-8。len(string) 返回字节数，而不是
// 字符数；for ... in string 按 rune（Unicode 码点）迭代。
@(test)
test_strings_and_runes :: proc(t: ^testing.T) {
	text := "Hellope, 世界"
	testing.expect_value(t, len(text), 0) // FILL_ME_IN
	testing.expect_value(t, utf8.rune_count(text), 0) // FILL_ME_IN
	testing.expect_value(t, text[0], u8('H'))

	first_rune: rune
	for r in text {
		first_rune = r
		break
	}
	testing.expect_value(t, first_rune, 'H')

	emoji := "😀"
	testing.expect_value(t, len(emoji), 0) // FILL_ME_IN
	testing.expect_value(t, utf8.rune_count(emoji), 0) // FILL_ME_IN

	raw := `raw \n stays two characters`
	testing.expect_value(t, len(raw), 0) // FILL_ME_IN
}

// 公案 7：三元运算符与编译期类型查询。Odin 的三元表达式是
// cond ? if_true : if_false。
@(test)
test_ternary_and_type_of :: proc(t: ^testing.T) {
	value := 10
	kind := value > 5 ? "small" : "big" // FILL_ME_IN
	testing.expect_value(t, kind, "big")

	integer := 1
	floating := 1.0
	character := 'x'
	text := "x"
	flag := true

	testing.expect(t, type_of(integer) == int)
	testing.expect(t, type_of(floating) == f64)
	testing.expect(t, type_of(character) == rune)
	testing.expect(t, type_of(text) == string)
	testing.expect(t, type_of(flag) == bool)
}
