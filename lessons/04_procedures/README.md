# 04 · 过程（函数）

## 你将学会

- 普通过程、多返回值、命名返回值、裸 `return`
- 默认参数、命名参数、可变参数与 `..slice` 展开
- 过程类型与过程值（Odin 没有隐式函数重载）
- 显式重载组（procedure group）
- selector call 表达式 `x->f(args)`（等价于 `x.f(x, args)`）
- 调用约定 `"odin"` / `"contextless"` 与 `#force_inline`
- 递归

## 对应资料

- [Odin Overview — Procedures](https://odin-lang.org/docs/overview/#procedures)
- [Odin Overview — Multiple results](https://odin-lang.org/docs/overview/#multiple-results)
- [Odin Overview — Named results](https://odin-lang.org/docs/overview/#named-results)
- [Odin Overview — Default values](https://odin-lang.org/docs/overview/#default-values)
- [Odin Overview — Explicit procedure overloading](https://odin-lang.org/docs/overview/#explicit-procedure-overloading)
- [Odin Overview — Calling conventions](https://odin-lang.org/docs/overview/#calling-conventions)
- [Odin Overview — `->` selector call expressions](https://odin-lang.org/docs/overview/#-operator-selector-call-expressions)

## 怎么练

```sh
./koans 04
```

## 提示

- 命名返回值会让函数体顶部的变量自动存在；裸 `return` 返回它们。
- 命名参数和位置参数可以混用，但一旦使用命名参数，后面只能继续使用命名参数。
- 可变参数的底层是切片；把切片传进去要写 `f(..values)`。
- 重载组只是把多个过程放进同一个名字，编译器根据参数类型选择，而不是像
  C++ 那样隐式生成重载。

## 延伸

- 自己写一个 `average(values: ..f64) -> f64`，再在示例中处理空输入。
- 用 `odin doc lessons/04_procedures` 看看 `odin doc` 是否能读取你自己写的包。
