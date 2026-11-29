package main

import rl "vendor:raylib"

main :: proc() {
	rl.InitWindow(800, 450, "Odin Koans — raylib")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()
		rl.ClearBackground(rl.RAYWHITE)
		rl.DrawText("Hellope from raylib!", 190, 190, 30, rl.DARKGRAY)
		rl.DrawText("Press ESC to close", 280, 240, 20, rl.GRAY)
		rl.EndDrawing()
	}
}
