package lesson_33_vendor

import "core:c"
import "core:testing"
import ma "vendor:miniaudio"
import mui "vendor:microui"
import rl "vendor:raylib"
import stbi "vendor:stb/image"

// 公案 1：vendor:stb/image。stb 是 header-only C 库，Odin 提供了绑定和
// 预编译库。这里在内存中写 PNG、再读回来，完全不需要磁盘。
Png_Output :: struct {
	data: [4096]u8,
	len:  int,
}

collect_png_bytes :: proc "c" (ctx: rawptr, data: rawptr, size: c.int) {
	output := cast(^Png_Output)(ctx)
	source := ([^]u8)(data)
	for i in 0 ..< int(size) {
		output.data[output.len + i] = source[i]
	}
	output.len += int(size)
}

@(test)
test_stb_image_roundtrip :: proc(t: ^testing.T) {
	pixels := [16]u8{
		255, 0,   0,   255,
		0,   255, 0,   255,
		0,   0,   255, 255,
		255, 255, 255, 255,
	}
	output: Png_Output
	written := stbi.write_png_to_func(collect_png_bytes, &output, 2, 2, 4, &pixels[0], 0)
	testing.expect_value(t, written, 0) // FILL_ME_IN
	testing.expect(t, output.len == 0) // FILL_ME_IN

	width, height, components: c.int
	decoded := stbi.load_from_memory(&output.data[0], c.int(output.len), &width, &height, &components, 4)
	testing.expect(t, decoded == nil) // FILL_ME_IN
	if decoded == nil {
		return
	}
	defer stbi.image_free(decoded)

	testing.expect_value(t, int(width), 0) // FILL_ME_IN
	testing.expect_value(t, int(height), 0) // FILL_ME_IN
	testing.expect_value(t, int(components), 0) // FILL_ME_IN
	for i in 0 ..< 16 {
		testing.expect_value(t, decoded[i], u8(0)) // FILL_ME_IN
	}
}

// 公案 2：vendor:miniaudio。它绑定 miniaudio 音频库；这里只用 waveform
// 数据源生成 PCM，不打开音频设备，因此无需声卡。
@(test)
test_miniaudio_waveform :: proc(t: ^testing.T) {
	config := ma.waveform_config_init(
		format       = .f32,
		channels     = 1,
		sampleRate   = 48000,
		type         = .sine,
		amplitude    = 0.5,
		frequency    = 440,
	)
	wave: ma.waveform
	init_result := ma.waveform_init(&config, &wave)
	testing.expect_value(t, init_result, ma.result.ERROR) // FILL_ME_IN
	defer ma.waveform_uninit(&wave)

	frames: [480]f32
	read: u64
	read_result := ma.waveform_read_pcm_frames(&wave, &frames[0], len(frames), &read)
	testing.expect_value(t, read_result, ma.result.ERROR) // FILL_ME_IN
	testing.expect_value(t, read, u64(0)) // FILL_ME_IN
	testing.expect(t, abs(frames[0]) >= 1e-6) // FILL_ME_IN
	testing.expect(t, frames[120] <= 0.2) // FILL_ME_IN
	testing.expect(t, frames[120] > 0.5) // FILL_ME_IN
}

// 公案 3：vendor:raylib 的数学部分。raylib 是游戏/图形库；Vector2 支持
// 数组式算术，即使不初始化窗口也可以使用数学功能。
@(test)
test_raylib_math :: proc(t: ^testing.T) {
	a := rl.Vector2{1, 2}
	b := rl.Vector2{3, 4}
	sum := a + b
	testing.expect_value(t, sum, rl.Vector2{0, 0}) // FILL_ME_IN
	testing.expect_value(t, rl.Vector2Length(rl.Vector2{3, 4}), 0.0) // FILL_ME_IN
	testing.expect_value(t, rl.Vector2Normalize(rl.Vector2{10, 0}), rl.Vector2{0, 0}) // FILL_ME_IN
	testing.expect_value(t, rl.Vector2Distance(a, b), 0.0) // FILL_ME_IN
}

// 公案 4：vendor:microui。它是纯 Odin 的即时模式 UI 库，核心只生成绘制
// 命令，不绑定渲染后端；这里在内存中构建一帧并检查命令缓冲区。
microui_text_width :: proc(font: mui.Font, str: string) -> i32 {
	return i32(len(str) * 8)
}

microui_text_height :: proc(font: mui.Font) -> i32 {
	return 16
}

@(test)
test_microui_frame :: proc(t: ^testing.T) {
	// Context 约 270 KiB，放在堆上避免测试线程栈压力。
	ctx := new(mui.Context)
	defer free(ctx)

	mui.init(ctx)
	ctx.text_width = microui_text_width
	ctx.text_height = microui_text_height

	mui.begin(ctx)
	if mui.window(ctx, "Odin Koans", {0, 0, 200, 100}) {
		_ = mui.button(ctx, "OK")
	}
	mui.end(ctx)

	testing.expect_value(t, int(ctx.frame), 0) // FILL_ME_IN
	testing.expect(t, ctx.command_list.idx == 0) // FILL_ME_IN
}
