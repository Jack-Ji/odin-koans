# Odin 工具链实用指南

本指南按“日常开发会用到”的顺序整理 Odin 编译器命令、包/集合、条件编译、
交叉编译、测试、诊断和 foreign 互操作。所有命令都可以在本项目里试验。

> 编译器版本：本项目用 `dev-2026-11` 验证。用 `odin version` 查看你的版本。
> 更完整/最新的选项以 `odin help`、`odin build --help`、
> `odin test --help` 为准。

## 1. 编译器与目录布局

Odin 安装目录通常包含：

```
Odin/
├── odin            编译器可执行文件
├── base/           builtin / intrinsics / runtime（“语言的一部分”）
├── core/           标准库
├── vendor/         维护的 C 库绑定
└── examples/
```

编译器根据自身路径找 `core`/`vendor`；若把 `odin` 复制到别处，或设置了
`ODIN_ROOT`，需要保证路径正确。本项目的 runner 会解析符号链接并打印
Odin 根目录：

```sh
./koans doctor
```

### 集合（collections）

- `core:` 是标准库，例如 `core:fmt`、`core:encoding/json`。
- `vendor:` 是 C 绑定，例如 `vendor:raylib`、`vendor:stb/image`。
- `base:` 是运行时底层，例如 `base:runtime`、`base:intrinsics`。
- 自定义集合：`-collection:name=path`，代码中 `import "name:foo"`。
- 普通相对导入：`import "greeting"` 指向当前包目录下的子目录。

## 2. 常用命令

| 命令 | 作用 |
|---|---|
| `odin build .` | 构建当前目录包 |
| `odin run .` | 构建并运行 |
| `odin check .` | 解析 + 类型检查，不生成产物 |
| `odin test .` | 构建并运行 `@(test)` 过程 |
| `odin doc core:fmt` | 查看包文档 |
| `odin version` | 编译器版本 |
| `odin root` | 打印 core/vendor 所在的根路径 |
| `odin report` | 收集环境信息（提 bug 时用） |
| `odin strip-semicolon .` | 移除不必要的分号（迁移旧代码时有用） |
| `odin bundle android <dir>` | 打包 Android APK/AAB（需要 SDK） |
| `odin build --help` | 查看全部构建选项 |

### 构建相关

```sh
odin build . -out:build/app          # 输出路径（目录需存在）
odin build . -file                   # 把单个文件当完整包（配合 file.odin）
odin run . -file                     # 同上，运行单文件
odin build . -debug                  # 调试信息，ODIN_DEBUG=true
odin build . -o:speed                # 优化（-o:none/minimal/size/speed/aggressive）
odin build . -build-mode:static      # 生成静态库
odin build . -build-mode:dynamic     # 生成动态库
odin build . -build-mode:obj         # 生成对象文件
odin build . -build-mode:test        # 构建可执行 tests
odin build . -vet                    # 额外静态检查（未使用变量/导入等）
odin build . -warnings-as-errors     # 警告视为错误
odin build . -show-timings           # 各编译阶段耗时
odin build . -show-more-timings      # 更细粒度耗时
odin build . -export-dependencies:json \
  -export-dependencies-file:deps.json
```

### 包与可见性

- 一个目录一个包，目录下所有 `.odin` 文件共享 `package` 名。
- 导出名字首字母大写；小写仅包内使用。`@(private)` / `@(private="file")`
  可以显式限制可见性。
- `@(require) import "pkg"` 强制链接/初始化，即使当前文件没有直接引用。
- `@(init)` / `@(fini)` 在 `main` 前后运行；在库初始化时谨慎使用。
- `odin doc .` / `odin doc <dir>` 可查看本地包文档。

## 3. 条件编译

### 编译期常量

常用：`ODIN_OS`、`ODIN_ARCH`、`ODIN_ENDIAN`、`ODIN_DEBUG`、`ODIN_TEST`、
`ODIN_BUILD_MODE`、`ODIN_VERSION`、`ODIN_ROOT`、`ODIN_BUILD_PROJECT_NAME`。
完整列表见官方 Overview 的 “Conditional compilation” 一节。

### `when`

```odin
when ODIN_OS == .Linux {
	// 只在 Linux 参与语义检查和代码生成
} else when ODIN_OS == .Windows {
	// ...
} else {
	// ...
}
```

`when` 的条件必须是编译期常量；未选中的分支不生成代码。

### `#config` 与 `-define`

```odin
MODE :: #config(MODE, "dev")
FEATURE :: #config(FEATURE, false)
```

```sh
odin build . -define:MODE=prod -define:FEATURE=true
```

值支持整数、布尔、字符串。`-define` 对整次编译生效，包括所有导入包。

### 文件后缀与构建标签

- `foo_linux.odin`：只在 Linux 目标编译。
- `foo_windows_amd64.odin`：仅 Windows amd64。
- `#+build linux, darwin` 放文件顶部（package 之前）。
- `#+build !windows` 表达排除。
- `#+test`：只在 `odin test` 时编译。
- `#+ignore`：完全不编译。
- `#+vet`、`#+private`、`#+feature` 等见官方 Directives 文档。

### 编译期文件指令

```odin
ASSET :: #load("asset.txt", string)
MAYBE :: #load("missing.txt", string) or_else "default"
HAS_CONFIG :: #exists("config.ini")
WHERE :: #file
DIR :: #directory
LINE :: #line
PROC :: #procedure
```

## 4. 交叉编译

```sh
odin build . -target:?
odin build . -target:js_wasm32 -out:build/hello.wasm
odin build . -target:windows_amd64 -windows-sdk-root:/path/to/sdk -out:app.exe
odin build . -target:darwin_arm64 -out:app
```

- `-target` 改变 `ODIN_OS`/`ODIN_ARCH`，进而改变文件后缀、构建标签和 ABI。
- 交叉**编译**不等于交叉**链接**：Windows 需要 SDK，某些 Linux 架构需要对应
  链接器/系统库。只依赖 `core` 的程序最容易成功。
- `vendor` 图形/音频库需要目标平台对应的库文件；查看 `vendor/<lib>/lib/`。
- `-windows-sdk-root`、`-linker:lld`、`-extra-linker-flags` 可解决链接问题。

## 5. 测试

```sh
odin test .
odin test . -define:ODIN_TEST_NAMES=package.test_name
odin test tests -all-packages
odin test . -define:ODIN_TEST_JSON_REPORT=report.json
odin test . -define:ODIN_TEST_TRACK_MEMORY=false
odin test . -define:ODIN_TEST_ALWAYS_REPORT_MEMORY=true
odin test . -define:ODIN_TEST_RANDOM_SEED=12345
odin test . -define:ODIN_TEST_LOG_LEVEL=warning
odin test . -define:ODIN_TEST_FANCY=false
```

详见 [`testing.md`](testing.md)。

## 6. 诊断与性能

```sh
odin build . -debug                  # 调试符号
odin build . -sanitize:address       # AddressSanitizer
odin test . -sanitize:thread         # ThreadSanitizer（数据竞争）
odin test . -sanitize:memory         # MemorySanitizer
odin build . -show-timings
odin build . -export-timings:json -export-timings-file:timings.json
odin build . -json-errors            # 机器可读错误（stderr）
odin build . -error-pos-style:unix   # 编辑器友好位置格式
odin check . -vet
```

- `-sanitize` 需要运行时支持；不同平台可用性不同。
- 调试器：`odin build . -debug -out:build/app` 后用 `lldb build/app` 或
  `gdb build/app`；也可以用 `odin run . -debug -- args` 直接带调试符号运行。
- `core:debug/trace` 可以帮助追踪分配/日志；`core:prof/spall` 用于性能剖析。
- `-no-bounds-check` / `-disable-assert` 只用于确定安全的性能场景。
- `-keep-temp-files` 保留中间文件，排查代码生成问题。

## 7. Foreign import 与 vendor 库

```odin
foreign import libc "system:c"
foreign libc {
	puts :: proc(s: cstring) -> c.int ---
}
```

```odin
foreign import lib "adder.o"        // 预编译对象
foreign lib "libfoo.a"              // 静态库
foreign lib "system:SDL3"           // 系统库
foreign lib "shared:foo.a"          // 自定义 collection
```

- 过程声明末尾的 `---` 表示外部实现。
- 默认 C 调用约定；ABI 类型用 `core:c` 的 `c.int`、`c.size_t` 等。
- `@(link_name="name")` 改链接名；`@(default_calling_convention="std")` 等属性
  作用于 foreign 块。
- 预编译库/对象需要与目标平台、架构、CRT 匹配。

## 8. 常见问题

### `odin: command not found`

```sh
export PATH="$HOME/odin:$PATH"
# 或
export ODIN=/path/to/Odin/odin
```

### `Could not find the compiled STB libraries`

```sh
(cd "$ODIN_ROOT/vendor/stb/src" && ./build_stb.sh)
```

### `miniaudio version mismatch`

```sh
(cd "$ODIN_ROOT/vendor/miniaudio/src" && ./build_miniaudio.sh)
```

### 链接器找不到 X11 / OpenGL / ALSA

安装对应开发包。例如 Debian/Ubuntu：

```sh
sudo apt install libx11-dev libgl1-mesa-dev libasound2-dev
```

### 条件编译后符号未定义

检查文件的 OS/arch 后缀、`#+build` 标签，以及 `when` 是否把引用分支裁掉。
用 `odin check . -define:...` 复现目标配置。

### 如何查看某个包到底提供了什么

```sh
odin doc core:strings
odin doc vendor:raylib      # 某些保留/特殊包的 doc 可能不可用，直接读源码
```

## 9. 推荐工作流

1. `odin check .` 快速反馈；
2. `odin test .` 跑单测（带内存检查）；
3. `odin build . -debug` 本地调试；
4. `odin build . -o:speed -show-timings` 看发布构建；
5. CI 里 `odin test . -define:ODIN_TEST_FANCY=false`
   + `-define:ODIN_TEST_FAIL_ON_BAD_MEMORY=true`。
