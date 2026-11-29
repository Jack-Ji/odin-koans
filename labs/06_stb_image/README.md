# Lab 06 · `vendor:stb/image`

## 准备

`vendor:stb/image` 需要编译器目录下的 STB 静态库。如果第一章实验未构建：

```sh
(cd "$ODIN_ROOT/vendor/stb/src" && ./build_stb.sh)
```

`ODIN_ROOT` 是 Odin 安装目录（包含 `core/` 和 `vendor/` 的那一层）。

## 实验

```sh
cd labs/06_stb_image
odin run .
```

它会生成 `stb_demo.png`（64x64 渐变），再读回并打印尺寸与第一个像素。

## 观察

- `stbi.write_png` / `stbi.load` 使用 `cstring` 文件名和 C 调用约定。
- `stbi.load` 返回的像素内存由 C 库管理，必须 `stbi.image_free`。
- 这条路径不经过 Odin 的 tracking allocator；测试框架看不到这类泄漏。
- `desired_channels` 可以强制 RGBA（4），即使源文件是 RGB。

## 练习

1. 改输出为 256x256，并画一个圆形/棋盘格。
2. 用 `stbi.write_png_to_func` 把 PNG 写到内存，再 `load_from_memory` 读回。
3. 查看 `vendor/stb/image/stb_image_resize2.odin`，实现缩略图生成。
