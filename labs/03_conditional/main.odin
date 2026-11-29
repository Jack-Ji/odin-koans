package main

import "core:fmt"

MODE :: #config(MODE, "dev")
BONUS :: #config(BONUS, false)

main :: proc() {
	fmt.println("os      =", ODIN_OS_STRING)
	fmt.println("arch    =", ODIN_ARCH_STRING)
	fmt.println("endian  =", ODIN_ENDIAN_STRING)
	fmt.println("platform=", PLATFORM)
	fmt.println("mode    =", MODE)
	fmt.println("bonus   =", BONUS)
	fmt.println("debug   =", ODIN_DEBUG)

	when MODE == "prod" {
		fmt.println("release checks enabled")
	} else {
		fmt.println("development checks enabled")
	}

	when BONUS {
		fmt.println("bonus feature compiled in")
	} else {
		fmt.println("bonus feature compiled out")
	}
}
