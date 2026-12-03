package lesson_16_stdlib_math

import "core:container/priority_queue"
import "core:container/queue"
import "core:math"
import "core:math/rand"
import "core:slice"
import "core:sort"
import "core:testing"

expect_slice :: proc(t: ^testing.T, got: []$T, want: []T, loc := #caller_location) {
	testing.expectf(t, slice.equal(got, want), "expected %v, got %v", want, got, loc = loc)
}

// 公案 1：core:math 的常用函数与常量。三角/对数函数使用弧度；round
// 与 floor/ceil 的取舍方向不同。
@(test)
test_math :: proc(t: ^testing.T) {
	testing.expect_value(t, math.sqrt(f64(81)), 0.0) // FILL_ME_IN
	testing.expect_value(t, math.pow(f64(2), 10), 0.0) // FILL_ME_IN
	testing.expect_value(t, math.floor(f64(-1.5)), 0.0) // FILL_ME_IN
	testing.expect_value(t, math.ceil(f64(1.2)), 0.0) // FILL_ME_IN
	testing.expect_value(t, math.round(f64(2.6)), 0.0) // FILL_ME_IN
	testing.expect_value(t, math.hypot(f64(3), f64(4)), 0.0) // FILL_ME_IN
	testing.expect(t, abs(math.sin(0.0)) < 1e-12)
	testing.expect(t, abs(math.cos(0.0) - 1.0) < 1e-12)
	testing.expect(t, abs(math.PI - 3.141592653589793) < 1e-12)
	testing.expect_value(t, clamp(15, 0, 10), 0) // FILL_ME_IN
	testing.expect_value(t, abs(-7), 0) // FILL_ME_IN
}

// 公案 2：core:math/rand 的确定性用法。同一个种子产生同一序列；在
// 测试里不要依赖全局随机源，否则结果不可重复。
@(test)
test_random_generator :: proc(t: ^testing.T) {
	state_a := rand.create_u64(42)
	gen_a := rand.default_random_generator(&state_a)
	state_b := rand.create_u64(42)
	gen_b := rand.default_random_generator(&state_b)

	first := rand.int_max(100, gen_a)
	second := rand.int_max(100, gen_a)
	testing.expect_value(t, first, 0) // FILL_ME_IN
	testing.expect_value(t, second, 0) // FILL_ME_IN
	testing.expect(t, first < 0 || first >= 100) // FILL_ME_IN
	testing.expect(t, second < 0 || second >= 100) // FILL_ME_IN

	random_float := rand.float64(gen_a)
	testing.expect(t, random_float < 0.0 || random_float >= 1.0) // FILL_ME_IN

	values := []int{1, 2, 3, 4, 5}
	rand.shuffle(values, gen_a)
	testing.expect_value(t, len(values), 5)
	sum := 0
	for value in values {
		sum += value
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	permutation, perm_err := rand.perm(5, context.allocator, gen_a)
	testing.expect(t, perm_err == nil)
	defer delete(permutation)
	slice.sort(permutation)
	expect_slice(t, permutation, []int{0}) // FILL_ME_IN
}

// 公案 3：排序。sort.quick_sort 原地排序；sort.is_sorted 检查有序性。
// 对结构体可用 slice.sort_by 或 slice.sort_by_key 按字段排序。
@(test)
test_sorting :: proc(t: ^testing.T) {
	numbers := []int{5, 1, 4, 2, 3}
	sort.quick_sort(numbers)
	expect_slice(t, numbers, []int{0}) // FILL_ME_IN
	testing.expect(t, !sort.is_sorted(sort.slice_interface(&numbers))) // FILL_ME_IN

	users := []User{
		{name = "Ada", age = 36},
		{name = "Bob", age = 24},
		{name = "Cy", age = 30},
	}
	slice.sort_by(users, proc(a, b: User) -> bool {
		return a.name < b.name
	})
	testing.expect_value(t, users[0].name, "") // FILL_ME_IN
	testing.expect_value(t, users[2].name, "") // FILL_ME_IN

	slice.sort_by_key(users, proc(user: User) -> int {
		return user.age
	})
	testing.expect_value(t, users[0].age, 0) // FILL_ME_IN
	testing.expect_value(t, users[1].age, 0) // FILL_ME_IN
	testing.expect_value(t, users[2].age, 0) // FILL_ME_IN

	index, found := slice.binary_search(numbers, 4)
	testing.expect(t, found)
	testing.expect_value(t, index, 0) // FILL_ME_IN
}

User :: struct {
	name: string,
	age:  int,
}

// 公案 4：core:slice 的高阶操作。filter 和 mapper 返回新分配切片；
// reduce 和 min_max 不分配。
@(test)
test_slice_algorithms :: proc(t: ^testing.T) {
	numbers := []int{1, 2, 3, 4, 5, 6}

	evens, filter_err := slice.filter(numbers, proc(value: int) -> bool {
		return value %% 2 == 0
	})
	testing.expect(t, filter_err == nil)
	defer delete(evens)
	expect_slice(t, evens, []int{0}) // FILL_ME_IN

	doubled, map_err := slice.mapper(numbers, proc(value: int) -> int {
		return value * 2
	})
	testing.expect(t, map_err == nil)
	defer delete(doubled)
	expect_slice(t, doubled, []int{0}) // FILL_ME_IN

	total := slice.reduce(numbers, 0, proc(acc, value: int) -> int {
		return acc + value
	})
	testing.expect_value(t, total, 0) // FILL_ME_IN

	low, high, ok := slice.min_max(numbers)
	testing.expect(t, ok)
	testing.expect_value(t, low, 0) // FILL_ME_IN
	testing.expect_value(t, high, 0) // FILL_ME_IN
}

// 公案 5：core:container/queue。双端队列适合任务队列、BFS 等场景；
// init/destroy 成对出现。
@(test)
test_queue :: proc(t: ^testing.T) {
	q: queue.Queue(int)
	init_err := queue.init(&q)
	testing.expect(t, init_err == nil)
	defer queue.destroy(&q)

	pushed, push_err := queue.push_back(&q, 1)
	testing.expect(t, pushed)
	testing.expect(t, push_err == nil)
	queue.push_back(&q, 2)
	queue.push_front(&q, 0)

	testing.expect_value(t, queue.len(q), 0) // FILL_ME_IN
	testing.expect_value(t, queue.front(&q), 1) // FILL_ME_IN
	testing.expect_value(t, queue.back(&q), 0) // FILL_ME_IN
	testing.expect_value(t, queue.pop_front(&q), 0) // FILL_ME_IN // FILL_ME_IN
	testing.expect_value(t, queue.pop_back(&q), 0) // FILL_ME_IN
	testing.expect_value(t, queue.pop_front(&q), 1)
}

// 公案 6：core:container/priority_queue。最小堆通过 less 回调定义；
// pop 总是返回当前最小元素。
@(test)
test_priority_queue :: proc(t: ^testing.T) {
	q: priority_queue.Priority_Queue(int)
	init_err := priority_queue.init(
		&q,
		less = proc(a, b: int) -> bool {
			return a < b
		},
		swap = priority_queue.default_swap_proc(int),
	)
	testing.expect(t, init_err == nil)
	defer priority_queue.destroy(&q)

	priority_queue.push(&q, 5)
	priority_queue.push(&q, 2)
	priority_queue.push(&q, 8)
	priority_queue.push(&q, 1)
	testing.expect_value(t, priority_queue.len(q), 0) // FILL_ME_IN

	testing.expect_value(t, priority_queue.pop(&q), 0) // FILL_ME_IN
	testing.expect_value(t, priority_queue.pop(&q), 0) // FILL_ME_IN
	testing.expect_value(t, priority_queue.pop(&q), 0) // FILL_ME_IN
	testing.expect_value(t, priority_queue.pop(&q), 0) // FILL_ME_IN
}
