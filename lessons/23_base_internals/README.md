# 23 · `base` 库：builtin、intrinsics、runtime

## 你将学会

- `base:builtin` 中的编译器内建过程：`len`、`size_of`、`type_of`、`clamp`、`expand_values` 等
- `base:intrinsics`：位操作、检查算术、原始内存、类型内省
- `base:runtime`：默认 context、allocator、logger、类型信息、源码位置
- 为什么 `base` 是“语言的一部分”，而不是普通第三方库

## 对应资料

- `$ODIN_ROOT/base/builtin/builtin.odin`（保留包名，`odin doc` 不适用）
- `$ODIN_ROOT/base/intrinsics/intrinsics.odin`（底层原语的声明与文档注释）
- `$ODIN_ROOT/base/runtime/`（Context、Allocator、入口、RTTI 等）
- [Odin Overview — Built-in procedures](https://odin-lang.org/docs/overview/#built-in-procedures)
- [Odin Overview — Intrinsics](https://odin-lang.org/docs/overview/#intrinsics)
- [Odin Overview — Implicit context system](https://odin-lang.org/docs/overview/#implicit-context-system)

## 应用背景：三层底座

1. **builtin**：编译器直接理解的“语言表面”。`len`、`cap`、`size_of`、
   `type_of`、`raw_data`、`soa_zip` 等甚至没有普通函数体；它们参与类型检查
   和代码生成。你不需要 `import`，但必须知道它们的语义。
2. **intrinsics**：暴露给库作者的底层原语。`core:mem`、`core:sync`、
   `core:simd`、`core:math` 都在其上构建。例如 `sync.atomic_add` 就是
   `intrinsics.atomic_add` 的薄包装；位操作会直接变成 CPU 指令。
3. **runtime**：所有 Odin 程序默认链接的运行时。它提供入口、默认 context、
   allocator、logger、RTTI、栈/异常处理等。`base:runtime` 的 API 变动谨慎，
   因为每个程序都依赖它。

理解这三层之后，很多“魔法”会变得可解释：为什么 `context.allocator` 能被
库函数自动使用？为什么 `odin test` 可以给每个测试安装 tracking allocator？
为什么 `type_info_of` 能拿到字段标签？答案都在这里。

## 怎么练

```sh
./koans 23
```

## 提示

- `size_of` / `align_of` / `offset_of` 是编译期常量，可用于 `#assert` 和数组长度。
- `type_of(x)` 返回类型（可用于比较），`typeid_of(T)` 返回运行时类型 ID。
- `count_ones` 等位操作的返回类型与输入相同；`byte_swap` 用于大小端转换。
- `overflow_add` 返回 `(结果, 是否溢出)`；普通 `+` 在整数上可能回绕。
- `mem_copy` / `mem_zero` 以字节为单位，不做边界检查。
- `runtime.default_context()` 返回一个完整的默认 context；正常代码直接用
  隐式 `context` 即可。
- `runtime.Allocator_Error` 的 `.None` 可以和 `nil` 比较。

## 延伸

- 阅读 `base/intrinsics/intrinsics.odin` 的声明列表，找出你已经在 `core` 中
  用过的包装（例如 `sync.atomic_add`、`slice.sort`）。
- 用 `intrinsics.overflow_mul` 写一个安全的乘法，并在溢出时返回错误。
- 用 `#assert(align_of(T) <= ...)` 给一个 SIMD 数据结构加约束。
