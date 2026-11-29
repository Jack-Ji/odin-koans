# Lab 08 · `vendor:raylib` 窗口

## 实验

```sh
cd labs/08_raylib
odin run .
```

会打开一个 800x450 的窗口，显示文字；按 ESC 或关闭窗口退出。

> raylib 需要图形环境（X11/Wayland/OpenGL）。无显示器的服务器上仍可用
> `odin build` 验证编译/链接，但运行窗口会失败。

## 观察

- raylib 把窗口、输入、渲染打包成非常直接的 API；`InitWindow` 与
  `CloseWindow` 必须成对。
- 游戏循环是手动的 `for !WindowShouldClose()`；没有隐藏事件循环。
- `vendor:raylib` 还包含 `raymath`（纯 Odin 向量/矩阵数学）和 `raygui`
  （即时 GUI），数学部分可以不开窗口使用（见第 33 章）。
- 目标平台需要对应的图形系统依赖；交叉编译时还需要目标平台的 raylib 库。

## 练习

1. 画一个随时间移动的矩形（用 `GetFrameTime()`）。
2. 读取键盘输入，用方向键移动一个圆。
3. 用 `LoadTexture` 显示第 06 个实验生成的 PNG。
4. 读 `vendor/raylib/raymath.odin`，改用向量运算而不是手写坐标。
