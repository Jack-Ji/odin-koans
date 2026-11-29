package lesson_34_core_big

import "core:math/big"
import "core:testing"

// 混合复习：big.Int 算术、格式化与错误处理。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	a, two, product, fact: big.Int
	defer big.destroy(&a, &two, &product, &fact)

	big.set(&a, "123")
	big.set(&two, 2)
	testing.expect_value(t, big.mul(&product, &a, &two), nil)
	product_text, _ := big.itoa(&product)
	defer delete(product_text)
	testing.expect_value(t, product_text, "") // FILL_ME_IN

	testing.expect_value(t, big.factorial(&fact, 10), nil)
	fact_text, _ := big.itoa(&fact)
	defer delete(fact_text)
	testing.expect_value(t, fact_text, "") // FILL_ME_IN

	testing.expect_value(t, big.atoi(&a, "ff", 16), nil)
	hex_text, _ := big.itoa(&a, 16)
	defer delete(hex_text)
	testing.expect_value(t, hex_text, "") // FILL_ME_IN
}
