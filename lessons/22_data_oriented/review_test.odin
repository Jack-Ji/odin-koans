package lesson_22_data_oriented

import "core:testing"

Review_Flags :: bit_field u16 {
	kind:    u8   | 3,
	enabled: bool | 1,
}

// 混合复习：bit_field 与 SOA 视图。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	testing.expect_value(t, size_of(Review_Flags), 0) // FILL_ME_IN
	f: Review_Flags
	f.kind = 5
	f.enabled = true
	testing.expect_value(t, f.kind, 0) // FILL_ME_IN
	testing.expect_value(t, f.enabled, false) // FILL_ME_IN

	Point2 :: struct {
		x, y: int,
	}
	points: #soa[2]Point2
	points[0] = {1, 2}
	points.x[1] = 3
	points[1].y = 4
	testing.expect_value(t, points.x[1], 0) // FILL_ME_IN
	testing.expect_value(t, points[1].y, 0) // FILL_ME_IN
}
