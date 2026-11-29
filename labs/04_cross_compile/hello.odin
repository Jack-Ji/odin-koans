package main

import "core:fmt"

main :: proc() {
	fmt.printf("Hellope from %s/%s!\n", ODIN_OS_STRING, ODIN_ARCH_STRING)
}
