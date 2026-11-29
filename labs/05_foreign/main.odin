package main

import "core:c"
import "core:fmt"

foreign import adder "adder.o"

foreign adder {
	add_i32 :: proc(a, b: c.int) -> c.int ---
}

main :: proc() {
	a := c.int(20)
	b := c.int(22)
	fmt.printf("%d + %d = %d\n", a, b, add_i32(a, b))
}
