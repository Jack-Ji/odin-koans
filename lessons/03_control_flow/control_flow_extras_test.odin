package lesson_03_control_flow

import "core:testing"

// 公案 7：自定义迭代器。过程返回 (value, index, ok) 时，可以直接
// 用在 for ... in 中；只取第一个值或同时取前两个都可以。
Counter_Iterator :: struct {
	index: int,
	data:  []int,
}

make_counter_iterator :: proc(data: []int) -> Counter_Iterator {
	return Counter_Iterator{data = data}
}

counter_next :: proc(it: ^Counter_Iterator) -> (value: int, index: int, ok: bool) {
	if it.index < len(it.data) {
		value = it.data[it.index]
		index = it.index
		it.index += 1
		return value, index, true
	}
	return 0, 0, false
}

@(test)
test_custom_iterator_protocol :: proc(t: ^testing.T) {
	data := []int{10, 20, 30, 40}

	it := make_counter_iterator(data)
	sum := 0
	for value in counter_next(&it) {
		sum += value
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	it2 := make_counter_iterator(data)
	index_sum := 0
	value_sum := 0
	for value, index in counter_next(&it2) {
		value_sum += value
		index_sum += index
	}
	testing.expect_value(t, value_sum, 0) // FILL_ME_IN
	testing.expect_value(t, index_sum, 0) // FILL_ME_IN

	it3 := make_counter_iterator(data)
	count := 0
	for {
		value, _, ok := counter_next(&it3)
		if !ok {
			break
		}
		_ = value
		count += 1
	}
	testing.expect_value(t, count, 0) // FILL_ME_IN
}

// 公案 8：在嵌套循环中使用标签。break/continue 可以带标签跳到外层；
// 这个模式常与 #reverse、#unroll 和自定义迭代器组合使用。
@(test)
test_labeled_nested_loops_revisited :: proc(t: ^testing.T) {
	found_row, found_col := -1, -1
	search: for row in 0..<5 {
		for col in 0..<5 {
			if row * col == 6 {
				found_row, found_col = row, col
				break search
			}
		}
	}
	testing.expect_value(t, found_row, 0) // FILL_ME_IN
	testing.expect_value(t, found_col, 0) // FILL_ME_IN

	// continue 标签：只跳过外层当前行，不终止整个循环。
	skipped := 0
	outer: for row in 0..<3 {
		for col in 0..<3 {
			if col == 1 && row == 1 {
				continue outer
			}
			skipped += 1
		}
	}
	testing.expect_value(t, skipped, 0) // FILL_ME_IN
}
