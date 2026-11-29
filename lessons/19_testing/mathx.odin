package lesson_19_testing

// clamp_percent 把百分比限制在 [0, 100]。
clamp_percent :: proc(value: int) -> int {
	// 由测试定义契约：实现这个函数，让所有测试通过。
	return 0 // FILL_ME_IN
}

// is_leap_year 使用公历闰年规则：能被 4 整除，但不能被 100 整除；
// 或者能被 400 整除。
is_leap_year :: proc(year: int) -> bool {
	// 公历闰年规则。注意世纪年与 400 年。
	return false // FILL_ME_IN
}

// gcd 返回最大公约数；输入负数时先取绝对值，gcd(0, 0) 为 0。
gcd :: proc(a, b: int) -> int {
	// 使用欧几里得算法，并处理负数与零。
	return 0 // FILL_ME_IN
}

// median_of_sorted 返回已排序切片的中间元素。偶数长度取中间两个数中
// 较小的那个（这是本练习定义的契约）。空切片返回 (0, false)。
median_of_sorted :: proc(values: []int) -> (median: int, ok: bool) {
	// 空输入返回 (0, false)。先处理边界，再取中间下标。
	return 0, true // FILL_ME_IN
}
