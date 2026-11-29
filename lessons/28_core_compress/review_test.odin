package lesson_28_core_compress

import "core:compress/deflate"
import "core:testing"

// 混合复习：zlib 往返与字符串比较。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	input: [64]u8
	for &b in input {
		b = 'a'
	}

	compressed: [dynamic]u8
	defer delete(compressed)
	err := deflate.compress_zlib(&compressed, input[:])
	testing.expect_value(t, err, nil)
	testing.expect_value(t, len(compressed) < len(input), false) // FILL_ME_IN

	restored: [dynamic]u8
	defer delete(restored)
	err = deflate.decompress_zlib(&restored, compressed[:], len(input))
	testing.expect_value(t, err, nil)
	testing.expect_value(t, len(restored), 0) // FILL_ME_IN
	testing.expect_value(t, string(restored[:]) == string(input[:]), false) // FILL_ME_IN
}
