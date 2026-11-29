package lesson_03_control_flow

import "core:testing"

@(test)
test_if_and_classification :: proc(t: ^testing.T) {
	classify :: proc(n: int) -> string {
		if n < 0 {
			return "negative"
		} else if n == 0 {
			return "zero"
		} else {
			return "positive"
		}
	}

	testing.expect_value(t, classify(-3), "") // FILL_ME_IN
	testing.expect_value(t, classify(0), "") // FILL_ME_IN
	testing.expect_value(t, classify(9), "") // FILL_ME_IN

	score := 75
	grade: string
	if s := score / 10; s >= 9 {
		grade = "A"
	} else if s >= 8 {
		grade = "B"
	} else if s >= 7 {
		grade = "C"
	} else {
		grade = "F"
	}
	testing.expect_value(t, grade, "") // FILL_ME_IN
}

@(test)
test_for_loops :: proc(t: ^testing.T) {
	sum := 0
	for i := 1; i <= 4; i += 1 {
		sum += i
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	range_sum := 0
	for i in 1..=4 {
		range_sum += i
	}
	testing.expect_value(t, range_sum, 0) // FILL_ME_IN

	exclusive_sum := 0
	for i in 0..<4 {
		exclusive_sum += i
	}
	testing.expect_value(t, exclusive_sum, 0) // FILL_ME_IN

	countdown := 3
	for countdown > 0 {
		countdown -= 1
	}
	testing.expect_value(t, countdown, 1) // FILL_ME_IN

	attempts := 0
	for {
		attempts += 1
		if attempts == 2 {
			break
		}
	}
	testing.expect_value(t, attempts, 0) // FILL_ME_IN

	values := [?]int{10, 20, 30, 40}
	reversed := 0
	#reverse for value in values {
		reversed = reversed * 10 + value
	}
	testing.expect_value(t, reversed, 0) // FILL_ME_IN

	unrolled := 0
	#unroll for i in 0..<4 {
		unrolled += i
	}
	testing.expect_value(t, unrolled, 0) // FILL_ME_IN
}

@(test)
test_switch :: proc(t: ^testing.T) {
	describe :: proc(n: int) -> string {
		switch n {
		case 0:
			return "zero"
		case 1..=9:
			return "digit"
		case 10, 20, 30:
			return "round"
		case:
			return "other"
		}
	}

	testing.expect_value(t, describe(0), "") // FILL_ME_IN
	testing.expect_value(t, describe(7), "") // FILL_ME_IN
	testing.expect_value(t, describe(20), "") // FILL_ME_IN
	testing.expect_value(t, describe(11), "") // FILL_ME_IN

	value := 1
	switch value {
	case 1:
		value += 1
		fallthrough
	case 2:
		value += 10
	case:
		value = -1
	}
	testing.expect_value(t, value, 0) // FILL_ME_IN

	switch n := 15; {
	case n < 10:
		value = 1
	case n < 20:
		value = 2
	case:
		value = 3
	}
	testing.expect_value(t, value, 0) // FILL_ME_IN
}

@(test)
test_defer_order_and_scope :: proc(t: ^testing.T) {
	events: [dynamic]int
	defer delete(events)

	{
		defer append(&events, 1)
		defer append(&events, 2)
		append(&events, 3)
	}
	testing.expect_value(t, len(events), 0) // FILL_ME_IN
	testing.expect_value(t, events[0], 0) // FILL_ME_IN
	testing.expect_value(t, events[1], 0) // FILL_ME_IN
	testing.expect_value(t, events[2], 0) // FILL_ME_IN

	{
		x := 5
		defer append(&events, x)
		x = 6
	}
	// defer 记录的是“稍后要执行的语句”，而不是 Go 那样在 defer 时求值参数。
	testing.expect_value(t, events[3], 0) // FILL_ME_IN

	append(&events, 99)
	{
		defer append(&events, 100)
		append(&events, 98)
	}
	testing.expect_value(t, events[4], 0) // FILL_ME_IN
	testing.expect_value(t, events[5], 0) // FILL_ME_IN
	testing.expect_value(t, events[6], 0) // FILL_ME_IN
}

@(test)
test_break_continue_and_labels :: proc(t: ^testing.T) {
	sum := 0
	for i in 0..<10 {
		if i %% 2 == 0 {
			continue
		}
		if i > 7 {
			break
		}
		sum += i
	}
	testing.expect_value(t, sum, 1 + 3 + 5 + 7)

	outer: for row in 0..<3 {
		for col in 0..<3 {
			if row == 1 && col == 1 {
				continue outer
			}
			sum += 1
		}
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	iterations := 0
	next_value :: proc(state: ^int) -> (value: int, keep_going: bool) {
		state^ += 1
		if state^ > 3 {
			return 0, false
		}
		return state^, true
	}
	generated_sum := 0
	for value in next_value(&iterations) {
		generated_sum += value
	}
	testing.expect_value(t, generated_sum, 0) // FILL_ME_IN
}

@(test)
test_defer_if_and_switch_when :: proc(t: ^testing.T) {
	cleaned := false
	enabled := true
	{
		defer if enabled {
			cleaned = true
		}
	}
	testing.expect_value(t, cleaned, false) // FILL_ME_IN

	PICK :: #config(KOAN_SWITCH, 2)
	result := 0
	when PICK == 1 {
		result = 10
	} else when PICK == 2 {
		result = 20
	} else {
		result = 30
	}
	testing.expect_value(t, result, 0) // FILL_ME_IN
}
