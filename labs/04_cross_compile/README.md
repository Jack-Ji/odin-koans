# Lab 04 · 交叉编译

## 实验

```sh
cd labs/04_cross_compile
mkdir -p build

# 原生 Linux x86-64
odin build . -out:build/hello-linux-amd64
./build/hello-linux-amd64

# WebAssembly（不链接主机 CRT）
odin build . -target:js_wasm32 -out:build/hello.wasm
file build/hello.wasm
```

查看当前编译器支持的全部目标：

```sh
odin build . -target:?
```

## 观察

- `-target:<os>_<arch>` 会改变 `ODIN_OS`、`ODIN_ARCH`、文件后缀选择和构建
  标签。WASM 产物里打印的是 `js/wasm32`。
- 交叉编译**能否链接**取决于本机工具链。例如 Windows 目标需要 Windows SDK
  和 `-windows-sdk-root`；部分 Linux 架构需要对应链接器。
- 只依赖 `core` 的程序通常可以直接交叉编译；`vendor` 图形/音频库还需要
  目标平台对应的静态库/系统依赖。

> 本实验只对 `js_wasm32` 做实际构建验证；其它目标请先查
> `odin build --help` 中 `-target`、`-windows-sdk-root`、`-linker` 的说明。

## 练习

1. 在程序里打印 `ODIN_ENDIAN_STRING`，比较 x86 与 wasm 的输出。
2. 用 `-target:js_wasm32` 构建后，把 `.wasm` 放进一个最小 HTML 页面运行。
3. 用 `-show-timings` 比较原生与 wasm 的编译阶段耗时。
