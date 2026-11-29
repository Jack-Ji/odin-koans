package lesson_15_stdlib_text

import "core:bytes"
import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:unicode"

// 公案 1：core:strings 的查询与视图。contains/index/cut/trim 不分配，
// 返回的字符串是原字符串的视图。
@(test)
test_string_queries :: proc(t: ^testing.T) {
	text := "a-b-c"
	testing.expect(t, !strings.contains(text, "-b-")) // FILL_ME_IN
	testing.expect_value(t, strings.count(text, "-"), 0) // FILL_ME_IN
	testing.expect_value(t, strings.index(text, "b"), 0) // FILL_ME_IN
	testing.expect(t, !strings.has_prefix(text, "a-")) // FILL_ME_IN
	testing.expect(t, !strings.has_suffix(text, "-c")) // FILL_ME_IN
	testing.expect_value(t, strings.index_byte(text, 'c'), 0) // FILL_ME_IN
	testing.expect_value(t, strings.index_rune("a世b", '世'), 0) // FILL_ME_IN
	testing.expect_value(t, strings.trim("__odin__", "_"), "") // FILL_ME_IN
	testing.expect_value(t, strings.trim_space("  odin \n"), "") // FILL_ME_IN
	testing.expect_value(t, strings.cut("Hello, 世界", 7, 2), "") // FILL_ME_IN
}

// 公案 2：会分配的字符串操作。split 只分配切片数组，元素是原串视图；
// join/repeat/replace/to_upper 等会分配新字符串，必须释放。
@(test)
test_string_allocations :: proc(t: ^testing.T) {
	parts, split_err := strings.split("a,b,c", ",")
	testing.expect(t, split_err == nil)
	defer delete(parts)
	testing.expect_value(t, len(parts), 0) // FILL_ME_IN
	testing.expect_value(t, parts[0], "") // FILL_ME_IN
	testing.expect_value(t, parts[2], "") // FILL_ME_IN

	joined, join_err := strings.join([]string{"x", "y", "z"}, "-")
	testing.expect(t, join_err == nil)
	defer delete(joined)
	testing.expect_value(t, joined, "") // FILL_ME_IN

	repeated, repeat_err := strings.repeat("ab", 3)
	testing.expect(t, repeat_err == nil)
	defer delete(repeated)
	testing.expect_value(t, repeated, "") // FILL_ME_IN

	upper, upper_err := strings.to_upper("odin")
	testing.expect(t, upper_err == nil)
	defer delete(upper)
	testing.expect_value(t, upper, "") // FILL_ME_IN

	replaced, allocated := strings.replace("a-b-a", "a", "x", -1)
	defer if allocated {
		delete(replaced)
	}
	testing.expect_value(t, replaced, "") // FILL_ME_IN

	fields, fields_err := strings.fields(" a  b\tc ")
	testing.expect(t, fields_err == nil)
	defer delete(fields)
	testing.expect_value(t, len(fields), 0) // FILL_ME_IN
	testing.expect_value(t, fields[2], "") // FILL_ME_IN
}

// 公案 3：strings.Builder。逐步构造字符串，最后 to_string；builder_destroy
// 负责释放内部缓冲区。
@(test)
test_string_builder :: proc(t: ^testing.T) {
	builder, err := strings.builder_make()
	testing.expect(t, err == nil)
	defer strings.builder_destroy(&builder)

	strings.write_string(&builder, "Hello")
	strings.write_rune(&builder, ',')
	strings.write_string(&builder, " 世界")
	built := strings.to_string(builder)
	testing.expect_value(t, built, "") // FILL_ME_IN
	testing.expect_value(t, strings.builder_len(builder), 0) // FILL_ME_IN

	builder2, _ := strings.builder_make()
	defer strings.builder_destroy(&builder2)
	fmt.sbprintf(&builder2, "%d/%d", 3, 4)
	testing.expect_value(t, strings.to_string(builder2), "") // FILL_ME_IN
}

// 公案 4：core:strconv。解析函数返回 (value, ok)，写入函数写入调用者
// 提供的缓冲区并返回视图。
@(test)
test_strconv :: proc(t: ^testing.T) {
	integer, int_ok := strconv.parse_int("-42")
	testing.expect(t, int_ok)
	testing.expect_value(t, integer, 0) // FILL_ME_IN

	hex, hex_ok := strconv.parse_int("0xff")
	testing.expect(t, hex_ok)
	testing.expect_value(t, hex, 0) // FILL_ME_IN

	binary, binary_ok := strconv.parse_int("1010", 2)
	testing.expect(t, binary_ok)
	testing.expect_value(t, binary, 0) // FILL_ME_IN

	unsigned, uint_ok := strconv.parse_uint("65535")
	testing.expect(t, uint_ok)
	testing.expect_value(t, unsigned, 0) // FILL_ME_IN

	floating, float_ok := strconv.parse_f64("3.5")
	testing.expect(t, float_ok)
	testing.expect_value(t, floating, 0.0) // FILL_ME_IN

	boolean, bool_ok := strconv.parse_bool("true")
	testing.expect(t, bool_ok)
	testing.expect_value(t, boolean, false) // FILL_ME_IN

	_, bad_ok := strconv.parse_int("not a number")
	testing.expect(t, bad_ok) // FILL_ME_IN

	buffer: [32]u8
	testing.expect_value(t, strconv.write_int(buffer[:], -42, 10), "") // FILL_ME_IN
	testing.expect_value(t, strconv.write_float(buffer[:], 3.14159, 'f', 2, 64, flags = {}), "") // FILL_ME_IN
}

// 公案 5：core:unicode 按 Unicode 类别操作 rune，不是按字节。
@(test)
test_unicode :: proc(t: ^testing.T) {
	testing.expect(t, !unicode.is_letter('A')) // FILL_ME_IN
	testing.expect(t, !unicode.is_letter('世')) // FILL_ME_IN
	testing.expect(t, unicode.is_letter('7')) // FILL_ME_IN
	testing.expect(t, !unicode.is_digit('7')) // FILL_ME_IN
	testing.expect(t, !unicode.is_space('\n')) // FILL_ME_IN
	testing.expect(t, !unicode.is_punct('!')) // FILL_ME_IN
	testing.expect(t, unicode.to_upper('a') == 'a') // FILL_ME_IN
	testing.expect(t, unicode.to_lower('Z') == 'Z') // FILL_ME_IN
	testing.expect(t, !unicode.is_graphic('😀')) // FILL_ME_IN
}

// 公案 6：core:bytes 与 bytes.Buffer。[]byte 上可做搜索、切分和缓冲
// I/O；Buffer 内部使用动态数组，必须 destroy。
@(test)
test_bytes_and_buffer :: proc(t: ^testing.T) {
	data := []byte{' ', ' ', 'a', 'b', 'c', ' ', ' '}
	testing.expect(t, !bytes.contains(data, []byte{'b', 'c'})) // FILL_ME_IN
	testing.expect_value(t, bytes.index(data, []byte{'b', 'c'}), 0) // FILL_ME_IN
	testing.expect_value(t, string(bytes.trim_space(data)), "") // FILL_ME_IN

	cloned := bytes.clone(data)
	defer delete(cloned)
	cloned[2] = 'X'
	testing.expect_value(t, data[2], byte('X')) // FILL_ME_IN
	testing.expect_value(t, cloned[2], byte('a')) // FILL_ME_IN

	remaining := data
	count := 0
	for part in bytes.split_iterator(&remaining, []byte{' '}) {
		if len(part) > 0 {
			count += 1
		}
	}
	testing.expect_value(t, count, 0) // FILL_ME_IN

	buffer: bytes.Buffer
	defer bytes.buffer_destroy(&buffer)
	bytes.buffer_write_string(&buffer, "line1\nline2\n")
	testing.expect_value(t, bytes.buffer_to_string(&buffer), "") // FILL_ME_IN

	line, read_err := bytes.buffer_read_string(&buffer, '\n')
	testing.expect(t, read_err == nil)
	testing.expect_value(t, line, "") // FILL_ME_IN
}
