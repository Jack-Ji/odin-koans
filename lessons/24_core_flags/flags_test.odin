package lesson_24_core_flags

import "core:flags"
import "core:fmt"
import "core:strings"
import "core:testing"

// 公案 1：Odin 风格的命令行。标志写作 -name:value；布尔标志只写 -name
// 就表示 true。结构体字段名里的下划线在命令行上写成连字符。
Mode :: enum {
	Dev,
	Prod,
}

Perm :: enum {
	Read,
	Write,
	Exec,
}

Options :: struct {
	port:        int             `usage:"TCP 端口"`,
	verbose:     bool            `usage:"输出更多日志"`,
	mode:        Mode            `usage:"运行模式"`,
	max_retries: int             `usage:"重试次数"`,
	name:        string          `args:"pos=0,required" usage:"服务名（位置参数）"`,
	perms:       bit_set[Perm]   `usage:"权限集合"`,
}

@(test)
test_odin_style :: proc(t: ^testing.T) {
	o: Options
	args := [?]string{
		"-port:8080",
		"-verbose",
		"-mode:Prod",
		"-max-retries:3",
		"-perms:Read,Exec",
		"gateway",
	}
	err := flags.parse(&o, args[:])
	testing.expect_value(t, err, nil)
	testing.expect_value(t, o.port, 0) // FILL_ME_IN
	testing.expect_value(t, o.verbose, false) // FILL_ME_IN
	testing.expect_value(t, o.mode == .Prod, false) // FILL_ME_IN
	testing.expect_value(t, o.max_retries, 0) // FILL_ME_IN
	testing.expect_value(t, o.name, "") // FILL_ME_IN
	testing.expect_value(t, card(o.perms), 0) // FILL_ME_IN
	testing.expect_value(t, .Read in o.perms, false) // FILL_ME_IN
	testing.expect_value(t, .Write in o.perms, false) // FILL_ME_IN
}

// 公案 2：Unix 风格。--flag=value 是常见约定；-- 之后的参数不再被解析，
// 全部进入 overflow 字段。重复的动态数组标志会追加。
Unix_Options :: struct {
	port:     int,
	verbose:  bool,
	mode:     Mode,
	tags:     [dynamic]string,
	overflow: [dynamic]string,
}

@(test)
test_unix_style_and_overflow :: proc(t: ^testing.T) {
	o: Unix_Options
	defer {
		delete(o.tags)
		delete(o.overflow)
	}

	args := [?]string{
		"--port=9000",
		"--verbose",
		"--mode=Dev",
		"--tags=edge",
		"--tags=v2",
		"--",
		"leftover-a",
		"leftover-b",
	}
	err := flags.parse(&o, args[:], .Unix)
	testing.expect_value(t, err, nil)
	testing.expect_value(t, o.port, 0) // FILL_ME_IN
	testing.expect_value(t, o.verbose, false) // FILL_ME_IN
	testing.expect_value(t, o.mode == .Dev, false) // FILL_ME_IN
	testing.expect_value(t, len(o.tags), 0) // FILL_ME_IN
	testing.expect_value(t, o.tags[1], "") // FILL_ME_IN
	testing.expect_value(t, len(o.overflow), 0) // FILL_ME_IN
	testing.expect_value(t, o.overflow[0], "") // FILL_ME_IN
}

// 公案 3：缺省值与校验。只提供必需的位置参数时，其它字段保持零值。
// 缺少 required 字段、未知标志或无法转换的值都会返回错误。
@(test)
test_defaults_and_validation :: proc(t: ^testing.T) {
	o: Options
	err := flags.parse(&o, []string{"billing"})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, o.port, 0) // FILL_ME_IN
	testing.expect_value(t, o.verbose, false) // FILL_ME_IN
	testing.expect_value(t, o.mode == .Dev, false) // FILL_ME_IN
	testing.expect_value(t, card(o.perms), 0) // FILL_ME_IN

	// required 的 pos=0 字段没有提供。
	missing: Options
	missing_err := flags.parse(&missing, nil)
	testing.expect(t, missing_err != nil)
	testing.expect(t, strings.contains(fmt.tprintf("%v", missing_err), "name"))

	// 未知标志。
	unknown: Options
	unknown_err := flags.parse(&unknown, []string{"-bogus", "svc"})
	testing.expect(t, unknown_err != nil)

	// 枚举值无法解析。
	bad_enum: Options
	bad_enum_err := flags.parse(&bad_enum, []string{"-mode:Staging", "svc"})
	testing.expect(t, bad_enum_err != nil)
}

// 公案 4：map 标志。形如 -env:KEY=VALUE 的参数会写入 map 字段；
// map 是分配出来的，测试结束时需要 delete。
@(test)
test_map_flags :: proc(t: ^testing.T) {
	Env_Options :: struct {
		env: map[string]string,
	}

	o: Env_Options
	defer delete(o.env)

	args := [?]string{"-env:REGION=eu-west", "-env:STAGE=prod"}
	err := flags.parse(&o, args[:])
	testing.expect_value(t, err, nil)
	testing.expect_value(t, len(o.env), 0) // FILL_ME_IN
	testing.expect_value(t, o.env["REGION"], "") // FILL_ME_IN
	testing.expect_value(t, o.env["STAGE"], "") // FILL_ME_IN
	testing.expect_value(t, o.env["MISSING"], "") // FILL_ME_IN
}

// 公案 5：自动生成用法说明与帮助请求。write_usage 读取 args / usage 标签；
// -help / -h 会让 parse 返回 flags.Help_Request，调用者可以单独处理。
Usage_Options :: struct {
	port:   int    `usage:"TCP port to listen on"`,
	secret: string `args:"hidden" usage:"should not be printed"`,
	name:   string `args:"pos=0,required" usage:"service name"`,
}

@(test)
test_usage_and_help :: proc(t: ^testing.T) {
	b: strings.Builder
	defer strings.builder_destroy(&b)

	flags.write_usage(strings.to_writer(&b), Usage_Options)
	usage := strings.to_string(b)
	testing.expect(t, strings.contains(usage, "TCP port to listen on"))
	testing.expect(t, strings.contains(usage, "service name"))
	testing.expect_value(t, strings.contains(usage, "should not be printed"), false) // FILL_ME_IN
	testing.expect_value(t, strings.contains(usage, "secret"), false) // FILL_ME_IN

	o: Usage_Options
	err := flags.parse(&o, []string{"-help"})
	_, is_help := err.(flags.Help_Request)
	testing.expect_value(t, is_help, false) // FILL_ME_IN
}
