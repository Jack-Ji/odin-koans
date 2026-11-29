package lesson_26_core_text

import "core:strings"
import "core:testing"
import "core:text/match"
import "core:text/regex"
import "core:text/scanner"
import "core:text/table"

// 公案 1：编译正则并取得捕获组。groups[0] 是完整匹配，后续依次是
// 第 1、2… 个括号组。capture 和 regex 都要显式释放。
@(test)
test_regex_captures :: proc(t: ^testing.T) {
	re, err := regex.create(`(\d+)-(\d+)`)
	testing.expect_value(t, err, nil)
	defer regex.destroy(re)

	capture, matched := regex.match_and_allocate_capture(re, "order 42-7")
	testing.expect_value(t, matched, false) // FILL_ME_IN
	testing.expect_value(t, len(capture.groups), 0) // FILL_ME_IN
	testing.expect_value(t, capture.groups[0], "") // FILL_ME_IN
	testing.expect_value(t, capture.groups[1], "") // FILL_ME_IN
	testing.expect_value(t, capture.groups[2], "") // FILL_ME_IN
	testing.expect_value(t, capture.pos[0][0], 0) // FILL_ME_IN
	regex.destroy_capture(capture)

	missing, found := regex.match_and_allocate_capture(re, "no digits here")
	testing.expect_value(t, found, false) // FILL_ME_IN
	testing.expect_value(t, len(missing.groups), 0) // FILL_ME_IN
}

// 公案 2：迭代匹配。create_iterator 预编译正则和捕获缓冲；
// match_iterator 返回每个匹配的 Capture。flag 会改变匹配语义。
@(test)
test_regex_iterator_and_flags :: proc(t: ^testing.T) {
	it, err := regex.create_iterator("Hello hello HELLO", "hello", {.Case_Insensitive})
	testing.expect_value(t, err, nil)
	defer regex.destroy(it)

	count := 0
	first: string
	for {
		capture, _, ok := regex.match_iterator(&it)
		if !ok {
			break
		}
		if count == 0 {
			first = capture.groups[0]
		}
		count += 1
	}
	testing.expect_value(t, count, 0) // FILL_ME_IN
	testing.expect_value(t, first, "") // FILL_ME_IN
	testing.expect_value(t, len(it.capture.groups) >= 10, false) // FILL_ME_IN
}

// 公案 3：词法扫描。scanner 把源码切成 token；负值 rune 表示
// Ident / Int / Float 等类别，扫描结束返回 scanner.EOF。
@(test)
test_scanner_tokens :: proc(t: ^testing.T) {
	s: scanner.Scanner
	scanner.init(&s, "let x = 42 + y")

	tokens, idents, ints := 0, 0, 0
	first_text: string
	int_text: string
	for tok := scanner.scan(&s); tok != scanner.EOF; tok = scanner.scan(&s) {
		tokens += 1
		text := s.src[s.tok_pos:s.tok_end]
		switch tok {
		case scanner.Ident:
			idents += 1
			if first_text == "" {
				first_text = text
			}
		case scanner.Int:
			ints += 1
			int_text = text
		}
	}
	testing.expect_value(t, tokens, 0) // FILL_ME_IN
	testing.expect_value(t, idents, 0) // FILL_ME_IN
	testing.expect_value(t, ints, 0) // FILL_ME_IN
	testing.expect_value(t, first_text, "") // FILL_ME_IN
	testing.expect_value(t, int_text, "") // FILL_ME_IN
	testing.expect_value(t, s.pos.line, 0) // FILL_ME_IN
}

// 公案 4：Lua 风格的模式匹配。text/match 比正则轻量，适合 %a+、
// %d+、捕获和替换；matcher_capture(0) 是第一个括号组。
@(test)
test_lua_style_match :: proc(t: ^testing.T) {
	m := match.matcher_init("alice@example", "(%a+)@(%a+)")
	full, ok := match.matcher_match(&m)
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, full, "") // FILL_ME_IN
	testing.expect_value(t, match.matcher_capture(&m, 0), "") // FILL_ME_IN
	testing.expect_value(t, match.matcher_capture(&m, 1), "") // FILL_ME_IN

	words := match.matcher_init("one two three", "%a+")
	word_count := 0
	for {
		_, _, found := match.matcher_match_iter(&words)
		if !found {
			break
		}
		word_count += 1
	}
	testing.expect_value(t, word_count, 0) // FILL_ME_IN

	b: strings.Builder
	defer strings.builder_destroy(&b)
	replaced := match.gsub(&b, "a1b2c3", "%d", "#")
	testing.expect_value(t, replaced, "") // FILL_ME_IN
}

// 公案 5：文本表格。Table 记录表头和数据行；write_plain_table 负责
// 计算列宽并输出 ASCII 表格。单元格对齐是每格独立属性。
@(test)
test_table_output :: proc(t: ^testing.T) {
	tbl: table.Table
	table.init(&tbl)
	defer table.destroy(&tbl)

	table.header(&tbl, "Name", "Score")
	table.row(&tbl, "Odin", 42)
	table.row(&tbl, "Go", 7)
	testing.expect_value(t, tbl.nr_cols, 0) // FILL_ME_IN
	testing.expect_value(t, tbl.nr_rows, 0) // FILL_ME_IN
	testing.expect_value(t, table.get_cell(&tbl, 1, 0).text, "") // FILL_ME_IN
	testing.expect_value(t, table.get_cell(&tbl, 1, 1).text, "") // FILL_ME_IN

	table.set_cell_alignment(&tbl, 1, 1, .Right)
	testing.expect_value(t, table.get_cell(&tbl, 1, 1).alignment == .Right, false) // FILL_ME_IN

	b: strings.Builder
	defer strings.builder_destroy(&b)
	table.write_plain_table(strings.to_writer(&b), &tbl)
	out := strings.to_string(b)
	testing.expect_value(t, strings.contains(out, "|Odin|   42|"), false) // FILL_ME_IN
	testing.expect_value(t, strings.contains(out, "|Go  |7    |"), false) // FILL_ME_IN
	testing.expect_value(t, strings.contains(out, "+----+-----+"), false) // FILL_ME_IN
}
