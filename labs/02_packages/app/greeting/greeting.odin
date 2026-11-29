package greeting

import "core:fmt"

VERSION :: "1.0.0"

// 导出名字必须首字母大写；小写名字仅在包内可见。
Hello :: proc(name: string) -> string {
	return fmt.tprintf("Hellope, %s! (greeting %s)", name, VERSION)
}

@(private)
internal_note :: proc() -> string {
	return "not visible outside package greeting"
}
