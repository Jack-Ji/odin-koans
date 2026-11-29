package lesson_24_core_flags

import "core:flags"
import "core:testing"

Review_Options :: struct {
	port: int,
	name: string `args:"pos=0,required"`,
}

// 混合复习：CLI 解析、整数与字符串。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	o: Review_Options
	err := flags.parse(&o, []string{"-port:8080", "service"})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, o.port, 0) // FILL_ME_IN
	testing.expect_value(t, o.name, "") // FILL_ME_IN
	testing.expect_value(t, len(o.name), 0) // FILL_ME_IN
}
