# Lab 01 · 第一次 build / run / check

## 实验

```sh
cd labs/01_first_build

# 1. 直接编译并运行当前目录包
odin run .

# 2. 编译成可执行文件，再手动运行
odin build . -out:build/hellope
./build/hellope

# 3. 只做类型检查，不产出可执行文件
odin check .

# 4. 把单个文件当作完整包
odin run hellope.odin -file
```

## 观察

- `odin run .` 会把可执行文件放在临时位置并执行；`-keep-executable` 可以保留。
- 包是**目录**，不是单个文件；同一目录下所有 `.odin` 文件共享 package 名。
- `-file` 会忽略同目录其他文件，把该文件当成独立包。
- `odin check` 不链接、不运行，适合编辑器/CI 快速反馈。

## 练习

1. 把输出改成你的名字，重新 `odin run .`。
2. 加上 `-show-timings`，观察 parse/check/codegen/link 各阶段耗时。
3. 用 `-o:speed` 编译，比较可执行文件大小与运行速度。
