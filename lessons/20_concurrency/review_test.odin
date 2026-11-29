package lesson_20_concurrency

import "base:intrinsics"
import "core:testing"
import "core:thread"

Review_Counter :: struct {
	value: int,
}

review_worker :: proc(data: rawptr) {
	counter := cast(^Review_Counter)data
	for _ in 0..<1000 {
		intrinsics.atomic_add(&counter.value, 1)
	}
}

// 混合复习：线程生命周期与原子操作。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	counter: Review_Counter
	th := thread.create_and_start_with_data(&counter, review_worker)
	thread.join(th)
	thread.destroy(th)
	testing.expect_value(t, counter.value, 0) // FILL_ME_IN
}
