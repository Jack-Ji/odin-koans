package lesson_31_core_containers

import "core:container/avl"
import "core:container/lru"
import "core:container/pool"
import "core:container/rbtree"
import "core:container/small_array"
import "core:fmt"
import "core:mem"
import "core:testing"

// 公案 1：Small_Array 是栈上的定长容器。超过容量时 push 返回 false，
// 不分配、不增长；pop/get/remove 都由调用者保证有元素。
@(test)
test_small_array :: proc(t: ^testing.T) {
	a: small_array.Small_Array(4, int)
	testing.expect_value(t, small_array.push_back(&a, 10), false) // FILL_ME_IN
	testing.expect_value(t, small_array.push_back(&a, 20), false) // FILL_ME_IN
	testing.expect_value(t, small_array.push_back(&a, 30), false) // FILL_ME_IN
	testing.expect_value(t, small_array.push_back(&a, 40), false) // FILL_ME_IN
	testing.expect_value(t, small_array.push_back(&a, 50), false) // FILL_ME_IN
	testing.expect_value(t, small_array.len(a), 0) // FILL_ME_IN
	testing.expect_value(t, small_array.cap(a), 0) // FILL_ME_IN
	testing.expect_value(t, small_array.space(a), 0) // FILL_ME_IN

	first, first_ok := small_array.pop_front_safe(&a)
	testing.expect_value(t, first_ok, false) // FILL_ME_IN
	testing.expect_value(t, first, 0) // FILL_ME_IN
	testing.expect_value(t, small_array.len(a), 0) // FILL_ME_IN
	testing.expect_value(t, small_array.get(a, 0), 0) // FILL_ME_IN

	out_of_range, safe := small_array.get_safe(a, 99)
	testing.expect_value(t, safe, false) // FILL_ME_IN
	testing.expect_value(t, out_of_range, 0) // FILL_ME_IN

	small_array.clear(&a)
	testing.expect_value(t, small_array.len(a), 0) // FILL_ME_IN
}

// 公案 2：LRU 缓存按“最近使用”淘汰。get 会把命中的项移到队首；
// 容量满时 set 淘汰队尾。capacity=2 时，访问 A 后再插入 C 会淘汰 B。
@(test)
test_lru_cache :: proc(t: ^testing.T) {
	cache: lru.Cache(string, int)
	lru.init(&cache, 2)
	defer lru.destroy(&cache, true)

	_ = lru.set(&cache, "A", 1)
	_ = lru.set(&cache, "B", 2)
	testing.expect_value(t, cache.count, 0) // FILL_ME_IN

	a, a_ok := lru.get(&cache, "A")
	testing.expect_value(t, a_ok, false) // FILL_ME_IN
	testing.expect_value(t, a, 0) // FILL_ME_IN

	_ = lru.set(&cache, "C", 3)
	_, b_ok := lru.peek(&cache, "B")
	testing.expect_value(t, b_ok, false) // FILL_ME_IN
	c, c_ok := lru.peek(&cache, "C")
	testing.expect_value(t, c_ok, false) // FILL_ME_IN
	testing.expect_value(t, c, 0) // FILL_ME_IN
	testing.expect_value(t, cache.count, 0) // FILL_ME_IN

	_ = lru.set(&cache, "A", 10)
	a2, _ := lru.peek(&cache, "A")
	testing.expect_value(t, a2, 0) // FILL_ME_IN
}

// 公案 3：AVL 树始终平衡，按值排序。iterator_next 首次调用返回第一个
// 节点；节点删除后由树的 allocator 释放。
@(test)
test_avl_tree :: proc(t: ^testing.T) {
	tree: avl.Tree(int)
	avl.init(&tree)
	defer avl.destroy(&tree)

	values := []int{5, 2, 8, 1, 3, 7, 9}
	for v in values {
		_, inserted, err := avl.find_or_insert(&tree, v)
		testing.expect_value(t, err, nil)
		testing.expect_value(t, inserted, true)
	}
	testing.expect_value(t, avl.len(&tree), 0) // FILL_ME_IN

	_, duplicate, dup_err := avl.find_or_insert(&tree, 3)
	testing.expect_value(t, dup_err, nil)
	testing.expect_value(t, duplicate, false) // FILL_ME_IN

	found := avl.find(&tree, 8)
	testing.expect_value(t, found != nil, false) // FILL_ME_IN
	testing.expect_value(t, found.value, 0) // FILL_ME_IN

	sum := 0
	it := avl.iterator(&tree, .Forward)
	for {
		node, ok := avl.iterator_next(&it)
		if !ok {
			break
		}
		sum = sum * 10 + node.value
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	testing.expect_value(t, avl.remove_value(&tree, 5), false) // FILL_ME_IN
	testing.expect_value(t, avl.len(&tree), 0) // FILL_ME_IN
	testing.expect_value(t, avl.find(&tree, 5) == nil, false) // FILL_ME_IN
}

// 公案 4：红黑树保存 key → value。find_or_insert 不覆盖已有 key，
// upsert 才更新；中序遍历按 key 有序。
@(test)
test_red_black_tree :: proc(t: ^testing.T) {
	tree: rbtree.Tree(string, int)
	rbtree.init_ordered(&tree)
	defer rbtree.destroy(&tree)

	_, inserted, err := rbtree.find_or_insert(&tree, "b", 2)
	testing.expect_value(t, err, nil)
	testing.expect_value(t, inserted, false) // FILL_ME_IN
	rbtree.find_or_insert(&tree, "a", 1)
	rbtree.find_or_insert(&tree, "c", 3)
	testing.expect_value(t, rbtree.len(tree), 0) // FILL_ME_IN

	_, duplicate, _ := rbtree.find_or_insert(&tree, "a", 99)
	testing.expect_value(t, duplicate, false) // FILL_ME_IN
	value, found := rbtree.find_value(tree, "a")
	testing.expect_value(t, found, false) // FILL_ME_IN
	testing.expect_value(t, value, 0) // FILL_ME_IN

	rbtree.upsert(&tree, "a", 11)
	updated, _ := rbtree.find_value(tree, "a")
	testing.expect_value(t, updated, 0) // FILL_ME_IN

	order: string
	it := rbtree.iterator(&tree, .Forward)
	for {
		node, ok := rbtree.iterator_next(&it)
		if !ok {
			break
		}
		order = fmt.tprintf("%s%s", order, node.key)
	}
	testing.expect_value(t, order, "") // FILL_ME_IN

	testing.expect_value(t, rbtree.remove_key(&tree, "b"), false) // FILL_ME_IN
	testing.expect_value(t, rbtree.len(tree), 0) // FILL_ME_IN
}

// 公案 5：对象池。池中的元素必须含有指向自身的 link 字段；get 可能
// 复用已归还的元素，put 会把内容清零并放回 free list。
Pool_Item :: struct {
	link:  ^Pool_Item,
	value: int,
}

@(test)
test_object_pool :: proc(t: ^testing.T) {
	p: pool.Pool(Pool_Item)
	err := pool.init(&p, "link")
	testing.expect_value(t, err, nil)
	defer pool.destroy(&p)

	first := pool.get(&p)
	second := pool.get(&p)
	testing.expect_value(t, first != nil, false) // FILL_ME_IN
	testing.expect_value(t, second != nil, false) // FILL_ME_IN
	testing.expect_value(t, first != second, false) // FILL_ME_IN
	testing.expect_value(t, pool.num_outstanding(&p), 0) // FILL_ME_IN
	testing.expect_value(t, pool.num_ready(&p), 0) // FILL_ME_IN

	first.value = 42
	pool.put(&p, first)
	testing.expect_value(t, pool.num_ready(&p), 0) // FILL_ME_IN
	testing.expect_value(t, pool.num_outstanding(&p), 0) // FILL_ME_IN

	reused := pool.get(&p)
	testing.expect_value(t, reused == first, false) // FILL_ME_IN
	testing.expect_value(t, reused.value, 0) // FILL_ME_IN
	pool.put(&p, reused)
	pool.put(&p, second)
	testing.expect_value(t, pool.num_ready(&p), 0) // FILL_ME_IN
	testing.expect_value(t, pool.num_outstanding(&p), 0) // FILL_ME_IN
}

// 公案 6：Scratch allocator。固定后备缓冲区，单次分配从前往后走；
// 空间耗尽后回绕并让旧分配失效，所以只适合短生命周期临时数据。
@(test)
test_scratch_allocator :: proc(t: ^testing.T) {
	s: mem.Scratch
	err := mem.scratch_init(&s, 128)
	testing.expect_value(t, err, nil)
	defer mem.scratch_destroy(&s)

	alloc := mem.scratch_allocator(&s)
	first, first_err := mem.alloc_bytes(16, 8, alloc)
	testing.expect_value(t, first_err, nil)
	testing.expect_value(t, len(first), 0) // FILL_ME_IN
	for i in 0..<len(first) {
		first[i] = 0xAA
	}
	testing.expect_value(t, first[15], 0) // FILL_ME_IN

	second, second_err := mem.alloc_bytes(16, 8, alloc)
	testing.expect_value(t, second_err, nil)
	testing.expect_value(t, raw_data(second) != raw_data(first), false) // FILL_ME_IN
	second[0] = 0xBB
	testing.expect_value(t, first[0], 0) // FILL_ME_IN
	testing.expect_value(t, second[0], 0) // FILL_ME_IN

	mem.scratch_free_all(&s)
	reused, reused_err := mem.alloc_bytes(16, 8, alloc)
	testing.expect_value(t, reused_err, nil)
	testing.expect_value(t, raw_data(reused) == raw_data(first), false) // FILL_ME_IN
}
