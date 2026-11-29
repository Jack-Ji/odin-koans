package lesson_25_core_io

import "core:bufio"
import "core:bytes"
import "core:io"
import "core:strings"
import "core:testing"

// 公案 1：自定义流。io.Stream 只是一对 (procedure, data)。实现
// Stream_Proc 的 .Read / .Seek / .Size 后，所有 io 辅助过程都能使用它。
Mem_Stream :: struct {
	data: []byte,
	pos:  int,
}

mem_stream_proc :: proc(stream_data: rawptr, mode: io.Stream_Mode, p: []byte, offset: i64, whence: io.Seek_From) -> (n: i64, err: io.Error) {
	m := cast(^Mem_Stream)stream_data
	#partial switch mode {
	case .Read:
		if m.pos >= len(m.data) {
			return 0, .EOF
		}
		n = i64(copy(p, m.data[m.pos:]))
		m.pos += int(n)
		return n, nil
	case .Seek:
		abs := m.pos
		switch whence {
		case .Start:   abs = int(offset)
		case .Current: abs = m.pos + int(offset)
		case .End:     abs = len(m.data) + int(offset)
		}
		if abs < 0 || abs > len(m.data) {
			return 0, .Invalid_Offset
		}
		m.pos = abs
		return i64(abs), nil
	case .Size:
		return i64(len(m.data)), nil
	case .Close, .Flush, .Destroy:
		return 0, nil
	case .Query:
		return io.query_utility({.Read, .Seek, .Size, .Query})
	case:
		return 0, .Unsupported
	}
}

@(test)
test_custom_stream :: proc(t: ^testing.T) {
	data := transmute([]byte)string("hellope 世界")
	m := Mem_Stream{data = data}
	s := io.Stream{procedure = mem_stream_proc, data = &m}

	head: [7]u8
	n, err := io.read_full(s, head[:])
	testing.expect_value(t, err, nil)
	testing.expect_value(t, n, 0) // FILL_ME_IN
	testing.expect_value(t, string(head[:]), "") // FILL_ME_IN

	ch, size, rune_err := io.read_rune(s)
	testing.expect_value(t, rune_err, nil)
	testing.expect_value(t, ch, 0) // FILL_ME_IN
	testing.expect_value(t, size, 0) // FILL_ME_IN

	pos, seek_err := io.seek(s, 0, .Start)
	testing.expect_value(t, seek_err, nil)
	testing.expect_value(t, pos, 0) // FILL_ME_IN

	stream_size, size_err := io.size(s)
	testing.expect_value(t, size_err, nil)
	testing.expect_value(t, stream_size, 0) // FILL_ME_IN

	first, byte_err := io.read_byte(s)
	testing.expect_value(t, byte_err, nil)
	testing.expect_value(t, first, 0) // FILL_ME_IN
}

// 公案 2：bytes.Buffer 同时是 Reader / Writer / Seeker。写入后回到开头，
// 用 io.copy 整体搬运；io.read_at 不改变当前位置。
@(test)
test_buffer_copy_and_read_at :: proc(t: ^testing.T) {
	src: bytes.Buffer
	defer bytes.buffer_destroy(&src)
	w := bytes.buffer_to_stream(&src)

	n, err := io.write_string(w, "alpha,beta")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, n, 0) // FILL_ME_IN
	testing.expect_value(t, bytes.buffer_to_string(&src), "") // FILL_ME_IN

	tail: [5]u8
	at_n, at_err := io.read_at(w, tail[:], 6)
	testing.expect_value(t, at_err, nil)
	testing.expect_value(t, at_n, 0) // FILL_ME_IN
	testing.expect_value(t, string(tail[:4]), "") // FILL_ME_IN

	_, seek_err := io.seek(w, 0, .Start)
	testing.expect_value(t, seek_err, nil)

	dst: bytes.Buffer
	defer bytes.buffer_destroy(&dst)
	copied, copy_err := io.copy(bytes.buffer_to_stream(&dst), w)
	testing.expect_value(t, copy_err, nil)
	testing.expect_value(t, copied, 0) // FILL_ME_IN
	testing.expect_value(t, bytes.buffer_to_string(&dst), "") // FILL_ME_IN
}

// 公案 3：组合流。Limited_Reader 截断输入；Multi_Reader 首尾相接；
// Multi_Writer 把同一份数据广播给每个 writer。
@(test)
test_composed_streams :: proc(t: ^testing.T) {
	r: strings.Reader
	full := strings.to_reader(&r, "abcdef")

	limited: io.Limited_Reader
	lr := io.limited_reader_init(&limited, full, 3)
	part: [8]u8
	n, err := io.read_full(lr, part[:3])
	testing.expect_value(t, err, nil)
	testing.expect_value(t, n, 0) // FILL_ME_IN
	testing.expect_value(t, string(part[:3]), "") // FILL_ME_IN
	_, eof_err := io.read(lr, part[:1])
	testing.expect_value(t, eof_err == .EOF, false) // FILL_ME_IN

	r1, r2: strings.Reader
	mr: io.Multi_Reader
	multi := io.multi_reader_init(&mr, strings.to_reader(&r1, "foo"), strings.to_reader(&r2, "bar"))
	defer io.multi_reader_destroy(&mr)
	joined: [6]u8
	joined_n, joined_err := io.read_full(multi, joined[:])
	testing.expect_value(t, joined_err, nil)
	testing.expect_value(t, joined_n, 0) // FILL_ME_IN
	testing.expect_value(t, string(joined[:]), "") // FILL_ME_IN

	a: bytes.Buffer
	defer bytes.buffer_destroy(&a)
	b: bytes.Buffer
	defer bytes.buffer_destroy(&b)
	mw: io.Multi_Writer
	broadcast := io.multi_writer_init(&mw, bytes.buffer_to_stream(&a), bytes.buffer_to_stream(&b))
	defer io.multi_writer_destroy(&mw)
	_, write_err := io.write_string(broadcast, "same")
	testing.expect_value(t, write_err, nil)
	testing.expect_value(t, bytes.buffer_to_string(&a), "") // FILL_ME_IN
	testing.expect_value(t, bytes.buffer_to_string(&b), "") // FILL_ME_IN
}

// 公案 4：bufio 缓冲。Scanner 按行交付 token；Writer 只有 flush 后
// 才把内容交给底层流。token 只在下次 scan 前有效。
@(test)
test_bufio_scanner_and_writer :: proc(t: ^testing.T) {
	sr: strings.Reader
	src := strings.to_reader(&sr, "one\ntwo\nthree\n")

	scanner: bufio.Scanner
	bufio.scanner_init(&scanner, src)
	defer bufio.scanner_destroy(&scanner)

	lines := 0
	first: string
	for bufio.scan(&scanner) {
		lines += 1
		if lines == 1 {
			first = strings.clone(bufio.scanner_text(&scanner))
		}
	}
	defer delete(first)
	testing.expect_value(t, lines, 0) // FILL_ME_IN
	testing.expect_value(t, first, "") // FILL_ME_IN

	dst: bytes.Buffer
	defer bytes.buffer_destroy(&dst)
	bw: bufio.Writer
	bufio.writer_init(&bw, bytes.buffer_to_stream(&dst))
	defer bufio.writer_destroy(&bw)

	written, write_err := bufio.writer_write_string(&bw, "buffered")
	testing.expect_value(t, write_err, nil)
	testing.expect_value(t, written, 0) // FILL_ME_IN
	testing.expect_value(t, bytes.buffer_to_string(&dst), "") // FILL_ME_IN
	testing.expect_value(t, bufio.writer_flush(&bw), nil)
	testing.expect_value(t, bytes.buffer_to_string(&dst), "") // FILL_ME_IN
}

// 公案 5：格式化到任意 Writer。io.write_int / write_f64 等与 fmt 一样
// 面向 io.Writer，不要求文件或 buffer。
@(test)
test_io_formatting :: proc(t: ^testing.T) {
	b: bytes.Buffer
	defer bytes.buffer_destroy(&b)
	w := bytes.buffer_to_stream(&b)

	io.write_string(w, "n=")
	io.write_int(w, -42)
	io.write_string(w, ", f=")
	io.write_f64(w, 1.5)
	testing.expect_value(t, bytes.buffer_to_string(&b), "") // FILL_ME_IN

	io.write_string(w, " | ")
	io.write_quoted_string(w, "a\nb")
	testing.expect_value(t, bytes.buffer_to_string(&b), "") // FILL_ME_IN
}
