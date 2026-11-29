# 动手实验室

这些实验把 Odin 工具链和 vendor 库从“知道命令”变成“跑过一遍”。每个目录
都有独立的 README 和可编译代码。

```sh
./koans labs          # 列出实验
./koans lab 03        # 打印某个实验的说明
```

## 工具链

| Lab | 主题 |
|---|---|
| `01_first_build` | `build` / `run` / `check` / `-file`、`-show-timings` |
| `02_packages` | 目录包、相对 import、导出/私有、`odin doc` |
| `03_conditional` | `when`、`#config`、`-define`、文件后缀、`#+build` |
| `04_cross_compile` | `-target:`、WASM、交叉编译依赖 |
| `05_foreign` | `foreign import`、C 调用约定、对象/静态库 |

## Vendor 库

| Lab | 主题 |
|---|---|
| `06_stb_image` | 生成/读回 PNG，`image_free` 所有权 |
| `07_miniaudio` | 无设备生成正弦波并编码 WAV |
| `08_raylib` | 窗口、事件循环、渲染；`raylib` 数学 |

## Vendor 依赖

`06` / `07` 需要 Odin 编译器目录下的静态库。缺少时运行：

```sh
(cd "$ODIN_ROOT/vendor/stb/src" && ./build_stb.sh)
(cd "$ODIN_ROOT/vendor/miniaudio/src" && ./build_miniaudio.sh)
```

`$ODIN_ROOT` 是包含 `core/` 与 `vendor/` 的 Odin 安装目录。
