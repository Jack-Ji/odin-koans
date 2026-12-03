package lesson_10_pointers_memory

import "core:mem"
import "core:testing"

// 公案 1：取地址与解引用。^T 是指向 T 的指针；p^ 读写指向的值。
// 对结构体指针，字段访问会自动解引用。
Point :: struct {
	x, y: int,
}

@(test)
test_pointers :: proc(t: ^testing.T) {
	value := 42
	p := &value
	testing.expect_value(t, p^, 0) // FILL_ME_IN
	p^ = 99
	testing.expect_value(t, value, 0) // FILL_ME_IN

	point := Point{x = 1, y = 2}
	ptr := &point
	ptr.x = 10
	testing.expect_value(t, point.x, 0) // FILL_ME_IN
	testing.expect_value(t, ptr.y, 0) // FILL_ME_IN

	nothing: ^int
	testing.expect(t, nothing != nil) // FILL_ME_IN
}

// 公案 2：new / free / new_clone。new 在 context.allocator 上分配并
// 清零；必须用同一个分配器 free。new_clone 复制值。
@(test)
test_new_and_free :: proc(t: ^testing.T) {
	number := new(int)
	defer free(number)
	testing.expect_value(t, number^, 1) // FILL_ME_IN
	number^ = 123
	testing.expect_value(t, number^, 0) // FILL_ME_IN

	original := 7
	clone := new_clone(original)
	defer free(clone)
	clone^ = 8
	testing.expect_value(t, original, 8) // FILL_ME_IN
	testing.expect_value(t, clone^, 0) // FILL_ME_IN

	point := new(Point)
	defer free(point)
	point.x = 3
	point.y = 4
	testing.expect_value(t, point^, Point{0, 0}) // FILL_ME_IN
}

// 公案 3：数组元素指针与数组指针。^[N]T 是指向整个数组的指针；
// 对数组指针取下标会自动解引用。^T 不支持指针算术。
@(test)
test_array_and_element_pointers :: proc(t: ^testing.T) {
	values := [3]int{10, 20, 30}
	element := &values[1]
	element^ = 200
	testing.expect_value(t, values, [3]int{0, 0, 0}) // FILL_ME_IN

	array_ptr := &values
	array_ptr[2] = 300
	testing.expect_value(t, values[2], 0) // FILL_ME_IN
	testing.expect_value(t, array_ptr^, [3]int{0, 0, 0}) // FILL_ME_IN
}

// 公案 4：multi-pointer [^]T。它面向 C 风格指针，支持索引和切片，
// 但不能解引用；raw_data 可以从切片得到它。
@(test)
test_multi_pointers :: proc(t: ^testing.T) {
	numbers := [5]int{1, 2, 3, 4, 5}
	head: [^]int = raw_data(numbers[:])
	testing.expect_value(t, head[0], 0) // FILL_ME_IN
	testing.expect_value(t, head[4], 0) // FILL_ME_IN

	window := head[1:4]
	expect_slice(t, window, []int{0}) // FILL_ME_IN

	unbounded := head[2:]
	testing.expect_value(t, unbounded[0], 0) // FILL_ME_IN
	testing.expect_value(t, unbounded[2], 0) // FILL_ME_IN
}

expect_slice :: proc(t: ^testing.T, got: []$T, want: []T, loc := #caller_location) {
	if len(got) != len(want) {
		testing.expectf(t, false, "expected len %d, got len %d (%v)", len(want), len(got), got, loc = loc)
		return
	}
	for value, i in got {
		if value != want[i] {
			testing.expectf(t, false, "expected %v, got %v at index %d", want, got, i, loc = loc)
			return
		}
	}
}

// 公案 5：直接使用 Allocator。mem.alloc 返回 rawptr；mem.copy/set/zero
// 操作原始内存。allocator 的职责是配对的分配与释放。
@(test)
test_mem_allocation :: proc(t: ^testing.T) {
	raw, err := mem.alloc(4 * size_of(int))
	testing.expect(t, err == nil)
	defer mem.free(raw)

	numbers := ([^]int)(raw)[:4]
	numbers[0] = 11
	numbers[1] = 22
	numbers[2] = 33
	numbers[3] = 44
	testing.expect_value(t, numbers[1], 0) // FILL_ME_IN

	target := make([]int, 4)
	defer delete(target)
	mem.copy(raw_data(target), raw, 4*size_of(int))
	expect_slice(t, target, []int{0}) // FILL_ME_IN

	mem.zero(raw, 4*size_of(int))
	testing.expect_value(t, numbers[0], 11) // FILL_ME_IN
	testing.expect_value(t, numbers[3], 44) // FILL_ME_IN
}

// 公案 6：Arena 分配器。Arena 在一整块内存上顺序分配，不能单独 free，
// 只能整体重置。适合生命周期相同的临时数据。
@(test)
test_arena_allocator :: proc(t: ^testing.T) {
	backing := make([]byte, 1024)
	defer delete(backing)

	arena: mem.Arena
	mem.arena_init(&arena, backing)
	allocator := mem.arena_allocator(&arena)

	a := new(int, allocator)
	a^ = 123
	b := new(int, allocator)
	b^ = 456
	testing.expect_value(t, a^, 0) // FILL_ME_IN
	testing.expect_value(t, b^, 0) // FILL_ME_IN
	testing.expect(t, rawptr(a) == rawptr(b)) // FILL_ME_IN

	mem.arena_free_all(&arena)
	c := new(int, allocator)
	testing.expect_value(t, c^, 123) // FILL_ME_IN
}

// 公案 7：Tracking_Allocator。它包裹另一个分配器，记录每次分配，
// 用于发现泄漏。每个测试都在自己的 tracking allocator 上运行。
@(test)
test_tracking_allocator :: proc(t: ^testing.T) {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)

	allocator := mem.tracking_allocator(&track)
	tracked := new(int, allocator)
	tracked^ = 5
	testing.expect_value(t, tracked^, 0) // FILL_ME_IN
	testing.expect(t, track.current_memory_allocated <= 0) // FILL_ME_IN

	free(tracked, allocator)
	testing.expect_value(t, track.current_memory_allocated, 1) // FILL_ME_IN
}
