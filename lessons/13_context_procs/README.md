# 13 · 过程值、隐式 context 与编译期内省

## 你将学会

- 过程值是普通值：可传递、可存储、可调用
- Odin **没有闭包**，以及如何用显式参数 / `context.user_ptr` 传递状态
- 隐式 `context` 的作用域、copy-on-write 行为
- 覆盖 `context.allocator` / `context.temp_allocator`
- `context.user_index` / `context.user_ptr`
- `#caller_location`、`#procedure` 与 `"contextless"` 调用约定
- `proc "c"` 没有隐式 context，需要显式 `context = runtime.default_context()`

## 对应资料

- [Odin Overview — Implicit context system](https://odin-lang.org/docs/overview/#implicit-context-system)
- [Odin Overview — Allocators](https://odin-lang.org/docs/overview/#allocators)
- [Odin Overview — Procedure type](https://odin-lang.org/docs/overview/#procedure-type)
- [Odin Overview — Directives](https://odin-lang.org/docs/overview/#directives)
- `odin doc base:runtime`

## 隐式 context 的应用背景

假设你在写一个库，需要分配内存或记录日志。C 里常见做法是全局变量、宏或
在每个 API 里传 allocator/logger。Odin 把当前分配器、临时分配器、logger、
用户数据打包进一个隐式的 `context`，由编译器在每次 Odin 调用时隐式传入。

结果是：

- 库函数可以调用 `new`、`make`、`append`，自动使用调用方选择的分配器；
- 测试框架可以在每个测试周围安装 leak-tracking allocator；
- 游戏引擎可以每帧切换 arena，而不必改业务代码；
- 日志可以在不修改库签名的前提下重定向。

代价是：`context` 只在 Odin 调用约定下存在；`proc "c"` 回调需要显式建立
context，或者使用 `"contextless"`。理解这一点是写跨语言边界代码的关键。

## 怎么练

```sh
./koans 13
```

## 提示

- 花括号作用域内给 `context.*` 赋值只影响该作用域及被调用过程；离开后恢复。
- `context.allocator` 用于长期分配；`context.temp_allocator` 用于“一帧”内
  的短命分配，通常用 `free_all(context.temp_allocator)` 整体重置。
- 没有闭包：`proc() { return x }` 不能引用外层局部 `x`。把 `x` 作为参数
  传入，或放进 `context.user_ptr`。
- `#procedure` 生成当前过程的编译期字符串；`#caller_location` 在调用点填入
  文件名、行、列和过程名。
- `"contextless"` 过程不能用 `context`，也不能调用需要 context 的过程。

## 延伸

- 写一个 `with_logger` 作用域模式：内层替换 `context.logger`，退出后恢复。
- 把 `user_ptr` 换成一个小型 state struct，实现有状态的比较函数。
- 比较 `proc "c"` 回调和 `proc "contextless"` 的区别。
