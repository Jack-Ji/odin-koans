# 03 · 控制流

## 你将学会

- `if` / `else if` / `else` 与初始化语句
- Odin 唯一的循环语句 `for`：C 风格、while 风格、无限循环、范围循环
- `#reverse` 与 `#unroll` 编译期循环指令
- `switch`：表达式、范围、无表达式、`fallthrough`
- `defer` 的执行时机、LIFO 顺序与作用域
- 标签、`break`、`continue`，以及自定义 `(value, index, ok)` 迭代器

## 对应资料

- [Odin Overview — Control flow statements](https://odin-lang.org/docs/overview/#control-flow-statements)
- [Odin Overview — for statement](https://odin-lang.org/docs/overview/#for-statement)
- [Odin Overview — switch statement](https://odin-lang.org/docs/overview/#switch-statement)
- [Odin Overview — defer statement](https://odin-lang.org/docs/overview/#defer-statement)

## 怎么练

```sh
./koans 03
```

## 提示

- Odin 的 `defer` **不是** Go 的 defer：它推迟的是一条语句，语句中的表达式在
  作用域退出、真正执行时才求值。所以 `defer append(&log, x)` 记录的是 `x`
  的最终值，而不是注册 defer 时的值。
- 编译期还禁止在 `defer` 中给命名返回值赋值；`defer` 里的赋值不会影响已经
  确定的返回值。这个错误会由编译器直接指出。
- `#unroll` 只能用于编译期已知的常量范围。
- `for x in some_procedure()` 的最后一个返回值必须是 `bool`。

## 延伸

- 写一个带标签的三层循环，用 `break outer` 一次跳出。
- 用 `./koans check` 或 `odin check lessons/03_control_flow` 单独检查类型错误。
