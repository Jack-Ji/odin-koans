package lesson_30_core_image_binary

import "core:crypto"
import "core:encoding/endian"
import "core:encoding/uuid"
import "core:encoding/varint"
import "core:image"
import "core:image/png"
import "core:image/qoi"
import "core:testing"

make_test_image :: proc() -> (img: image.Image, pixels: [dynamic]u8) {
	pixels = make([dynamic]u8, 4 * 4 * 4)
	for i in 0..<len(pixels) {
		pixels[i] = 255
	}
	pixels[0], pixels[1], pixels[2], pixels[3] = 1, 2, 3, 4
	img = image.Image {
		width    = 4,
		height   = 4,
		channels = 4,
		depth    = 8,
		pixels   = pixels,
	}
	return
}

// 公案 1：字节序。put_* / get_* 显式指定大端或小端，避免依赖主机序。
// 缓冲区太短时 get_* 返回 ok=false。
@(test)
test_endian :: proc(t: ^testing.T) {
	buf: [8]u8
	testing.expect_value(t, endian.put_u32(buf[:4], .Big, 0x01020304), false) // FILL_ME_IN
	testing.expect_value(t, buf[0], 0) // FILL_ME_IN
	testing.expect_value(t, buf[1], 0) // FILL_ME_IN
	testing.expect_value(t, buf[2], 0) // FILL_ME_IN
	testing.expect_value(t, buf[3], 0) // FILL_ME_IN

	value, ok := endian.get_u32(buf[:4], .Big)
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, value, 0) // FILL_ME_IN

	testing.expect_value(t, endian.put_u16(buf[4:6], .Little, 0x1234), false) // FILL_ME_IN
	testing.expect_value(t, buf[4], 0) // FILL_ME_IN
	testing.expect_value(t, buf[5], 0) // FILL_ME_IN
	little, little_ok := endian.get_u16(buf[4:6], .Little)
	testing.expect_value(t, little_ok, false) // FILL_ME_IN
	testing.expect_value(t, little, 0) // FILL_ME_IN

	_, short := endian.get_u64(buf[:4], .Big)
	testing.expect_value(t, short, false) // FILL_ME_IN
}

// 公案 2：LEB128 变长整数。小值只占 1 字节；每字节最高位表示“还有后续”。
// 解码必须检查错误，截断输入返回 Buffer_Too_Small。
@(test)
test_varint :: proc(t: ^testing.T) {
	buf: [10]u8
	n, err := varint.encode_uleb128(buf[:], 300)
	testing.expect_value(t, err, nil)
	testing.expect_value(t, n, 0) // FILL_ME_IN
	testing.expect_value(t, buf[0], 0) // FILL_ME_IN
	testing.expect_value(t, buf[1], 0) // FILL_ME_IN

	value, size, decode_err := varint.decode_uleb128(buf[:n])
	testing.expect_value(t, decode_err, nil)
	testing.expect_value(t, value, 0) // FILL_ME_IN
	testing.expect_value(t, size, 0) // FILL_ME_IN

	signed_n, signed_err := varint.encode_ileb128(buf[:], -1)
	testing.expect_value(t, signed_err, nil)
	testing.expect_value(t, signed_n, 0) // FILL_ME_IN
	signed_value, _, signed_decode_err := varint.decode_ileb128(buf[:signed_n])
	testing.expect_value(t, signed_decode_err, nil)
	testing.expect_value(t, signed_value, 0) // FILL_ME_IN

	trunc_buf := [1]u8{0xac}
	_, _, truncated := varint.decode_uleb128(trunc_buf[:])
	testing.expect_value(t, truncated == .Buffer_Too_Small, false) // FILL_ME_IN

	small: [1]u8
	_, encode_err := varint.encode_uleb128(small[:], 300)
	testing.expect_value(t, encode_err == .Buffer_Too_Small, false) // FILL_ME_IN
}

// 公案 3：PNG 往返。PNG 以固定 8 字节签名开头；save_to_buffer 写入
// 动态字节数组，load_from_bytes 重新分配并返回 ^Image。
@(test)
test_png_roundtrip :: proc(t: ^testing.T) {
	img, pixels := make_test_image()
	defer delete(pixels)

	encoded: [dynamic]u8
	defer delete(encoded)
	err := png.save_to_buffer(&encoded, &img)
	testing.expect_value(t, err, nil)
	testing.expect_value(t, len(encoded) > 8, false) // FILL_ME_IN
	testing.expect_value(t, encoded[0], 0) // FILL_ME_IN
	testing.expect_value(t, encoded[1], 0) // FILL_ME_IN
	testing.expect_value(t, encoded[2], 0) // FILL_ME_IN
	testing.expect_value(t, encoded[3], 0) // FILL_ME_IN

	loaded, load_err := png.load_from_bytes(encoded[:])
	testing.expect_value(t, load_err, nil)
	defer png.destroy(loaded)
	testing.expect_value(t, loaded.width, 0) // FILL_ME_IN
	testing.expect_value(t, loaded.height, 0) // FILL_ME_IN
	testing.expect_value(t, loaded.channels, 0) // FILL_ME_IN
	rgba, rgba_ok := image.to_rgba(loaded)
	testing.expect_value(t, rgba_ok, false) // FILL_ME_IN
	testing.expect_value(t, rgba[0] == image.RGBA_Pixel{1, 2, 3, 4}, false) // FILL_ME_IN
}

// 公案 4：QOI 往返。QOI 是简单的逐像素格式，适合截图/游戏资源；
// 文件以 "qoif" 魔数开头，仍然保留宽高与通道数。
@(test)
test_qoi_roundtrip :: proc(t: ^testing.T) {
	img, pixels := make_test_image()
	defer delete(pixels)

	encoded: [dynamic]u8
	defer delete(encoded)
	err := qoi.save_to_buffer(&encoded, &img)
	testing.expect_value(t, err, nil)
	testing.expect_value(t, encoded[0], 0) // FILL_ME_IN
	testing.expect_value(t, encoded[1], 0) // FILL_ME_IN
	testing.expect_value(t, encoded[2], 0) // FILL_ME_IN
	testing.expect_value(t, encoded[3], 0) // FILL_ME_IN

	loaded, load_err := qoi.load_from_bytes(encoded[:])
	testing.expect_value(t, load_err, nil)
	defer qoi.destroy(loaded)
	testing.expect_value(t, loaded.width, 0) // FILL_ME_IN
	testing.expect_value(t, loaded.channels, 0) // FILL_ME_IN
	rgba, rgba_ok := image.to_rgba(loaded)
	testing.expect_value(t, rgba_ok, false) // FILL_ME_IN
	testing.expect_value(t, rgba[0] == image.RGBA_Pixel{1, 2, 3, 4}, false) // FILL_ME_IN
}

// 公案 5：UUID。v4 完全随机，v7 前 48 位是毫秒时间戳；两者都设置
// version 与 variant 位。生成 v4/v7 需要加密随机源。
@(test)
test_uuid :: proc(t: ^testing.T) {
	previous_rng := context.random_generator
	context.random_generator = crypto.random_generator()
	defer context.random_generator = previous_rng

	id := uuid.generate_v4()
	buf: [36]u8
	text := uuid.to_string(id, buf[:])
	testing.expect_value(t, len(text), 0) // FILL_ME_IN
	testing.expect_value(t, text[8], 0) // FILL_ME_IN
	testing.expect_value(t, text[13], 0) // FILL_ME_IN
	testing.expect_value(t, uuid.version(id), 0) // FILL_ME_IN
	testing.expect_value(t, uuid.variant(id) == .RFC_4122, false) // FILL_ME_IN

	parsed, read_err := uuid.read(text)
	testing.expect_value(t, read_err, nil)
	testing.expect_value(t, parsed == id, false) // FILL_ME_IN

	v7 := uuid.generate_v7_basic()
	testing.expect_value(t, uuid.version(v7), 0) // FILL_ME_IN
	testing.expect_value(t, uuid.variant(v7) == .RFC_4122, false) // FILL_ME_IN

	_, bad_err := uuid.read("not-a-uuid")
	testing.expect_value(t, bad_err != nil, false) // FILL_ME_IN
}
