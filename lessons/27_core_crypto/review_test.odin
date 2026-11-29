package lesson_27_core_crypto

import "core:crypto/sha2"
import "core:encoding/hex"
import "core:testing"

// 混合复习：SHA-256、十六进制与字节数组。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	ctx: sha2.Context_256
	sha2.init_256(&ctx)
	sha2.update(&ctx, transmute([]byte)string("abc"))
	digest: [sha2.DIGEST_SIZE_256]u8
	sha2.final(&ctx, digest[:])

	testing.expect_value(t, digest[0], 0) // FILL_ME_IN
	encoded, err := hex.encode(digest[:])
	testing.expect_value(t, err, nil)
	defer delete(encoded)
	testing.expect_value(t, string(encoded), "") // FILL_ME_IN
	testing.expect_value(t, len(digest), 0) // FILL_ME_IN
}
