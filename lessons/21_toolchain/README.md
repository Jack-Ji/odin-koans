# 21 · 工具链与条件编译

## 你将学会

- `odin build` / `run` / `check` / `test` / `doc` / `version`
- `-file`、`-out`、`-debug`、`-o`、`-vet`、`-show-timings`
- 编译期常量 `ODIN_OS` / `ODIN_ARCH` / `ODIN_VERSION` / `ODIN_BUILD_MODE` 等
- `#config` 与 `-define:NAME=VALUE`
- `when`、文件后缀、构建标签 `#+build`
- `#load` / `#exists` / `#file` / `#directory` / `#line` / `#procedure`
- `#+test` 只在测试构建中包含文件

## 对应资料

- [Odin Overview — Conditional compilation](https://odin-lang.org/docs/overview/#conditional-compilation)
- [Odin Documentation — Attributes](https://odin-lang.org/docs/attributes/)
- [Odin Documentation — Directives](https://odin-lang.org/docs/directives/)
- [Odin Documentation — Running Tests](https://odin-lang.org/docs/testing/)
- 本项目的 `docs/toolchain.md`
- `labs/` 下的动手实验

## 核心命令

```sh
odin version                  # 编译器版本
odin check .                  # 只做类型检查，不生成可执行文件
odin build .                  # 编译为可执行文件（默认当前目录名）
odin build . -out:build/app   # 指定输出路径
odin run .                    # 编译后立即运行
odin run hello.odin -file     # 把单个文件当作完整包
odin test .                   # 编译并运行 @(test)
odin doc core:strings         # 查看包文档
odin build . -show-timings    # 显示各阶段耗时
odin build . -vet             # 开启额外静态检查
odin build . -debug           # 调试信息 + ODIN_DEBUG=true
odin build . -o:speed         # 优化级别
odin build . -export-dependencies:json \
  -export-dependencies-file:deps.json
```

更多命令、交叉编译、集合与 foreign import 见 `docs/toolchain.md`。

## 怎么练

```sh
./koans 21
```

## 实验：覆盖 #config

本章 `MODE :: #config(KOAN_MODE, "learn")` 默认是 `"learn"`。试试：

```sh
odin test lessons/21_toolchain -define:KOAN_MODE=prod
```

观察 `test_config_and_when` 如何失败。这正说明：**命令行 define 会改变编译期
常量，源码中的默认值只是默认值**。用 `./koans 21` 会恢复默认构建。

## 提示

- `ODIN_OS` 是枚举，`ODIN_OS_STRING` 是字符串；`when` 里通常用枚举。
- 文件名后缀 `_linux.odin` 与 `#+build linux` 都能实现条件编译；简单场景优先
  用后缀。
- `#config` 的值只能是整数、布尔或字符串。
- `#load` 在编译期读文件并把内容嵌进二进制；文件不存在时可以用 `or_else`。
- `#+test` 文件只在 `odin test` 时参与编译，适合测试夹具和辅助代码。
- `#line` 是当前行号的编译期整数；`#procedure` 是当前过程名。

## 延伸

- 用 `odin build . -target:js_wasm32 -out:build/hello.wasm` 交叉编译一个
  只依赖 core 的 hello world（见 `labs/04_cross_compile`）。
- 用 `odin doc lessons/21_toolchain` 查看本章自己的文档。
- 用 `odin build . -json-errors` 让错误以 JSON 输出到 stderr，便于编辑器/CI 解析。
