package lesson_18_stdlib_time

import "core:testing"
import "core:time"

// 混合复习：时间组件、日期与 Duration。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	stamp, ok := time.components_to_time(2024, 2, 29, 13, 45, 30)
	testing.expect_value(t, ok, false) // FILL_ME_IN

	year, month, day := time.date(stamp)
	testing.expect_value(t, year, 0) // FILL_ME_IN
	testing.expect_value(t, month == time.Month.February, false) // FILL_ME_IN
	testing.expect_value(t, day, 0) // FILL_ME_IN

	elapsed := time.diff(stamp, time.time_add(stamp, 24 * time.Hour))
	testing.expect_value(t, elapsed == 24 * time.Hour, false) // FILL_ME_IN
}
