# 02 · 变量、常量与作用域

## 你将学会

- 变量声明 `x: T`、短声明 `x := v`、多重赋值与 `_` 丢弃
- 复合赋值运算符
- 零值语义（Odin 默认清零）
- 编译期常量、无类型常量与 `#assert`
- 花括号作用域、变量遮蔽、`if` 初始化语句的作用域
- 类型推断、显式转换与 `auto_cast`
- 编译期 `when` 与 `#config`

## 对应资料

- [Odin Overview — Variable declarations](https://odin-lang.org/docs/overview/#variable-declarations)
- [Odin Overview — Constant declarations](https://odin-lang.org/docs/overview/#constant-declarations)
- [Odin Overview — Type conversion](https://odin-lang.org/docs/overview/#type-conversion)
- [Odin Overview — Conditional compilation](https://odin-lang.org/docs/overview/#conditional-compilation)

## 怎么练

```sh
./koans 02
```

本章的 `test_when_is_compile_time` 使用了 `#config(KOAN_PICK, 2)`。
试着不改代码，用命令行覆盖它：

```sh
odin test lessons/02_variables -define:KOAN_PICK=1
```

观察不同的输出。`when` 分支在编译期被选中，不会把未选中的分支编进程序。

## 提示

- 同一条声明语句中不能重复声明已经存在的变量；`:=` 至少要在当前作用域引入一个新名字。
- 无类型常量是“灵活”的，但两个有类型值之间的赋值总是需要显式转换。
- `auto_cast` 方便但危险；等到需要时再用。

## 延伸

- 用 `odin doc builtin` 查看内建常量 `true`、`false`、`nil`、`---`。
- 用 `odin build ... -debug` 编译，再比较普通构建与 debug 构建的区别。
