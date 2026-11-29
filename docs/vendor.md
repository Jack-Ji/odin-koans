# Vendor 库指南

`vendor/` 是 Odin 编译器自带的 C 库绑定集合。它不是包管理器，而是随编译器
一起分发的、经过维护的绑定与（部分）预编译库。`import "vendor:raylib"` 即可
使用，无需安装 Odin 包。

## 1. 目录与链接模型

每个 vendor 包通常包含：

- `.odin` 绑定文件；
- `lib/` 下的预编译静态库（某些平台/库）；
- `src/` 下的 C 源码与构建脚本；
- `README.md` / `LICENSE`。

绑定文件通过 `foreign import` 指向库：

```odin
foreign import lib "lib/miniaudio.a"
```

因此：

- 许可证是各库自己的（见每个目录的 LICENSE）；
- 目标平台必须有对应的库文件；
- 预编译库可能与绑定版本不一致（例如 miniaudio），需要重建；
- 系统库依赖（X11、OpenGL、ALSA…）不由 Odin 提供，需要自行安装。

## 2. 构建缺失的库

```sh
# 位置由 Odin 安装目录决定
ODIN_ROOT=/path/to/Odin

(cd "$ODIN_ROOT/vendor/stb/src" && ./build_stb.sh)
(cd "$ODIN_ROOT/vendor/miniaudio/src" && ./build_miniaudio.sh)
```

这两个脚本会调用 `cc` / `ar`，生成 `vendor/<lib>/lib/` 下的静态库。构建
`vendor` 库需要 C 编译器；构建 Windows 库通常需要在 Windows 上或使用交叉
工具链。

## 3. 常见 vendor 包与选型

| 需求 | 包 | 说明 |
|---|---|---|
| 快速 2D/3D 游戏原型 | `vendor:raylib` | 简单窗口/输入/渲染/音频，内置数学；适合教学和原型 |
| 跨平台窗口/输入 | `vendor:sdl2`, `vendor:sdl3` | 生态成熟，支持音频、控制器、线程；系统库需安装 |
| OpenGL/Vulkan 窗口 | `vendor:glfw` | 轻量窗口 + 上下文；渲染 API 自己选（OpenGL/Vulkan） |
| 图像加载 | `vendor:stb/image` | PNG/JPG/GIF/BMP/PSD/TGA/HDR；单头库 |
| 图像缩放 | `vendor:stb/image` 的 resize2 | 高质量缩放；常与 image 一起使用 |
| 字体 | `vendor:stb/truetype`, `vendor:fontstash`, `vendor:nanovg` | TTF 光栅化、排版、矢量 UI |
| 音频 | `vendor:miniaudio` | 播放/采集/解码/编码；单头库 |
| OGG 解码 | `vendor:stb/vorbis` | 常与 miniaudio/raylib 配合 |
| 即时 UI | `vendor:microui`, `vendor:raygui` | 轻量工具/调试界面 |
| 2D/3D 物理 | `vendor:box2d`, `vendor:box3d` | 刚体、碰撞、约束 |
| glTF | `vendor:cgltf` | 模型/材质/动画加载 |
| 网络 | `vendor:ENet` | 游戏用可靠 UDP |
| 脚本 | `vendor:lua` | 嵌入 Lua 5.4/5.5 |
| 图形 API | `vendor:OpenGL`, `vendor:vulkan`, `vendor:wgpu` | 底层绑定 |

## 4. 所有权与错误处理

Vendor 绑定尽量贴近 C，因此 Odin 的 RAII/allocator 不会自动接管：

- C 分配的内存用 C 的释放函数，例如 `stbi.image_free`；
- 设备/上下文/窗口成对 init/uninit 或 create/destroy；
- 错误通常是 enum `result` / `ERROR`，不是异常；
- 回调是 `proc "c"`：没有隐式 `context`，需要时用
  `runtime.default_context()` 或 `context = ...` 显式建立；
- 线程安全由 C 库决定，Odin 不会额外加锁。

## 5. 何时使用 vendor vs 自己写 foreign import

使用 vendor：

- 绑定已存在且维护良好；
- 你接受其版本与构建方式；
- 库的 ABI 稳定。

自己写 foreign import：

- 只需要库的一小部分 API；
- 内部/私有库；
- 需要绑定到特定版本或自定义 ABI；
- 想避免大量绑定代码的编译开销。

## 6. 本项目的 vendor 实验

- `lessons/33_vendor`：stb image、miniaudio waveform、raylib math、microui
  的无窗口测试；
- `labs/06_stb_image`：生成/读回 PNG；
- `labs/07_miniaudio`：生成 WAV；
- `labs/08_raylib`：窗口与游戏循环。

运行 `./koans labs` 查看说明。
