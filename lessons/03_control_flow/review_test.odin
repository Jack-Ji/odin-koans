package lesson_03_control_flow

import "core:testing"

// 混合复习：循环、switch 与 #reverse。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	sum := 0
	for i in 1..=5 {
		sum += i
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	evens := 0
	for i in 0..<10 {
		if i %% 2 == 0 {
			evens += 1
		}
	}
	testing.expect_value(t, evens, 0) // FILL_ME_IN

	label: string
	switch 3 {
	case 1..=3:
		label = "low"
	case:
		label = "high"
	}
	testing.expect_value(t, label, "") // FILL_ME_IN

	values := [?]int{1, 2, 3, 4}
	reversed := 0
	#reverse for value in values {
		reversed = reversed * 10 + value
	}
	testing.expect_value(t, reversed, 0) // FILL_ME_IN
}
