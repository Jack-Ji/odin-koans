# 01 · 表达式、字面量与基础类型

## 你将学会

- 十进制、二进制、八进制、十六进制和带下划线的数字字面量
- 算术、比较、布尔、按位与移位运算符，以及 `%` 与 `%%` 的区别
- `&&` / `||` 的短路求值
- `f32` / `f64` 与浮点精度
- UTF-8 字符串的字节长度与 rune 数量
- 三元表达式和 `type_of`
- 内建过程 `min` / `max` / `clamp` / `abs` 的类型重载

## 对应资料

- [Odin Overview — Literals](https://odin-lang.org/docs/overview/#literals)
- [Odin Overview — Operators](https://odin-lang.org/docs/overview/#operators)
- [Odin Overview — Basic types](https://odin-lang.org/docs/overview/#basic-types)
- [Odin Overview — Built-in procedures](https://odin-lang.org/docs/overview/#built-in-procedures)
- `odin doc core:unicode/utf8`

## 怎么练

1. 在 `expressions_test.odin` 中查找 `FILL_ME_IN` 标记。
2. 把标记行里的占位值（通常是 `0`、空字符串或错误的分支）改成正确值。
3. 在项目根目录运行：

   ```sh
   ./koans 01
   ```

   或者直接运行这一章：

   ```sh
   odin test lessons/01_expressions
   ```

4. 全绿后，用 `./koans next` 进入下一章。

> 一轮公案的节奏：**红 → 绿 → 反思**。让测试失败，改到通过，然后问自己
> “编译器刚才想教我什么？”

## 提示

- `len(s)` 返回 UTF-8 **字节**数；`utf8.rune_count(s)` 返回码点数。
- 浮点数不要用 `==` 做精确比较；先看 `abs(a - b) < epsilon`。
- 对负数，`-7 % 2` 与 `-7 %% 2` 的结果不同。先手算，再运行。

## 延伸

- 用 `odin doc builtin` 查看内建过程，例如 `abs`、`min`、`max`、`clamp`。
- 试试 `0b1010` 和 `0xA` 是否表示同一个值。
