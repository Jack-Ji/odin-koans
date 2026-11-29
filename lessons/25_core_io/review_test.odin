package lesson_25_core_io

import "core:bytes"
import "core:io"
import "core:testing"

// 混合复习：bytes.Buffer、io 写入/读取与 seek。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	buf: bytes.Buffer
	defer bytes.buffer_destroy(&buf)
	stream := bytes.buffer_to_stream(&buf)

	n, err := io.write_string(stream, "abc")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, n, 0) // FILL_ME_IN

	_, seek_err := io.seek(stream, 0, .Start)
	testing.expect_value(t, seek_err, nil)
	out: [3]u8
	read_n, read_err := io.read_full(stream, out[:])
	testing.expect_value(t, read_err, nil)
	testing.expect_value(t, read_n, 0) // FILL_ME_IN
	testing.expect_value(t, string(out[:]), "") // FILL_ME_IN
}
