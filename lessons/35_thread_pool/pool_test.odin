package lesson_35_thread_pool

import "base:intrinsics"
import "core:testing"
import "core:thread"

// 公案 1：线程池生命周期。任务先用 pool_add_task 入队，pool_start 启动
// worker，pool_finish 排空剩余任务并 join。完成的任务留在 done 队列，
// 用 pool_pop_done 取走。
Task_Counter :: struct {
	value: int,
}

increment_task :: proc(task: thread.Task) {
	counter := cast(^Task_Counter)task.data
	intrinsics.atomic_add(&counter.value, 1)
}

@(test)
test_pool_lifecycle :: proc(t: ^testing.T) {
	pool: thread.Pool
	thread.pool_init(&pool, allocator = context.allocator, thread_count = 4)
	defer thread.pool_destroy(&pool)

	counter: Task_Counter
	TASKS :: 64
	for i in 0..<TASKS {
		thread.pool_add_task(&pool, allocator = context.allocator, procedure = increment_task, data = &counter, user_index = i)
	}

	// 还没有 pool_start，worker 不会执行任务。
	testing.expect_value(t, counter.value, 0) // FILL_ME_IN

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

// 公案 2：每个任务有自己的 user_index 和 data。worker 数量、任务数量
// 互不影响；原子操作保证所有 worker 的写入不会丢失。
Square_Data :: struct {
	sum: int,
}

square_task :: proc(task: thread.Task) {
	data := cast(^Square_Data)task.data
	intrinsics.atomic_add(&data.sum, task.user_index * task.user_index)
}

@(test)
test_task_data_and_user_index :: proc(t: ^testing.T) {
	pool: thread.Pool
	thread.pool_init(&pool, allocator = context.allocator, thread_count = 3)
	defer thread.pool_destroy(&pool)

	data: Square_Data
	for i in 0..=20 {
		thread.pool_add_task(&pool, allocator = context.allocator, procedure = square_task, data = &data, user_index = i)
	}
	thread.pool_start(&pool)
	thread.pool_finish(&pool)

	// 0² + 1² + ... + 20² = 2870
	testing.expect_value(t, data.sum, 0) // FILL_ME_IN
}

// 公案 3：线程初始化/清理回调。每个 worker 线程在启动时调用 init_proc，
// 在退出时调用 fini_proc；主线程和 worker 之间仍然要用原子操作共享计数。
Callback_Data :: struct {
	init_count: int,
	fini_count: int,
	ran_tasks:  int,
}

pool_init_callback :: proc(th: ^thread.Thread, user_data: rawptr) {
	data := cast(^Callback_Data)user_data
	intrinsics.atomic_add(&data.init_count, 1)
}

pool_fini_callback :: proc(th: ^thread.Thread, user_data: rawptr) {
	data := cast(^Callback_Data)user_data
	intrinsics.atomic_add(&data.fini_count, 1)
}

callback_task :: proc(task: thread.Task) {
	data := cast(^Callback_Data)task.data
	intrinsics.atomic_add(&data.ran_tasks, 1)
}

@(test)
test_pool_callbacks :: proc(t: ^testing.T) {
	pool: thread.Pool
	data: Callback_Data
	thread.pool_init(
		&pool,
		allocator = context.allocator,
		thread_count = 3,
		init_proc = pool_init_callback,
		init_data = &data,
		fini_proc = pool_fini_callback,
		fini_data = &data,
	)
	defer thread.pool_destroy(&pool)

	thread.pool_add_task(&pool, allocator = context.allocator, procedure = callback_task, data = &data)
	thread.pool_start(&pool)
	thread.pool_finish(&pool)

	testing.expect_value(t, data.init_count, 0) // FILL_ME_IN
	testing.expect_value(t, data.fini_count, 0) // FILL_ME_IN
	testing.expect_value(t, data.ran_tasks, 0) // FILL_ME_IN
}
