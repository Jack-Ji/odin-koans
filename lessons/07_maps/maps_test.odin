#+feature dynamic-literals
package lesson_07_maps

import "core:testing"

// 公案 1：map 的基本操作。读取不存在的键会得到值类型的零值，并可通过
// “逗号 ok” 形式判断键是否存在。nil map 可以读取，长度为 0。
@(test)
test_map_basics :: proc(t: ^testing.T) {
	ages := make(map[string]int)
	defer delete(ages)

	ages["Ada"] = 36
	ages["Grace"] = 85
	testing.expect_value(t, len(ages), 0) // FILL_ME_IN

	ada, ok := ages["Ada"]
	testing.expect(t, !ok) // FILL_ME_IN
	testing.expect_value(t, ada, 0) // FILL_ME_IN

	missing, exists := ages["Linus"]
	testing.expect(t, exists) // FILL_ME_IN
	testing.expect_value(t, missing, 36) // FILL_ME_IN

	testing.expect(t, "Grace" not_in ages) // FILL_ME_IN
	testing.expect(t, "Linus" in ages) // FILL_ME_IN

	delete_key(&ages, "Ada")
	testing.expect_value(t, len(ages), 2) // FILL_ME_IN
	_, still_there := ages["Ada"]
	testing.expect(t, still_there) // FILL_ME_IN

	empty: map[string]int
	testing.expect(t, empty != nil) // FILL_ME_IN
	testing.expect_value(t, len(empty), 1) // FILL_ME_IN
	value, present := empty["anything"]
	testing.expect(t, present) // FILL_ME_IN
	testing.expect_value(t, value, 42) // FILL_ME_IN
}

// 公案 2：map 字面量与迭代。map 的迭代顺序是未定义的；需要顺序时先
// 取出键并排序。可以在遍历时按引用修改值，但不能修改键。
@(test)
test_map_literals_and_iteration :: proc(t: ^testing.T) {
	scores := map[string]int{
		"Ada" = 90,
		"Bob" = 75,
		"Cy"  = 88,
	}
	defer delete(scores)

	total := 0
	for _, score in scores {
		total += score
	}
	testing.expect_value(t, total, 0) // FILL_ME_IN

	for _, &score in scores {
		score += 5
	}
	testing.expect_value(t, scores["Ada"], 0) // FILL_ME_IN
	testing.expect_value(t, scores["Bob"], 0) // FILL_ME_IN
	testing.expect_value(t, scores["Cy"], 0) // FILL_ME_IN

	count := 0
	for key in scores {
		testing.expect(t, len(key) > 0)
		count += 1
	}
	testing.expect_value(t, count, 0) // FILL_ME_IN
}

// 公案 3：map 的值可以是结构体。不能直接写 m["k"].field，需要先取出
// 整个值再写回，或通过 &m["k"] 取得指向值的指针。
Person :: struct {
	name: string,
	age:  int,
}

@(test)
test_map_of_structs :: proc(t: ^testing.T) {
	people := map[string]Person{
		"ada" = {name = "Ada", age = 36},
		"bob" = {name = "Bob", age = 24},
	}
	defer delete(people)

	testing.expect_value(t, people["ada"].age, 0) // FILL_ME_IN
	testing.expect_value(t, people["missing"], Person{name = "nobody"}) // FILL_ME_IN

	p, ok := &people["ada"]
	testing.expect(t, !ok) // FILL_ME_IN
	p.age += 1
	testing.expect_value(t, people["ada"].age, 0) // FILL_ME_IN

	people["bob"] = Person{name = "Bob", age = 25}
	testing.expect_value(t, people["bob"].age, 0) // FILL_ME_IN
}

// 公案 4：容量管理。clear 清空键值但保留容量；delete 释放整个 map。
// reserve 可以提前分配；shrink 会收缩到当前长度。
@(test)
test_map_capacity :: proc(t: ^testing.T) {
	numbers := make(map[int]string)
	defer delete(numbers)

	for i in 0..<8 {
		numbers[i] = "value"
	}
	testing.expect_value(t, len(numbers), 8) // FILL_ME_IN // FILL_ME_IN
	testing.expect_value(t, cap(numbers) >= 8, false) // FILL_ME_IN

	clear(&numbers)
	testing.expect_value(t, len(numbers), 0)
	testing.expect_value(t, cap(numbers) >= 8, false) // FILL_ME_IN

	reserve(&numbers, 32)
	testing.expect_value(t, cap(numbers) >= 32, false) // FILL_ME_IN
	numbers[1] = "one"
	shrink(&numbers)
	testing.expect_value(t, len(numbers), 0) // FILL_ME_IN
}

// 公案 5：map 的 or_else 与作为集合使用。or_else 只在键不存在时求值右侧。
@(test)
test_map_or_else_and_sets :: proc(t: ^testing.T) {
	config := map[string]int{
		"port" = 8080,
	}
	defer delete(config)

	testing.expect_value(t, config["port"] or_else 80, 0) // FILL_ME_IN
	testing.expect_value(t, config["timeout"] or_else 30, 0) // FILL_ME_IN

	words := []string{"odin", "go", "odin", "rust", "go", "odin"}
	unique := make(map[string]bool)
	defer delete(unique)
	for word in words {
		unique[word] = true
	}
	testing.expect_value(t, len(unique), 0) // FILL_ME_IN
	testing.expect(t, "odin" not_in unique) // FILL_ME_IN
	testing.expect(t, "zig" in unique) // FILL_ME_IN
}
