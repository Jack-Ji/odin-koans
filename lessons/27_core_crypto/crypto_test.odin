package lesson_27_core_crypto

import "core:crypto"
import "core:crypto/hmac"
import "core:crypto/sha2"
import "core:encoding/hex"
import "core:hash"
import "core:hash/xxhash"
import "core:testing"

// 公案 1：SHA-256 已知答案。摘要缓冲区由调用者提供；final 写入
// DIGEST_SIZE_256 字节。十六进制只是为了便于比较。
@(test)
test_sha256_known_answer :: proc(t: ^testing.T) {
	ctx: sha2.Context_256
	sha2.init_256(&ctx)
	sha2.update(&ctx, transmute([]byte)string("abc"))

	digest: [sha2.DIGEST_SIZE_256]u8
	sha2.final(&ctx, digest[:])
	testing.expect_value(t, len(digest), 0) // FILL_ME_IN
	testing.expect_value(t, digest[0], 0) // FILL_ME_IN

	encoded, err := hex.encode(digest[:])
	testing.expect_value(t, err, nil)
	defer delete(encoded)
	testing.expect_value(t, string(encoded), "") // FILL_ME_IN
}

// 公案 2：流式哈希。分块 update 与一次 update 必须得到相同结果；
// final 会自动 reset；再次使用前必须重新 init。
@(test)
test_sha256_streaming :: proc(t: ^testing.T) {
	one: sha2.Context_256
	sha2.init_256(&one)
	sha2.update(&one, transmute([]byte)string("The quick brown fox"))
	whole: [sha2.DIGEST_SIZE_256]u8
	sha2.final(&one, whole[:])

	parts: sha2.Context_256
	sha2.init_256(&parts)
	sha2.update(&parts, transmute([]byte)string("The quick "))
	sha2.update(&parts, transmute([]byte)string("brown fox"))
	chunked: [sha2.DIGEST_SIZE_256]u8
	sha2.final(&parts, chunked[:])

	testing.expect_value(t, whole == chunked, false) // FILL_ME_IN

	a, _ := hex.encode(whole[:])
	defer delete(a)
	b, _ := hex.encode(chunked[:])
	defer delete(b)
	testing.expect_value(t, string(a) == string(b), false) // FILL_ME_IN

	sha2.init_256(&parts)
	sha2.update(&parts, transmute([]byte)string("abc"))
	after_reset: [sha2.DIGEST_SIZE_256]u8
	sha2.final(&parts, after_reset[:])
	testing.expect_value(t, after_reset[0], 0) // FILL_ME_IN
}

// 公案 3：HMAC-SHA256 的 RFC 4231 测试向量。HMAC 需要密钥和消息；
// 输出长度等于底层哈希的摘要长度。
@(test)
test_hmac_rfc4231 :: proc(t: ^testing.T) {
	key: [20]u8
	for i in 0..<len(key) {
		key[i] = 0x0b
	}
	message := transmute([]byte)string("Hi There")

	tag: [sha2.DIGEST_SIZE_256]u8
	hmac.sum(.SHA256, tag[:], message, key[:])
	testing.expect_value(t, len(tag), 0) // FILL_ME_IN

	encoded, err := hex.encode(tag[:])
	testing.expect_value(t, err, nil)
	defer delete(encoded)
	testing.expect_value(t, string(encoded), "") // FILL_ME_IN

	testing.expect_value(t, hmac.verify(.SHA256, tag[:], message, key[:]), false) // FILL_ME_IN
	tampered := tag
	tampered[0] ~= 0x01
	testing.expect_value(t, hmac.verify(.SHA256, tampered[:], message, key[:]), false) // FILL_ME_IN
}

// 公案 4：非加密哈希。CRC-32、Adler-32、xxHash 适合校验和、哈希表、
// 分片，不抵抗恶意碰撞。种子会改变 xxHash 的结果。
@(test)
test_checksums_and_xxhash :: proc(t: ^testing.T) {
	check := transmute([]byte)string("123456789")
	testing.expect_value(t, hash.crc32(check), 0) // FILL_ME_IN

	wiki := transmute([]byte)string("Wikipedia")
	testing.expect_value(t, hash.adler32(wiki), 0) // FILL_ME_IN

	abc := transmute([]byte)string("abc")
	testing.expect_value(t, xxhash.XXH64(abc, 0), 0) // FILL_ME_IN
	testing.expect_value(t, xxhash.XXH64(abc, 0) == xxhash.XXH64(abc, 1), false) // FILL_ME_IN
}

// 公案 5：安全随机与常量时间比较。rand_bytes 使用系统 CSPRNG；
// compare_constant_time 不因首个不同字节而提前返回。
@(test)
test_secure_random_and_compare :: proc(t: ^testing.T) {
	a: [32]u8
	b: [32]u8
	c: [32]u8
	crypto.rand_bytes(a[:])
	crypto.rand_bytes(b[:])
	copy(c[:], a[:])
	testing.expect_value(t, a == b, false) // FILL_ME_IN
	testing.expect_value(t, crypto.compare_constant_time(a[:], c[:]), 0) // FILL_ME_IN
	testing.expect_value(t, crypto.compare_constant_time(a[:], b[:]), 0) // FILL_ME_IN

	crypto.zero_explicit(&c[0], len(c))
	all_zero := true
	for byte in c {
		if byte != 0 {
			all_zero = false
		}
	}
	testing.expect_value(t, all_zero, false) // FILL_ME_IN
}
