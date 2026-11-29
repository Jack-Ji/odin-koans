package lesson_19_testing

import "core:testing"

review_safe_div :: proc(a, b: int) -> (int, bool) {
	if b == 0 {
		return 0, false
	}
	return a / b, true
}

// 混合复习：表驱动测试、成功路径与失败路径。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	cases := []struct {
		a, b:    int,
		want:    int,
		want_ok: bool,
	}{
		{10, 2, 5, true},
		{7, 0, 0, false},
		{9, 3, 3, true},
	}
	for c in cases {
		got, ok := review_safe_div(c.a, c.b)
		testing.expect_value(t, got, c.want)
		testing.expect_value(t, ok, c.want_ok)
	}

	got, _ := review_safe_div(8, 4)
	testing.expect_value(t, got, 0) // FILL_ME_IN
	zero, _ := review_safe_div(7, 0)
	testing.expect_value(t, zero, 0) // FILL_ME_IN
	_, ok := review_safe_div(6, 0)
	testing.expect_value(t, ok, false) // FILL_ME_IN
}
