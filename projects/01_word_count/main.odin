package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

Word_Count :: struct {
	word:  string,
	count: int,
}

// 统计单词：按空白切分，去掉首尾标点，大小写不敏感。
// 返回 map 的 key 由函数分配，调用者用 destroy_counts 释放。
count_words :: proc(text: string) -> map[string]int {
	counts := make(map[string]int)
	fields, fields_err := strings.fields(text)
	if fields_err != nil {
		return counts
	}
	defer delete(fields)
	for raw_word in fields {
		word := strings.trim(raw_word, ".,!?;:\"'()[]{}")
		if len(word) == 0 {
			continue
		}
		lower, err := strings.to_lower(word)
		if err != nil {
			continue
		}
		if existing, ok := counts[lower]; ok {
			counts[lower] = existing // FILL_ME_IN: 出现次数 +1
			delete(lower)
		} else {
			counts[lower] = 0 // FILL_ME_IN: 第一次出现
		}
	}
	return counts
}

destroy_counts :: proc(counts: map[string]int) {
	for key in counts {
		delete(key)
	}
	delete(counts)
}

// 按出现次数降序排序；次数相同按单词字典序升序。
// 返回切片借用 map 的 key，调用者只需 delete 切片本身。
sorted_counts :: proc(counts: map[string]int) -> []Word_Count {
	result := make([]Word_Count, len(counts))
	index := 0
	for word, count in counts {
		result[index] = {word = word, count = count}
		index += 1
	}
	slice.sort_by(result, proc(a, b: Word_Count) -> bool {
		// FILL_ME_IN: 次数降序；次数相同按单词升序。
		return false
	})
	return result
}

main :: proc() {
	if len(os.args) < 2 {
		fmt.eprintln("usage: word_count <file>")
		os.exit(1)
	}
	data, read_err := os.read_entire_file(os.args[1], context.allocator)
	if read_err != nil {
		fmt.eprintf("could not read %s: %v\n", os.args[1], read_err)
		os.exit(1)
	}
	defer delete(data)

	counts := count_words(string(data))
	defer destroy_counts(counts)
	entries := sorted_counts(counts)
	defer delete(entries)

	for entry in entries {
		fmt.printf("%6d  %s\n", entry.count, entry.word)
	}
}
