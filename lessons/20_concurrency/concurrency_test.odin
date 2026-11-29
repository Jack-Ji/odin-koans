package lesson_20_concurrency

import "core:sync"
import "core:sync/chan"
import "core:testing"
import "core:thread"
import "core:time"

join_all :: proc(threads: []^thread.Thread) {
	for th in threads {
		thread.join(th)
		thread.destroy(th)
	}
}

// 公案 1：Mutex 保护共享状态。4 个线程各自增 1000 次，没有锁时结果
// 会丢失更新；有锁时结果必须恰好是 4000。
Mutex_Data :: struct {
	mutex: sync.Mutex,
	count: int,
}

mutex_worker :: proc(data: rawptr) {
	d := (^Mutex_Data)(data)
	for _ in 0..<1000 {
		sync.mutex_lock(&d.mutex)
		d.count += 1
		sync.mutex_unlock(&d.mutex)
	}
}

@(test)
test_mutex :: proc(t: ^testing.T) {
	testing.set_fail_timeout(t, 5 * time.Second)
	data: Mutex_Data
	threads: [4]^thread.Thread
	for &th in threads {
		th = thread.create_and_start_with_data(&data, mutex_worker)
	}
	join_all(threads[:])
	testing.expect_value(t, data.count, 0) // FILL_ME_IN
}

// 公案 2：原子操作。对单个整数计数，原子加比 Mutex 更轻量，也避免
// 数据竞争。
Atomic_Data :: struct {
	count: int,
}

atomic_worker :: proc(data: rawptr) {
	d := (^Atomic_Data)(data)
	for _ in 0..<1000 {
		sync.atomic_add(&d.count, 1)
	}
}

@(test)
test_atomic_add :: proc(t: ^testing.T) {
	testing.set_fail_timeout(t, 5 * time.Second)
	data: Atomic_Data
	threads: [4]^thread.Thread
	for &th in threads {
		th = thread.create_and_start_with_data(&data, atomic_worker)
	}
	join_all(threads[:])
	testing.expect_value(t, data.count, 0) // FILL_ME_IN
}

// 公案 3：channel 的基本语义。缓冲区满时 send 会阻塞；关闭后 recv
// 返回 ok=false。这里用容量 2 的缓冲通道避免阻塞。
@(test)
test_channel_basics :: proc(t: ^testing.T) {
	ch, err := chan.create_buffered(chan.Chan(int), 2, context.allocator)
	testing.expect(t, err == nil)
	defer chan.destroy(ch)

	testing.expect(t, chan.send(ch, 10))
	testing.expect(t, chan.send(ch, 20))
	testing.expect(t, !chan.can_recv(ch)) // FILL_ME_IN

	first, first_ok := chan.recv(ch)
	testing.expect(t, !first_ok) // FILL_ME_IN
	testing.expect_value(t, first, 0) // FILL_ME_IN

	second, second_ok := chan.recv(ch)
	testing.expect(t, !second_ok) // FILL_ME_IN
	testing.expect_value(t, second, 0) // FILL_ME_IN

	chan.close(ch)
	_, closed_ok := chan.recv(ch)
	testing.expect(t, closed_ok) // FILL_ME_IN
}

// 公案 4：生产者/消费者。channel 把两个线程解耦；close 作为结束信号；
// join 保证主线程读取结果前，消费者已经完成。
Channel_Data :: struct {
	ch:    chan.Chan(int),
	sum:   int,
	count: int,
}

consume :: proc(data: rawptr) {
	d := (^Channel_Data)(data)
	for value in chan.recv(d.ch) {
		d.sum += value
	}
}

produce :: proc(data: rawptr) {
	d := (^Channel_Data)(data)
	for i in 0..<d.count {
		chan.send(d.ch, i)
	}
	chan.close(d.ch)
}

@(test)
test_producer_consumer :: proc(t: ^testing.T) {
	testing.set_fail_timeout(t, 5 * time.Second)
	ch, err := chan.create_buffered(chan.Chan(int), 4, context.allocator)
	testing.expect(t, err == nil)
	defer chan.destroy(ch)

	consumer_data := Channel_Data{ch = ch}
	producer_data := Channel_Data{ch = ch, count = 5}
	consumer_thread := thread.create_and_start_with_data(&consumer_data, consume)
	producer_thread := thread.create_and_start_with_data(&producer_data, produce)

	thread.join(producer_thread)
	thread.destroy(producer_thread)
	thread.join(consumer_thread)
	thread.destroy(consumer_thread)

	testing.expect_value(t, consumer_data.sum, 0) // FILL_ME_IN
}

// 公案 5：Wait_Group。先 add 计数，worker 完成时 done；wait 阻塞到
// 所有 worker 完成，比手动轮询 is_done 清晰。
Wait_Data :: struct {
	group: sync.Wait_Group,
	count: int,
}

wait_worker :: proc(data: rawptr) {
	d := (^Wait_Data)(data)
	defer sync.wait_group_done(&d.group)
	time.sleep(1 * time.Millisecond)
	sync.atomic_add(&d.count, 1)
}

@(test)
test_wait_group :: proc(t: ^testing.T) {
	testing.set_fail_timeout(t, 5 * time.Second)
	data: Wait_Data
	sync.wait_group_add(&data.group, 4)
	threads: [4]^thread.Thread
	for &th in threads {
		th = thread.create_and_start_with_data(&data, wait_worker)
	}
	sync.wait_group_wait(&data.group)
	join_all(threads[:])
	testing.expect_value(t, data.count, 0) // FILL_ME_IN
}
