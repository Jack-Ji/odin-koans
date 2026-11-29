package lesson_19_testing

import "core:math/rand"
import "core:mem"
import "core:testing"
import "core:time"

// 公案 1：表驱动测试。这是最常用的测试写法：把输入/期望放进表里，
// 一个循环覆盖全部案例。失败时 format 会指出具体案例。
@(test)
test_clamp_percent_table :: proc(t: ^testing.T) {
	cases := [?]struct {
		input: int,
		want:  int,
	}{
		{-10, 0},
		{0, 0},
		{37, 37},
		{100, 100},
		{101, 100},
	}

	for c in cases {
		got := clamp_percent(c.input)
		testing.expectf(
			t,
			got == c.want,
			"clamp_percent(%d) = %d, want %d",
			c.input,
			got,
			c.want,
		)
	}
}

// 公案 2：闰年规则。测试要覆盖普通年、能被 4 整除、世纪年、400 年。
@(test)
test_leap_years :: proc(t: ^testing.T) {
	testing.expect(t, is_leap_year(2024))
	testing.expect(t, !is_leap_year(2023))
	testing.expect(t, !is_leap_year(1900))
	testing.expect(t, is_leap_year(2000))
	testing.expect(t, !is_leap_year(2100))
	testing.expect(t, is_leap_year(2400))
}

// 公案 3：GCD 的边界情况。注意负数、零和相等值。
@(test)
test_gcd :: proc(t: ^testing.T) {
	testing.expect_value(t, gcd(12, 18), 6)
	testing.expect_value(t, gcd(18, 12), 6)
	testing.expect_value(t, gcd(-12, 18), 6)
	testing.expect_value(t, gcd(0, 5), 5)
	testing.expect_value(t, gcd(5, 0), 5)
	testing.expect_value(t, gcd(0, 0), 0)
}

// 公案 4：错误路径也必须有测试。median_of_sorted 对空切片返回 false，
// 对奇数/偶数长度按契约取值。
@(test)
test_median_edges :: proc(t: ^testing.T) {
	empty: []int
	value, ok := median_of_sorted(empty)
	testing.expect(t, !ok)
	testing.expect_value(t, value, 0)

	testing.expect_value(t, median_of_sorted([]int{7}) or_else -1, 7)
	testing.expect_value(t, median_of_sorted([]int{1, 3, 9}) or_else -1, 3)
	testing.expect_value(t, median_of_sorted([]int{1, 3, 9, 10}) or_else -1, 3)
}

// 公案 5：测试 API 本身。t.seed 是测试框架提供的确定性种子；
// set_fail_timeout 可以为单个测试设置看门狗。
@(test)
test_testing_api :: proc(t: ^testing.T) {
	testing.set_fail_timeout(t, 2 * time.Second)
	defer testing.set_fail_timeout(t, time.MAX_DURATION)

	state := rand.create_u64(t.seed)
	gen := rand.default_random_generator(&state)
	first := rand.int_max(1000, gen)
	testing.expectf(t, first >= 0 && first < 1000, "seed=%d produced %d", t.seed, first)

	testing.expectf(t, len("odin") == 4, "expectf 可以附带上下文")
	testing.expect_value(t, 2 + 2, 4)
}

// 公案 6：内存所有权测试。测试框架默认给每个测试一个 tracking
// allocator；expect_leaks 让测试内的客户端代码共享同一个 tracker，
// 并在结束时检查 allocation_map 是否为空。
check_no_leaks :: proc(t: ^testing.T, tracker: ^mem.Tracking_Allocator) {
	testing.expect_value(t, len(tracker.allocation_map), 0)
}

@(test)
test_memory_cleanup :: proc(t: ^testing.T) {
	testing.expect_leaks(t, proc(t: ^testing.T) {
		value := new(int)
		value^ = 42
		free(value)
	}, check_no_leaks)

	// 这个测试自身没有分配，因此也应该在泄漏检查下通过。
}
