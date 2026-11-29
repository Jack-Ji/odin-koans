#+feature dynamic-literals
package lesson_12_errors

import "core:testing"

// 公案 1：把成功/失败作为多个返回值。这是 Odin 最常见的错误处理方式，
// 不带异常，也不隐藏分配或控制流。
parse_digit :: proc(text: string) -> (value: int, ok: bool) {
	if len(text) != 1 {
		return 0, false
	}
	ch := text[0]
	if ch < '0' || ch > '9' {
		return 0, false
	}
	return int(ch - '0'), true
}

@(test)
test_value_ok_idiom :: proc(t: ^testing.T) {
	value, ok := parse_digit("7")
	testing.expect(t, !ok) // FILL_ME_IN
	testing.expect_value(t, value, 0) // FILL_ME_IN

	bad, bad_ok := parse_digit("x")
	testing.expect(t, bad_ok) // FILL_ME_IN
	testing.expect_value(t, bad, 1) // FILL_ME_IN

	testing.expect_value(t, parse_digit("42") or_else -1, 0) // FILL_ME_IN
}

// 公案 2：or_return。表达式末尾若是错误（非 nil / false），当前过程会
// 立即返回该错误。多返回值过程必须给所有结果命名才能使用裸 return。
Io_Error :: enum {None, NotFound}
Parse_Error :: enum {None, Bad_Syntax}
App_Error :: union #shared_nil {Io_Error, Parse_Error}

load_number :: proc(kind: int) -> (value: int, err: App_Error) {
	switch kind {
	case 1:
		return 0, Io_Error.NotFound
	case 2:
		return 0, Parse_Error.Bad_Syntax
	}
	return 21, nil
}

double_number :: proc(kind: int) -> (result: int, err: App_Error) {
	value := load_number(kind) or_return
	result = value * 2
	return
}

@(test)
test_or_return :: proc(t: ^testing.T) {
	value, err := double_number(0)
	testing.expect(t, err != nil) // FILL_ME_IN
	testing.expect_value(t, value, 0) // FILL_ME_IN

	_, io_err := double_number(1)
	testing.expect(t, io_err == nil) // FILL_ME_IN
	_, is_io := io_err.(Io_Error)
	testing.expect(t, !is_io) // FILL_ME_IN

	_, parse_err := double_number(2)
	testing.expect(t, parse_err == nil) // FILL_ME_IN
	_, is_parse := parse_err.(Parse_Error)
	testing.expect(t, !is_parse) // FILL_ME_IN
}

// 公案 3：or_else。它为 map 缺失键、Maybe 空值、union 类型断言失败提供
// 默认值；右侧只在需要时求值。
@(test)
test_or_else :: proc(t: ^testing.T) {
	config := map[string]int{"port" = 8080}
	defer delete(config)

	testing.expect_value(t, config["port"] or_else 80, 0) // FILL_ME_IN
	testing.expect_value(t, config["timeout"] or_else 30, 0) // FILL_ME_IN

	missing: Maybe(int)
	testing.expect_value(t, missing.? or_else 99, 0) // FILL_ME_IN

	payload: union {
		int,
		string,
	} = "hello"
	testing.expect_value(t, payload.(int) or_else -1, 0) // FILL_ME_IN
	testing.expect_value(t, payload.(string) or_else "", "") // FILL_ME_IN
}

// 公案 4：or_continue / or_break。它们把“检查尾部 bool / 错误并 continue
// 或 break”的样板代码压缩成一个操作符。
maybe_value :: proc(i: int) -> (value: int, ok: bool) {
	if i %% 2 == 0 {
		return 0, false
	}
	return i, true
}

@(test)
test_or_continue_and_or_break :: proc(t: ^testing.T) {
	sum := 0
	for i in 0..<6 {
		value := maybe_value(i) or_continue
		sum += value
	}
	testing.expect_value(t, sum, 0) // FILL_ME_IN

	stopped_at := 0
	for i in 0..<10 {
		value := maybe_value(i) or_continue
		if value > 5 {
			stopped_at = i
			break
		}
	}
	testing.expect_value(t, stopped_at, 0) // FILL_ME_IN

	until_six :: proc(i: int) -> (value: int, ok: bool) {
		if i >= 6 {
			return 0, false
		}
		return i, true
	}
	loop_sum := 0
	for i in 0..<10 {
		value := until_six(i) or_break
		loop_sum += value
	}
	testing.expect_value(t, loop_sum, 0) // FILL_ME_IN
}

// 公案 5：检查错误的具体类型。union 错误可以用类型 switch 分类；这比
// 在错误枚举里塞进所有可能原因更容易扩展。
@(test)
test_error_inspection :: proc(t: ^testing.T) {
	describe_error :: proc(err: App_Error) -> string {
		switch inner in err {
		case Io_Error:
			switch inner {
			case .None:
				return "no io error"
			case .NotFound:
				return "not found"
			}
		case Parse_Error:
			switch inner {
			case .None:
				return "no parse error"
			case .Bad_Syntax:
				return "bad syntax"
			}
		case:
			return "no error"
		}
		return "unknown"
	}

	testing.expect_value(t, describe_error(nil), "") // FILL_ME_IN
	testing.expect_value(t, describe_error(Io_Error.NotFound), "") // FILL_ME_IN
	testing.expect_value(t, describe_error(Parse_Error.Bad_Syntax), "") // FILL_ME_IN
}

// 公案 6：#optional_ok。给返回 (T, bool) 的过程加上这个属性，调用方可以
// 只取 T 而忽略 bool；失败时得到零值。
lookup :: proc(found: bool) -> (value: int, ok: bool) #optional_ok {
	if !found {
		return 0, false
	}
	return 123, true
}

@(test)
test_optional_ok :: proc(t: ^testing.T) {
	testing.expect_value(t, lookup(true), 0) // FILL_ME_IN
	testing.expect_value(t, lookup(false), 123) // FILL_ME_IN

	value, ok := lookup(true)
	testing.expect(t, !ok) // FILL_ME_IN
	testing.expect_value(t, value, 0) // FILL_ME_IN
}
