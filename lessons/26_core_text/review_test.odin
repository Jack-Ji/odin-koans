package lesson_26_core_text

import "core:testing"
import "core:text/regex"

// 混合复习：正则捕获组与字符串切片。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	re, err := regex.create(`(\d+)-(\d+)`)
	testing.expect_value(t, err, nil)
	defer regex.destroy(re)

	capture, matched := regex.match_and_allocate_capture(re, "range 12-34")
	testing.expect_value(t, matched, false) // FILL_ME_IN
	testing.expect_value(t, len(capture.groups), 0) // FILL_ME_IN
	testing.expect_value(t, capture.groups[1], "") // FILL_ME_IN
	testing.expect_value(t, capture.groups[2], "") // FILL_ME_IN
	regex.destroy_capture(capture)
}
