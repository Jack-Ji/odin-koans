package main

import "core:c"
import "core:fmt"
import stbi "vendor:stb/image"

WIDTH  :: 64
HEIGHT :: 64

main :: proc() {
	pixels: [WIDTH * HEIGHT * 4]u8
	for y in 0 ..< HEIGHT {
		for x in 0 ..< WIDTH {
			offset := (y * WIDTH + x) * 4
			pixels[offset + 0] = u8(x * 255 / (WIDTH - 1))
			pixels[offset + 1] = u8(y * 255 / (HEIGHT - 1))
			pixels[offset + 2] = 128
			pixels[offset + 3] = 255
		}
	}

	written := stbi.write_png("stb_demo.png", WIDTH, HEIGHT, 4, &pixels[0], 0)
	if written == 0 {
		fmt.eprintln("failed to write stb_demo.png")
		return
	}
	fmt.println("wrote stb_demo.png")

	width, height, components: c.int
	loaded := stbi.load("stb_demo.png", &width, &height, &components, 4)
	if loaded == nil {
		fmt.eprintln("failed to load stb_demo.png:", stbi.failure_reason())
		return
	}
	defer stbi.image_free(loaded)

	fmt.printf("loaded %dx%d, %d channels\n", width, height, components)
	fmt.printf("first pixel: %d %d %d %d\n", loaded[0], loaded[1], loaded[2], loaded[3])
}
