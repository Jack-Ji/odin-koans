package lesson_07_maps

import "core:testing"

// 混合复习：map 更新、成员判断与删除。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	counts := make(map[string]int)
	defer delete(counts)

	counts["a"] = 1
	counts["a"] += 1
	counts["b"] = 2
	testing.expect_value(t, len(counts), 0) // FILL_ME_IN
	testing.expect_value(t, counts["a"], 0) // FILL_ME_IN
	testing.expect_value(t, "b" in counts, false) // FILL_ME_IN

	delete_key(&counts, "b")
	testing.expect_value(t, len(counts), 0) // FILL_ME_IN
	testing.expect_value(t, counts["b"], 0) // FILL_ME_IN
}
