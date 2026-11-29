package lesson_30_core_image_binary

import "core:encoding/endian"
import "core:encoding/varint"
import "core:testing"

// 混合复习：大端整数与 LEB128。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	buf: [8]u8
	testing.expect_value(t, endian.put_u32(buf[:4], .Big, 0x01020304), false) // FILL_ME_IN
	testing.expect_value(t, buf[0], 0) // FILL_ME_IN
	testing.expect_value(t, buf[3], 0) // FILL_ME_IN
	value, ok := endian.get_u32(buf[:4], .Big)
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, value, 0) // FILL_ME_IN

	n, err := varint.encode_uleb128(buf[:], 300)
	testing.expect_value(t, err, nil)
	testing.expect_value(t, n, 0) // FILL_ME_IN
	decoded, _, decode_err := varint.decode_uleb128(buf[:n])
	testing.expect_value(t, decode_err, nil)
	testing.expect_value(t, decoded, 0) // FILL_ME_IN
}
