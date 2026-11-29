# Lab 03 · `when`、`#config` 与构建标签

## 实验

```sh
cd labs/03_conditional

odin run .
odin run . -define:MODE=prod
odin run . -define:MODE=prod -define:BONUS=true
odin run . -debug
```

比较输出中的 `mode`、`bonus`、`debug`，以及 “release checks” 行。

## 观察

- `#config(MODE, "dev")` 是编译期常量；`-define:MODE=prod` 覆盖默认值。
- `when` 的未选分支不会进行语义检查，也不会进入二进制。
- `platform_linux.odin` 的文件名后缀只在 Linux 编译；`platform_other.odin`
  的 `#+build !linux` 处理其他平台。两者之一提供 `PLATFORM`。
- `-debug` 定义 `ODIN_DEBUG=true`，可用来包裹调试代码：

  ```odin
  when ODIN_DEBUG {
      fmt.println("debug build")
  }
  ```

## 练习

1. 增加 `#config(LEVEL, 1)`，用 `when LEVEL >= 2` 打开一条额外日志。
2. 新建 `feature_x.odin`，用 `#+build linux, darwin` 只在 POSIX 桌面平台编译。
3. 把 `#+build !linux` 文件的常量值与 Linux 文件互换，观察条件编译结果。

## 提示

- `-define` 只支持整数、布尔、字符串三种文本值。
- 文件后缀和 `#+build` 都依赖目标平台，不是宿主平台；交叉编译时尤其要区分。
