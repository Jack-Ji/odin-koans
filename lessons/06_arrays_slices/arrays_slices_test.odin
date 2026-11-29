package lesson_06_arrays_slices

import "core:slice"
import "core:testing"

// 对切片做逐元素比较；testing.expect_value 只适用于可比较类型。
expect_slice :: proc(t: ^testing.T, got: []$T, want: []T) {
	testing.expectf(t, slice.equal(got, want), "expected %v, got %v", want, got)
}

// 公案 1：固定长度数组。数组长度是类型的一部分；[?]T 让编译器根据
// 初始化列表推断长度。数组支持逐元素（array programming）运算。
@(test)
test_fixed_arrays :: proc(t: ^testing.T) {
	primes := [?]int{2, 3, 5, 7, 11}
	testing.expect_value(t, len(primes), 0) // FILL_ME_IN
	testing.expect_value(t, primes[0], 0) // FILL_ME_IN
	testing.expect_value(t, primes[4], 0) // FILL_ME_IN
	#assert(len(primes) == 5)

	counts := [?]int{
		0 = 10,
		2 = 30,
		4..=5 = 50,
	}
	testing.expect_value(t, len(counts), 0) // FILL_ME_IN
	testing.expect_value(t, counts[0], 0) // FILL_ME_IN
	testing.expect_value(t, counts[1], 0)
	testing.expect_value(t, counts[3], 0)
	testing.expect_value(t, counts[4], 0) // FILL_ME_IN
	testing.expect_value(t, counts[5], 0) // FILL_ME_IN

	a := [3]f32{1, 4, 9}
	b := [3]f32{2, 4, 8}
	testing.expect_value(t, a + b, [3]f32{0, 0, 0}) // FILL_ME_IN
	testing.expect_value(t, a * b, [3]f32{0, 0, 0}) // FILL_ME_IN
	testing.expect_value(t, swizzle(a, 2, 1, 0), [3]f32{0, 0, 0}) // FILL_ME_IN
}

// 公案 2：数组赋值是按值复制；切片则像“窗口”，与底层数组共享内存。
@(test)
test_array_copy_vs_slice_alias :: proc(t: ^testing.T) {
	original := [3]int{1, 2, 3}
	copy_of_array := original
	copy_of_array[0] = 99
	testing.expect_value(t, original[0], 99) // FILL_ME_IN
	testing.expect_value(t, copy_of_array[0], 1) // FILL_ME_IN

	storage := [6]int{0, 1, 1, 2, 3, 5}
	window := storage[1:4]
	testing.expect_value(t, len(window), 0) // FILL_ME_IN
	expect_slice(t, window, []int{0}) // FILL_ME_IN

	window[0] = 42
	testing.expect_value(t, storage[1], 1) // FILL_ME_IN
	testing.expect_value(t, storage[0], 42) // FILL_ME_IN

	full := storage[:]
	testing.expect_value(t, len(full), 0) // FILL_ME_IN
	testing.expect_value(t, full[5], 0) // FILL_ME_IN

	nothing: []int
	testing.expect(t, nothing != nil) // FILL_ME_IN
	testing.expect_value(t, len(nothing), 1) // FILL_ME_IN
}

// 公案 3：动态数组。append 可能重新分配；reserve / resize / clear / pop
// 各有明确语义，动态数组必须手动 delete。
@(test)
test_dynamic_arrays :: proc(t: ^testing.T) {
	numbers: [dynamic]int
	defer delete(numbers)

	append(&numbers, 1, 2, 3)
	testing.expect_value(t, len(numbers), 0) // FILL_ME_IN
	testing.expect_value(t, cap(numbers) >= 3, true)

	reserve(&numbers, 16)
	testing.expect_value(t, len(numbers), 3)
	testing.expect_value(t, cap(numbers) >= 16, true)

	resize(&numbers, 5)
	testing.expect_value(t, len(numbers), 5)
	testing.expect_value(t, numbers[3], 1) // FILL_ME_IN
	testing.expect_value(t, numbers[4], 1) // FILL_ME_IN

	last := pop(&numbers)
	testing.expect_value(t, last, 1) // FILL_ME_IN
	testing.expect_value(t, len(numbers), 0) // FILL_ME_IN

	more := []int{4, 5}
	append(&numbers, ..more)
	testing.expect_value(t, len(numbers), 0) // FILL_ME_IN

	clear(&numbers)
	testing.expect_value(t, len(numbers), 0)
	testing.expect_value(t, cap(numbers) >= 16, true)

	append(&numbers, 1, 2, 3, 4, 5)
	ordered_remove(&numbers, 0)
	expect_slice(t, numbers[:], []int{0}) // FILL_ME_IN
	unordered_remove(&numbers, 1)
	expect_slice(t, numbers[:], []int{0}) // FILL_ME_IN
}

// 公案 4：用 make 分配的切片与 copy。切片本身是值，但底层数据共享。
@(test)
test_make_and_copy :: proc(t: ^testing.T) {
	source := []int{10, 20, 30}
	target := make([]int, len(source))
	defer delete(target)

	copied := copy(target, source)
	testing.expect_value(t, copied, 0) // FILL_ME_IN
	expect_slice(t, target, []int{0}) // FILL_ME_IN

	target[0] = 99
	testing.expect_value(t, source[0], 99) // FILL_ME_IN

	extra := make([]int, 5)
	defer delete(extra)
	copy(extra, source)
	expect_slice(t, extra, []int{0}) // FILL_ME_IN
}

// 公案 5：按引用遍历；以及固定容量动态数组 [dynamic; N]T。后者存放在
// 栈上，永不分配，append 返回实际写入的元素数。
@(test)
test_by_reference_and_fixed_capacity :: proc(t: ^testing.T) {
	values := []int{1, 2, 3}
	for &value in values {
		value *= 10
	}
	expect_slice(t, values, []int{0}) // FILL_ME_IN

	queue: [dynamic; 4]int
	testing.expect_value(t, cap(queue), 0) // FILL_ME_IN
	first := append(&queue, 1, 2, 3)
	testing.expect_value(t, first, 0) // FILL_ME_IN
	second := append(&queue, 4, 5)
	testing.expect_value(t, second, 0) // FILL_ME_IN
	third := append(&queue, 6)
	testing.expect_value(t, third, 1) // FILL_ME_IN
	expect_slice(t, queue[:], []int{0}) // FILL_ME_IN
}

// 公案 6：切片的切片。对切片再切片时，low/high 是相对于当前切片的；
// 切片本身只有指针和长度，没有 cap（这一点和 Go 不同）。
@(test)
test_reslicing :: proc(t: ^testing.T) {
	backing := [8]int{0, 1, 2, 3, 4, 5, 6, 7}
	part := backing[2:6]
	expect_slice(t, part, []int{0}) // FILL_ME_IN
	testing.expect_value(t, len(part), 0) // FILL_ME_IN

	inner := part[1:3]
	expect_slice(t, inner, []int{0}) // FILL_ME_IN
	testing.expect_value(t, len(inner), 0) // FILL_ME_IN

	head := part[:2]
	tail := part[2:]
	expect_slice(t, head, []int{0}) // FILL_ME_IN
	expect_slice(t, tail, []int{0}) // FILL_ME_IN
}
