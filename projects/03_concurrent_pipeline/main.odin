package main

import "core:fmt"
import "core:sync/chan"
import "core:thread"

Pipeline_Worker :: struct {
	jobs:    chan.Chan(int),
	results: chan.Chan(int),
}

square_worker :: proc(data: rawptr) {
	worker := (^Pipeline_Worker)(data)
	for value in chan.recv(worker.jobs) {
		chan.send(worker.results, 0) // FILL_ME_IN: 发送平方值
	}
}

// 用 worker_count 个线程计算 values 的平方和。jobs 是输入通道，results
// 是输出通道；主线程不直接访问 worker 的栈。
sum_of_squares :: proc(values: []int, worker_count: int) -> (sum: int, ok: bool) {
	if worker_count <= 0 || len(values) == 0 {
		return 0, false
	}

	jobs, jobs_err := chan.create_buffered(chan.Chan(int), len(values), context.allocator)
	if jobs_err != nil {
		return 0, false
	}
	defer chan.destroy(jobs)

	results, results_err := chan.create_buffered(chan.Chan(int), len(values), context.allocator)
	if results_err != nil {
		return 0, false
	}
	defer chan.destroy(results)

	worker_data := Pipeline_Worker{jobs = jobs, results = results}
	threads := make([]^thread.Thread, worker_count)
	defer delete(threads)
	for i in 0..<worker_count {
		threads[i] = thread.create_and_start_with_data(&worker_data, square_worker)
	}

	for value in values {
		chan.send(jobs, value)
	}
	chan.close(jobs)

	for _ in 0..<len(values) {
		value, received := chan.recv(results)
		if !received {
			break
		}
		sum += value
	}

	for worker in threads {
		thread.join(worker)
		thread.destroy(worker)
	}
	return 0, false // FILL_ME_IN: 返回 sum 和 true
}

main :: proc() {
	values: [10]int
	for i in 0..<len(values) {
		values[i] = i + 1
	}
	total, ok := sum_of_squares(values[:], 4)
	if !ok {
		fmt.eprintln("pipeline failed")
		return
	}
	fmt.printf("sum of squares 1..10 = %d\n", total)
}
