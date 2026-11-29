package main

import "core:testing"

@(test)
test_pipeline_single_worker :: proc(t: ^testing.T) {
	total, ok := sum_of_squares([]int{1, 2, 3, 4}, 1)
	testing.expect(t, ok)
	testing.expect_value(t, total, 30)
}

@(test)
test_pipeline_many_workers :: proc(t: ^testing.T) {
	values: [10]int
	for i in 0..<len(values) {
		values[i] = i + 1
	}
	total, ok := sum_of_squares(values[:], 4)
	testing.expect(t, ok)
	testing.expect_value(t, total, 385)
}

@(test)
test_pipeline_rejects_empty_input :: proc(t: ^testing.T) {
	_, ok := sum_of_squares(nil, 2)
	testing.expect(t, !ok)
	_, zero_workers := sum_of_squares([]int{1, 2}, 0)
	testing.expect(t, !zero_workers)
}
