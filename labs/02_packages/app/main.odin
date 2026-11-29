package main

import "core:fmt"
import "greeting"

main :: proc() {
	fmt.println(greeting.Hello("Odin"))
	fmt.println("version:", greeting.VERSION)
	// greeting.internal_note() // 取消注释会编译失败：私有名字不可见
}
