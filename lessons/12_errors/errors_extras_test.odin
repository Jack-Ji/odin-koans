package lesson_12_errors

import "core:testing"

// 公案 7：带标签的 or_break / or_continue。操作符处理的是“最后一个
// bool 为 false”；加上标签后可以直接跳出/继续外层循环。
product_until_three :: proc(row, col: int) -> (product: int, ok: bool) {
	product = row * col
	return product, product <= 3
}

allow_cell :: proc(row, col: int) -> (value: int, ok: bool) {
	if col == 1 {
		return 0, false
	}
	return row*10 + col, true
}

@(test)
test_labeled_or_break_and_continue :: proc(t: ^testing.T) {
	sum := 0
	count := 0
	scan: for row in 0..<3 {
		for col in 0..<3 {
			product := product_until_three(row, col) or_break scan
			sum += product
			count += 1
		}
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN
	testing.expect_value(t, count, 0) // FILL_ME_IN

	// col == 1 时失败：or_continue outer 直接开始下一行。
	value_sum := 0
	visited := 0
	outer: for row in 0..<3 {
		for col in 0..<3 {
			value := allow_cell(row, col) or_continue outer
			value_sum += value
			visited += 1
		}
	}
	testing.expect_value(t, visited, 0) // FILL_ME_IN
	testing.expect_value(t, value_sum, 0) // FILL_ME_IN

	// 普通 or_break 只退出当前循环，外层继续。
	rows := 0
	for row in 0..<3 {
		for col in 0..<3 {
			_ = product_until_three(row, col) or_break
		}
		rows += 1
	}
	testing.expect_value(t, rows, 0) // FILL_ME_IN
}
