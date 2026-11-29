package lesson_35_thread_pool

import "base:intrinsics"
import "core:testing"
import "core:thread"

Review_Pool_Counter :: struct {
	value: int,
}

review_pool_task :: proc(task: thread.Task) {
	counter := cast(^Review_Pool_Counter)task.data
	intrinsics.atomic_add(&counter.value, 1)
}

// 混合复习：线程池、原子计数与任务队列。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	pool: thread.Pool
	thread.pool_init(&pool, allocator = context.allocator, thread_count = 2)
	defer thread.pool_destroy(&pool)

	counter: Review_Pool_Counter
	for i in 0..<32 {
		thread.pool_add_task(&pool, allocator = context.allocator, procedure = review_pool_task, data = &counter, user_index = i)
	}
	thread.pool_start(&pool)
	thread.pool_finish(&pool)
	testing.expect_value(t, counter.value, 0) // FILL_ME_IN

	drained := 0
	for {
		_, ok := thread.pool_pop_done(&pool)
		if !ok {
			break
		}
		drained += 1
	}
	testing.expect_value(t, drained, 0) // FILL_ME_IN
}
