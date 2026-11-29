# 32 · Attributes 与 Directives：编译器表面

## 你将学会

- `@(init)`、`@(static)`、`@(rodata)`、`@(align=N)`
- `@(deferred_none/in/out/in_out)` 的作用域清理
- `#any_int`、`#caller_location`、`#caller_expression`
- `#optional_ok`、`#optional_allocator_error`
- `#config`、`#defined`、`#assert`、`#file`、`#line`、`#procedure`
- `#branch_location`、`#type`
- `#packed`、`#align`、`#raw_union`、`#sparse`、`#partial switch`

## 对应资料

- [Odin Documentation — Attributes](https://odin-lang.org/docs/attributes/)
- [Odin Documentation — Directives](https://odin-lang.org/docs/directives/)
- `$ODIN_ROOT/base/runtime/core.odin`（`Source_Code_Location`）
- 第 9 章（结构体布局、标签）、第 21 章（条件编译）

## 应用背景

Attributes（`@(...)`）和 directives（`#...`）是 Odin 暴露给程序员的编译期
控制面。它们不是宏系统，但覆盖了大量实际需求：

- **生命周期**：`@(deferred_out)` 让“获取资源 → 作用域结束自动释放”成为
  语言级模式，比手写 `defer` 更难漏掉；
- **调用点信息**：`#caller_location` / `#caller_expression` 是测试框架、
  日志、断言库的基础；
- **ABI 与布局**：`#packed`、`#align`、`#raw_union` 用于二进制协议和 C 绑定；
- **编译期配置**：`#config`、`#defined`、`#assert` 让同一份代码适配平台、
  调试/发布构建和实验特性；
- **数据布局**：`#sparse` 让离散枚举值也能安全地做数组索引。

这些特性用错时，错误通常发生在编译期或 ABI 边界；理解它们比记住语法更
重要。

## 怎么练

```sh
./koans 32
```

## 提示

- `@(init)` 过程必须是 `proc "contextless" ()`；它在 `main` 之前运行。
- `@(static)` 局部变量只初始化一次，跨调用保留值。
- `@(rodata)` 变量放只读段，写入会崩溃；适合常量表。
- `@(align=N)` 可作用于变量、结构体或 union；N 必须是 2 的幂。
- `@(deferred_out=f)` 的 `f` 接收返回值（按值）；`deferred_in` 接收实参；
  `deferred_none` 不接收参数。延迟调用发生在**调用者作用域**结束处。
- 延迟属性适合锁、临时 allocator、性能计时，但不要依赖它与 `defer`
  的相对顺序；显式 `defer` 更易读。
- `#any_int` 只影响调用点的隐式转换，不会让过程变成泛型。
- `#caller_location` 是默认参数，类型为 `runtime.Source_Code_Location`。
- `#caller_expression(x)` 展开为实参的源码文本（字符串）。
- `#optional_ok` 允许省略 `(value, ok)` 的 `ok`；`#optional_allocator_error`
  允许省略 allocator 错误。被省略的错误仍会发生，不能当作“不会失败”。
- `#config` 的值只能是整数、布尔或字符串；命令行 `-define` 优先。
- `#defined(X)` 是编译期布尔；`#assert` 失败会中止编译。
- `#procedure` 只给出过程名，不含包名；`#file` 是源文件路径。
- `#branch_location` 返回最近分支/代码块的源码位置，常用于 `defer` 记录。
- `#packed` 去掉填充，但字段访问可能变慢或需要非对齐加载。
- `#raw_union` 的字段共享起始地址；union 的 active field 由赋值决定。
- `#sparse[Key]T` 的索引是枚举值，不是枚举序号；不要假设连续。
- `#partial switch` 只要求列出的 case，其余走 `case:` 或跳过。

## 延伸

- 用 `@(deferred_out)` 包装一个计时器，自动记录函数耗时。
- 用 `#caller_location` 写一个带文件名/行号的 `check` 宏式过程。
- 用 `#config` + `#defined` 实现可开关的调试日志。
- 比较 `#packed` 与普通结构体在 `size_of`、`align_of` 和字段偏移上的差异。
- 阅读 `core:testing` 的 `expect_value` 签名，理解 `#caller_expression`
  如何生成失败信息中的表达式文本。
