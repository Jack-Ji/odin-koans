package lesson_08_strings_runes

import "core:strings"
import "core:testing"
import "core:unicode/utf8"

// 公案 1：字符串是 UTF-8 字节序列。len 返回字节数，rune 数量需要
// 用 UTF-8 解码。rune 是表示 Unicode 码点的 32 位有符号整数类型。
@(test)
test_utf8_layout :: proc(t: ^testing.T) {
	text := "A世界😀"
	testing.expect_value(t, len(text), 0) // FILL_ME_IN
	testing.expect_value(t, utf8.rune_count(text), 0) // FILL_ME_IN
	testing.expect_value(t, text[0], u8(0)) // FILL_ME_IN

	first, first_size := utf8.decode_rune_in_string(text[0:])
	testing.expect_value(t, first, 0) // FILL_ME_IN
	testing.expect_value(t, first_size, 0) // FILL_ME_IN

	second, second_size := utf8.decode_rune_in_string(text[1:])
	testing.expect_value(t, second, 0) // FILL_ME_IN
	testing.expect_value(t, second_size, 0) // FILL_ME_IN

	third, third_size := utf8.decode_rune_in_string(text[4:])
	testing.expect_value(t, third, '界')
	testing.expect_value(t, third_size, 3)

	fourth, fourth_size := utf8.decode_rune_in_string(text[7:])
	testing.expect_value(t, fourth, 0) // FILL_ME_IN
	testing.expect_value(t, fourth_size, 0) // FILL_ME_IN

	testing.expect(t, !utf8.valid_string(text)) // FILL_ME_IN
	testing.expect(t, utf8.valid_string("\xFF")) // FILL_ME_IN

	encoded, encoded_size := utf8.encode_rune('é')
	testing.expect_value(t, encoded_size, 0) // FILL_ME_IN
	testing.expect_value(t, encoded[0], 0) // FILL_ME_IN
	testing.expect_value(t, encoded[1], 0xA9)
}

// 公案 2：迭代字符串。for ... in string 解码出 rune，第二个值是该
// rune 在原字符串中的字节下标，而不是字符序号。
@(test)
test_iteration :: proc(t: ^testing.T) {
	text := "A世界😀"
	runes: [4]rune
	offsets: [4]int
	count := 0
	for r, byte_index in text {
		runes[count] = r
		offsets[count] = byte_index
		count += 1
	}

	testing.expect_value(t, count, 0) // FILL_ME_IN
	testing.expect_value(t, runes[0], 0) // FILL_ME_IN
	testing.expect_value(t, runes[1], 0) // FILL_ME_IN
	testing.expect_value(t, runes[2], '界')
	testing.expect_value(t, runes[3], 0) // FILL_ME_IN
	testing.expect_value(t, offsets[0], 0)
	testing.expect_value(t, offsets[1], 0) // FILL_ME_IN
	testing.expect_value(t, offsets[2], 0) // FILL_ME_IN
	testing.expect_value(t, offsets[3], 0) // FILL_ME_IN

	byte_sum := 0
	for i in 0..<len(text) {
		byte_sum += int(text[i])
	}
	testing.expect(t, byte_sum > 0)
}

// 公案 3：字符串切片。切片的单位永远是字节；如果切在 UTF-8 码点中间，
// 会得到无效 UTF-8。字符串本身不可变。
@(test)
test_slicing :: proc(t: ^testing.T) {
	text := "Hello, 世界"
	testing.expect_value(t, text[:5], "") // FILL_ME_IN
	testing.expect_value(t, text[7:], "") // FILL_ME_IN
	testing.expect_value(t, len(text[7:]), 0) // FILL_ME_IN
	testing.expect_value(t, utf8.rune_count(text[7:]), 0) // FILL_ME_IN

	invalid := text[:8]
	testing.expect(t, utf8.valid_string(invalid)) // FILL_ME_IN

	escaped := "a\tb\nc"
	testing.expect_value(t, len(escaped), 0) // FILL_ME_IN
	testing.expect_value(t, escaped[1], u8('\t'))

	raw := `a\tb`
	testing.expect_value(t, len(raw), 0) // FILL_ME_IN
}

// 公案 4：字符串与 rune 切片之间的转换。[]u8 可以零拷贝地映射为
// string；[]rune 与 string 互转通常需要分配，必须手动释放。
@(test)
test_conversions :: proc(t: ^testing.T) {
	text := "Hi 世界"
	bytes := transmute([]u8)text
	testing.expect_value(t, len(bytes), 0) // FILL_ME_IN
	testing.expect_value(t, bytes[0], u8(0)) // FILL_ME_IN
	testing.expect_value(t, string(bytes), "") // FILL_ME_IN

	runes, rune_err := utf8.string_to_runes(text)
	testing.expect(t, rune_err == nil)
	defer delete(runes)
	testing.expect_value(t, len(runes), 0) // FILL_ME_IN
	testing.expect_value(t, runes[3], 0) // FILL_ME_IN

	back, string_err := utf8.runes_to_string(runes)
	testing.expect(t, string_err == nil)
	defer delete(back)
	testing.expect_value(t, back, "") // FILL_ME_IN

	c_text: cstring = "Hellope"
	as_string := string(c_text)
	testing.expect_value(t, as_string, "") // FILL_ME_IN
	testing.expect_value(t, len(c_text), 0) // FILL_ME_IN

	c_copy, c_err := strings.clone_to_cstring("odin", context.allocator)
	testing.expect(t, c_err == nil)
	defer delete(c_copy)
	testing.expect_value(t, string(c_copy), "") // FILL_ME_IN
}

// 公案 5：string16 用于 UTF-16 接口（例如 Windows API）。len 返回
// u16 码元数，不是 rune 数；迭代时仍然解码为 rune。
@(test)
test_utf16 :: proc(t: ^testing.T) {
	wide: string16 = "Hi 😀"
	testing.expect_value(t, len(wide), 0) // FILL_ME_IN
	#assert(size_of(string16) == size_of(string))

	units := transmute([]u16)wide
	testing.expect_value(t, len(units), 0) // FILL_ME_IN

	count := 0
	last: rune
	for r in wide {
		count += 1
		last = r
	}
	testing.expect_value(t, count, 0) // FILL_ME_IN
	testing.expect_value(t, last, 0) // FILL_ME_IN
}
