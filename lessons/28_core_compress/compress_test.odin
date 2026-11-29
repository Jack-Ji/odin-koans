package lesson_28_core_compress

import "core:archive/tar"
import "core:archive/zip"
import "core:bytes"
import "core:compress/deflate"
import "core:testing"

// 公案 1：zlib 往返。compress_zlib 写 zlib 头 + deflate 数据 + Adler-32；
// decompress_zlib 校验尾部的校验和。重复数据应明显缩小。
@(test)
test_zlib_roundtrip :: proc(t: ^testing.T) {
	input: [512]u8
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

	// 篡改尾部校验和后，解压必须失败。
	compressed[len(compressed)-1] ~= 0xff
	corrupt: [dynamic]u8
	defer delete(corrupt)
	corrupt_err := deflate.decompress_zlib(&corrupt, compressed[:], len(input))
	testing.expect_value(t, corrupt_err != nil, false) // FILL_ME_IN
}

// 公案 2：gzip 往返。gzip 以 0x1f 0x8b 开头，包含头部与 CRC-32；
// 解压 API 与 zlib 对称。
@(test)
test_gzip_roundtrip :: proc(t: ^testing.T) {
	input := transmute([]byte)string("The quick brown fox jumps over the lazy dog.")

	compressed: [dynamic]u8
	defer delete(compressed)
	err := deflate.compress_gzip(&compressed, input)
	testing.expect_value(t, err, nil)
	testing.expect_value(t, compressed[0], 0) // FILL_ME_IN
	testing.expect_value(t, compressed[1], 0) // FILL_ME_IN

	restored: [dynamic]u8
	defer delete(restored)
	err = deflate.decompress_gzip(&restored, compressed[:], len(input))
	testing.expect_value(t, err, nil)
	testing.expect_value(t, len(restored), 0) // FILL_ME_IN
	testing.expect_value(t, string(restored[:]) == string(input), false) // FILL_ME_IN
}

// 公案 3：内存中的 ZIP。zip.Writer 写入任意 io.Stream；commit 写中央目录，
// close_writer 释放 writer。Reader 可以遍历、解压每个成员。
@(test)
test_zip_roundtrip :: proc(t: ^testing.T) {
	buf: bytes.Buffer
	defer bytes.buffer_destroy(&buf)

	zw: zip.Writer
	err := zip.create_from_stream(&zw, bytes.buffer_to_stream(&buf))
	testing.expect_value(t, err, nil)
	err = zip.write_entry(&zw, "a.txt", transmute([]u8)string("alpha"))
	testing.expect_value(t, err, nil)
	err = zip.write_entry(&zw, "dir/b.txt", transmute([]u8)string("beta!"))
	testing.expect_value(t, err, nil)
	err = zip.commit(&zw)
	testing.expect_value(t, err, nil)
	zip.close_writer(&zw)

	zr: zip.Reader
	err = zip.open_from_bytes(&zr, bytes.buffer_to_bytes(&buf))
	testing.expect_value(t, err, nil)
	defer zip.close_reader(&zr)

	testing.expect_value(t, zip.info(&zr).member_count, 0) // FILL_ME_IN

	it := zip.iterator_create(&zr)
	defer zip.iterator_destroy(&it)

	seen := 0
	for fi, _ in zip.iterate(&it) {
		seen += 1
		if fi.path == "a.txt" {
			testing.expect_value(t, fi.size, 0) // FILL_ME_IN
			out: [dynamic]u8
			extract_err := zip.extract_current(&it, &out)
			testing.expect_value(t, extract_err, nil)
			testing.expect_value(t, string(out[:]), "") // FILL_ME_IN
			delete(out)
		}
	}
	testing.expect_value(t, seen, 0) // FILL_ME_IN
}

// 公案 4：按路径查找并解压。find 返回 File_Info 和 Handle；
// handle 可以反复 extract / open_member，不必遍历整个归档。
@(test)
test_zip_find :: proc(t: ^testing.T) {
	buf: bytes.Buffer
	defer bytes.buffer_destroy(&buf)

	zw: zip.Writer
	err := zip.create_from_stream(&zw, bytes.buffer_to_stream(&buf))
	testing.expect_value(t, err, nil)
	zip.write_entry(&zw, "notes/todo.txt", transmute([]u8)string("write koans"))
	zip.commit(&zw)
	zip.close_writer(&zw)

	zr: zip.Reader
	err = zip.open_from_bytes(&zr, bytes.buffer_to_bytes(&buf))
	testing.expect_value(t, err, nil)
	defer zip.close_reader(&zr)

	fi, handle, found, find_err := zip.find(&zr, "notes/todo.txt")
	testing.expect_value(t, find_err, nil)
	testing.expect_value(t, found, false) // FILL_ME_IN
	testing.expect_value(t, fi.size, 0) // FILL_ME_IN

	out: [dynamic]u8
	defer delete(out)
	extract_err := zip.extract(&zr, handle, &out)
	testing.expect_value(t, extract_err, nil)
	testing.expect_value(t, string(out[:]), "") // FILL_ME_IN

	_, _, missing, missing_err := zip.find(&zr, "nope.txt")
	testing.expect_value(t, missing_err, nil)
	testing.expect_value(t, missing, false) // FILL_ME_IN
}

// 公案 5：内存中的 TAR。tar 没有中央目录，靠 512 字节块顺序存放；
// 因此写到内存后通常会有填充。读取同样是顺序迭代。
@(test)
test_tar_roundtrip :: proc(t: ^testing.T) {
	buf: bytes.Buffer
	defer bytes.buffer_destroy(&buf)

	tw: tar.Writer
	err := tar.create_from_stream(&tw, bytes.buffer_to_stream(&buf))
	testing.expect_value(t, err, nil)
	err = tar.write_entry(&tw, "hello.txt", transmute([]u8)string("tar payload"))
	testing.expect_value(t, err, nil)
	err = tar.commit(&tw)
	testing.expect_value(t, err, nil)
	tar.close_writer(&tw)

	testing.expect_value(t, len(bytes.buffer_to_bytes(&buf)) >= 1024, false) // FILL_ME_IN

	tr: tar.Reader
	err = tar.open_from_bytes(&tr, bytes.buffer_to_bytes(&buf))
	testing.expect_value(t, err, nil)
	defer tar.close_reader(&tr)

	it := tar.iterator_create(&tr)
	defer tar.iterator_destroy(&it)

	count := 0
	for fi, _ in tar.iterate(&it) {
		count += 1
		testing.expect_value(t, fi.path, "") // FILL_ME_IN
		testing.expect_value(t, fi.size, 0) // FILL_ME_IN
		out: [dynamic]u8
		extract_err := tar.extract_current(&it, &out)
		testing.expect_value(t, extract_err, nil)
		testing.expect_value(t, string(out[:]), "") // FILL_ME_IN
		delete(out)
	}
	testing.expect_value(t, count, 0) // FILL_ME_IN
}
