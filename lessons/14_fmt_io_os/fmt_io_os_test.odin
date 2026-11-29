package lesson_14_fmt_io_os

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"
import "core:testing"

// 公案 1：fmt 的格式化动词、宽度、精度和参数下标。fmt.tprintf 使用
// temp_allocator，适合短命字符串。
@(test)
test_fmt_verbs :: proc(t: ^testing.T) {
	testing.expect_value(t, fmt.tprintf("%d", 42), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%05d", 42), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%x", 255), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%#x", 255), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%b", 10), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%t", true), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%.2f", 3.14159), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%8.2f", 3.14159), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%q", "hi"), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%[1]d %[0]d", 13, 37), "") // FILL_ME_IN
	testing.expect_value(t, fmt.tprintf("%v", Point{1, 2}), "") // FILL_ME_IN

	kind := 7
	testing.expect_value(t, fmt.tprintf("%T", kind), "") // FILL_ME_IN
}

Point :: struct {
	x, y: int,
}

// 公案 2：输出到内存。strings.Builder + fmt.sbprintf 适合构造字符串；
// fmt.bprintf 适合固定栈缓冲区。两者都不会自动为你管理 Builder 的内存。
@(test)
test_fmt_to_memory :: proc(t: ^testing.T) {
	builder, err := strings.builder_make()
	testing.expect(t, err == nil)
	defer strings.builder_destroy(&builder)

	fmt.sbprintf(&builder, "%s-%d", "odin", 2026)
	built := strings.to_string(builder)
	testing.expect_value(t, built, "") // FILL_ME_IN
	testing.expect_value(t, strings.builder_len(builder), 0) // FILL_ME_IN

	buffer: [16]u8
	formatted := fmt.bprintf(buffer[:], "%d/%d", 7, 9)
	testing.expect_value(t, formatted, "") // FILL_ME_IN
}

// 公案 3：文件写入与读取。os.write_entire_file / os.read_entire_file 是
// 小型工具最常用的组合；读取的数据需要按使用的 allocator 释放。
@(test)
test_file_roundtrip :: proc(t: ^testing.T) {
	dir, dir_err := os.temp_directory(context.allocator)
	testing.expect(t, dir_err == nil)
	defer delete(dir)

	filename := fmt.tprintf("odin_koans_%d.txt", os.get_pid())
	path, path_err := filepath.join([]string{dir, filename})
	testing.expect(t, path_err == nil)
	defer delete(path)
	defer os.remove(path)

	write_err := os.write_entire_file(path, "alpha\nbeta\ngamma\n")
	testing.expect(t, write_err == nil)
	testing.expect(t, os.exists(path))

	data, read_err := os.read_entire_file(path, context.allocator)
	testing.expect(t, read_err == nil)
	defer delete(data)
	testing.expect_value(t, string(data), "") // FILL_ME_IN
	testing.expect_value(t, len(data), 0) // FILL_ME_IN
}

// 公案 4：用 os.open + fmt.fprintf 流式写入，再用 bufio.Scanner 逐行
// 读取。文件句柄必须 close；Scanner 的缓冲区需要 destroy。
@(test)
test_streams_and_scanner :: proc(t: ^testing.T) {
	dir, dir_err := os.temp_directory(context.allocator)
	testing.expect(t, dir_err == nil)
	defer delete(dir)

	filename := fmt.tprintf("odin_koans_stream_%d.txt", os.get_pid())
	path, path_err := filepath.join([]string{dir, filename})
	testing.expect(t, path_err == nil)
	defer delete(path)
	defer os.remove(path)

	file, open_err := os.open(path, {.Write, .Create, .Trunc})
	testing.expect(t, open_err == nil)
	if open_err != nil {
		return
	}
	fmt.fprintf(file, "red\n")
	fmt.fprintf(file, "green\n")
	fmt.fprintf(file, "blue\n")
	close_err := os.close(file)
	testing.expect(t, close_err == nil)

	reader, read_err := os.open(path)
	testing.expect(t, read_err == nil)
	defer os.close(reader)

	scanner: bufio.Scanner
	bufio.scanner_init(&scanner, os.to_stream(reader))
	defer bufio.scanner_destroy(&scanner)

	lines := 0
	found_green := false
	for bufio.scan(&scanner) {
		line := bufio.scanner_text(&scanner)
		lines += 1
		if line == "green" {
			found_green = true
		}
	}
	testing.expect_value(t, lines, 0) // FILL_ME_IN
	testing.expect(t, !found_green) // FILL_ME_IN
}

// 公案 5：路径操作。filepath 使用平台分隔符并做词法规范化；结果通常
// 由 allocator 分配，需要 delete。
@(test)
test_paths :: proc(t: ^testing.T) {
	joined, join_err := filepath.join([]string{"a", "b", "..", "c", "file.txt"})
	testing.expect(t, join_err == nil)
	defer delete(joined)
	expected_join := fmt.tprintf("a%cc%cfile.txt", filepath.SEPARATOR, filepath.SEPARATOR)
	testing.expect_value(t, joined, "") // FILL_ME_IN

	cleaned, clean_err := filepath.clean("a//b/./../c")
	testing.expect(t, clean_err == nil)
	defer delete(cleaned)
	testing.expect_value(t, cleaned, "") // FILL_ME_IN

	absolute, abs_err := filepath.abs(".")
	testing.expect(t, abs_err == nil)
	defer delete(absolute)
	testing.expect(t, len(absolute) == 0) // FILL_ME_IN
}

// 公案 6：os.args 与环境变量。命令行工具通过 args 接收参数，通过环境
// 变量接收部署配置；读取结果通常需要释放。
@(test)
test_args_and_environment :: proc(t: ^testing.T) {
	testing.expect(t, len(os.args) >= 1)
	testing.expect(t, len(os.args[0]) == 0) // FILL_ME_IN

	key := "ODIN_KOANS_TEST_ENV"
	testing.expect(t, os.set_env(key, "enlightened") == nil)
	defer os.unset_env(key)

	value := os.get_env(key, context.allocator)
	defer delete(value)
	testing.expect_value(t, value, "ignorant") // FILL_ME_IN
}
