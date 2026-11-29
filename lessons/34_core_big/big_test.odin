package lesson_34_core_big

import "core:math/big"
import "core:testing"

// 公案 1：构造、格式化与比较。big.Int 的零值可用；所有运算都写入
// 调用者提供的 dest，可能分配内部 digit 数组，最后用 big.destroy 释放。
@(test)
test_parse_format_compare :: proc(t: ^testing.T) {
	a, b, c: big.Int
	defer big.destroy(&a, &b, &c)

	testing.expect_value(t, big.set(&a, "123456789012345678901234567890"), nil)
	testing.expect_value(t, big.set(&b, "987654321098765432109876543210"), nil)
	testing.expect_value(t, big.set(&c, &a), nil) // 从另一个 Int 复制

	a_text, a_err := big.itoa(&a)
	testing.expect_value(t, a_err, nil)
	defer delete(a_text)
	testing.expect_value(t, a_text, "") // FILL_ME_IN

	cmp, cmp_err := big.compare(&a, &b)
	testing.expect_value(t, cmp_err, nil)
	testing.expect_value(t, cmp, 0) // FILL_ME_IN
	same, same_err := big.compare(&a, &c)
	testing.expect_value(t, same_err, nil)
	testing.expect_value(t, same, 0) // FILL_ME_IN

	zero, zero_err := big.is_zero(&a)
	testing.expect_value(t, zero_err, nil)
	testing.expect_value(t, zero, false) // FILL_ME_IN
	even, even_err := big.is_even(&a)
	testing.expect_value(t, even_err, nil)
	testing.expect_value(t, even, false) // FILL_ME_IN

	zero_int: big.Int
	defer big.destroy(&zero_int)
	zero_text, zero_text_err := big.itoa(&zero_int)
	testing.expect_value(t, zero_text_err, nil)
	defer delete(zero_text)
	testing.expect_value(t, zero_text, "") // FILL_ME_IN
}

// 公案 2：四则运算。add/sub/mul/divmod 都接收 dest 指针；divmod 同时
// 产生商和余数。除数为零返回 Division_by_Zero，而不是 panic。
@(test)
test_arithmetic :: proc(t: ^testing.T) {
	a, b: big.Int
	defer big.destroy(&a, &b)
	big.set(&a, 123456789)
	big.set(&b, 987654321)

	sum, diff, product, quotient, remainder, zero: big.Int
	defer big.destroy(&sum, &diff, &product, &quotient, &remainder, &zero)

	testing.expect_value(t, big.add(&sum, &a, &b), nil)
	sum_text, _ := big.itoa(&sum)
	defer delete(sum_text)
	testing.expect_value(t, sum_text, "") // FILL_ME_IN

	testing.expect_value(t, big.sub(&diff, &b, &a), nil)
	diff_text, _ := big.itoa(&diff)
	defer delete(diff_text)
	testing.expect_value(t, diff_text, "") // FILL_ME_IN

	testing.expect_value(t, big.mul(&product, &a, &b), nil)
	product_text, _ := big.itoa(&product)
	defer delete(product_text)
	testing.expect_value(t, product_text, "") // FILL_ME_IN

	testing.expect_value(t, big.divmod(&quotient, &remainder, &b, &a), nil)
	q_text, _ := big.itoa(&quotient)
	defer delete(q_text)
	r_text, _ := big.itoa(&remainder)
	defer delete(r_text)
	testing.expect_value(t, q_text, "") // FILL_ME_IN
	testing.expect_value(t, r_text, "") // FILL_ME_IN

	div_err := big.div(&quotient, &a, &zero)
	testing.expect_value(t, div_err == .Division_by_Zero, false) // FILL_ME_IN
}

// 公案 3：阶乘、幂与平方根。这些运算会产生非常大的数，正好体现
// big.Int 与定宽整数的差别；结果依然是普通字符串表示。
@(test)
test_powers_factorials_roots :: proc(t: ^testing.T) {
	fact, power, base, root: big.Int
	defer big.destroy(&fact, &power, &base, &root)

	testing.expect_value(t, big.factorial(&fact, 20), nil)
	fact_text, _ := big.itoa(&fact)
	defer delete(fact_text)
	testing.expect_value(t, fact_text, "") // FILL_ME_IN

	big.set(&base, 2)
	testing.expect_value(t, big.pow(&power, &base, 100), nil)
	power_text, _ := big.itoa(&power)
	defer delete(power_text)
	testing.expect_value(t, power_text, "") // FILL_ME_IN

	testing.expect_value(t, big.sqrt(&root, &power), nil)
	root_text, _ := big.itoa(&root)
	defer delete(root_text)
	testing.expect_value(t, root_text, "") // FILL_ME_IN

	choose: big.Int
	defer big.destroy(&choose)
	testing.expect_value(t, big.choose(&choose, 10, 3), nil)
	choose_text, _ := big.itoa(&choose)
	defer delete(choose_text)
	testing.expect_value(t, choose_text, "") // FILL_ME_IN
}

// 公案 4：GCD/LCM 与位运算。big.Int 的位运算按无限精度补码语义；
// 这里用非负小数验证与普通整数一致的结果。
@(test)
test_gcd_lcm_and_bits :: proc(t: ^testing.T) {
	a, b, gcd, lcm: big.Int
	defer big.destroy(&a, &b, &gcd, &lcm)
	big.set(&a, 48)
	big.set(&b, 180)

	testing.expect_value(t, big.gcd_lcm(&gcd, &lcm, &a, &b), nil)
	gcd_text, _ := big.itoa(&gcd)
	defer delete(gcd_text)
	lcm_text, _ := big.itoa(&lcm)
	defer delete(lcm_text)
	testing.expect_value(t, gcd_text, "") // FILL_ME_IN
	testing.expect_value(t, lcm_text, "") // FILL_ME_IN

	x, y, result: big.Int
	defer big.destroy(&x, &y, &result)
	big.set(&x, 0b1100)
	big.set(&y, 0b1010)
	testing.expect_value(t, big.bit_and(&result, &x, &y), nil)
	and_text, _ := big.itoa(&result)
	defer delete(and_text)
	testing.expect_value(t, and_text, "") // FILL_ME_IN

	testing.expect_value(t, big.bit_or(&result, &x, &y), nil)
	or_text, _ := big.itoa(&result)
	defer delete(or_text)
	testing.expect_value(t, or_text, "") // FILL_ME_IN

	testing.expect_value(t, big.bit_xor(&result, &x, &y), nil)
	xor_text, _ := big.itoa(&result)
	defer delete(xor_text)
	testing.expect_value(t, xor_text, "") // FILL_ME_IN

	testing.expect_value(t, big.shl(&result, &y, 2), nil) // 10 << 2
	shift_text, _ := big.itoa(&result)
	defer delete(shift_text)
	testing.expect_value(t, shift_text, "") // FILL_ME_IN
}

// 公案 5：进制与错误路径。atoi/itoa 支持 2..=64 进制；raw 版本写入
// 调用者缓冲区，不分配。解析错误是可枚举的，调用者必须显式检查。
@(test)
test_radix_and_errors :: proc(t: ^testing.T) {
	value, parsed, huge: big.Int
	defer big.destroy(&value, &parsed, &huge)

	testing.expect_value(t, big.atoi(&value, "ff", 16), nil)

	hex_text, hex_err := big.itoa(&value, 16)
	testing.expect_value(t, hex_err, nil)
	defer delete(hex_text)
	testing.expect_value(t, hex_text, "") // FILL_ME_IN

	base36, base36_err := big.itoa(&value, 36)
	testing.expect_value(t, base36_err, nil)
	defer delete(base36)
	testing.expect_value(t, base36, "") // FILL_ME_IN

	buf: [8]u8
	written, raw_err := big.itoa(&value, 16, buf[:])
	testing.expect_value(t, raw_err, nil)
	testing.expect_value(t, written, 0) // FILL_ME_IN
	testing.expect_value(t, string(buf[:written]), "") // FILL_ME_IN

	testing.expect_value(t, big.atoi(&parsed, "12x", 10) == .Invalid_Character, false) // FILL_ME_IN
	testing.expect_value(t, big.atoi(&parsed, "", 10) == .Empty_Input, false) // FILL_ME_IN
	testing.expect_value(t, big.atoi(&parsed, "10", 1) == .Invalid_Argument, false) // FILL_ME_IN
}
