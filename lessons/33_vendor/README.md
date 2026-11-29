# 33 · Vendor 生态系统

## 你将学会

- `vendor:` 集合如何工作
- `vendor:stb/image`：单头 C 图像库的绑定与内存所有权
- `vendor:miniaudio`：无设备生成 PCM；音频库的基本用法
- `vendor:raylib`：游戏/图形库，数学部分可无窗口使用
- `vendor:microui`：即时模式 UI，只生成绘制命令
- 常见 vendor 库的适用场景与系统依赖
- 何时直接使用 vendor 绑定，何时自己写 foreign import

## 对应资料

- `$ODIN_ROOT/vendor/`（每个包都有 README 与源码）
- [raylib 官网](https://www.raylib.com/)、[raylib cheatsheet](https://www.raylib.com/cheatsheet/cheatsheet.html)
- [SDL](https://www.libsdl.org/)、[GLFW](https://www.glfw.org/)
- [stb](https://github.com/nothings/stb)、[miniaudio](https://miniaud.io/)
- [microui](https://github.com/rxi/microui)
- 本项目的 `docs/vendor.md`、`labs/06_stb_image`、`labs/07_miniaudio`、`labs/08_raylib`

## 应用背景：为什么 vendor 集合重要

Odin 自带大量经过维护的 C 库绑定，位于编译器的 `vendor/` 目录。你不需要
包管理器：`import "vendor:raylib"` 就能使用。它们覆盖了系统编程之外最常见的
需求：

| 领域 | 常见包 | 典型用途 |
|---|---|---|
| 游戏/图形 | `raylib`, `sdl2`, `sdl3`, `glfw`, `OpenGL`, `vulkan`, `wgpu` | 窗口、输入、2D/3D 渲染、原型 |
| 图像/字体 | `stb/image`, `stb/truetype`, `stb/rect_pack`, `nanovg`, `fontstash` | 加载 PNG/JPG、位图字体、UI 文本 |
| 音频 | `miniaudio`, `stb/vorbis`, `portmidi` | 播放/采集、解码 OGG、MIDI |
| UI | `microui`, `raygui`, `nanovg` | 工具/调试界面、即时模式 UI |
| 物理 | `box2d`, `box3d` | 2D/3D 刚体物理 |
| 资产 | `cgltf`, `stb/image_resize` | glTF 模型、纹理缩放 |
| 网络 | `ENet` | 游戏 UDP 可靠传输 |
| 脚本 | `lua` | 嵌入脚本 |

Odin 的哲学是“少一层抽象”：绑定尽量贴近 C API，类型和所有权直接暴露。
这让你容易审计性能，但也意味着你要读头文件/绑定，自己管理资源（例如
`stbi.image_free`、`ma.waveform_uninit`、`raylib.CloseWindow`）。

## 怎么练

```sh
./koans 24
```

> **依赖提示**：`vendor:stb/image` 与 `vendor:miniaudio` 需要编译器目录下有
> 对应静态库。如果报 “Could not find the compiled STB libraries” 或
> “miniaudio version mismatch”，先运行：
>
> ```sh
> (cd "$ODIN_ROOT/vendor/stb/src" && ./build_stb.sh)
> (cd "$ODIN_ROOT/vendor/miniaudio/src" && ./build_miniaudio.sh)
> ```
>
> 其中 `ODIN_ROOT` 是 Odin 安装目录（`odin version` 所在目录的父级）。

## 提示

- `vendor:stb/image` 的 PNG 写回调和读回调都用 C 调用约定；回调中不要依赖
  Odin 的隐式 context，除非显式建立。
- `stbi.load_from_memory` 返回的内存必须 `stbi.image_free`；它不是 Odin
  allocator 分配的，testing 的 leak tracker 看不到它。
- `miniaudio.waveform_*` 可以在没有音频设备时使用；这是测试音频处理逻辑的
  好方法。
- `raylib` 的数学函数大多不依赖窗口；`InitWindow` 之后的调用才需要图形环境。
- `microui.Context` 很大（约 270 KiB），放在栈上可能触发栈溢出警告；该
  `new` 就 `free`。
- 很多图形/音频库需要系统开发包（X11、OpenGL、ALSA、PulseAudio 等）。
  编译失败时先看 linker 错误，再安装对应开发包。

## 延伸

- 用 `vendor:stb/image` 写一个批量图片缩略图工具（配合 `stb/image_resize2`）。
- 用 `vendor:miniaudio` 解码一个 OGG 文件并输出波形统计。
- 用 `vendor:raylib` 实现一个可交互的 Odin Koans 进度看板。
- 读一读 `vendor/raylib/raymath.odin`，看 Odin 如何用数组编程实现向量运算。
