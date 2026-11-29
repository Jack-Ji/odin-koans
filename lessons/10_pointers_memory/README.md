# 10 · 指针、内存与 Allocator

## 你将学会

- `^T` 指针、`&` 取地址、`p^` 解引用、nil 指针
- 结构体指针的自动字段解引用
- `new` / `new_clone` / `free`
- 数组元素指针、数组指针与不支持指针算术的 `^T`
- 多指针 `[^]T` 与 `raw_data`
- `rawptr` / `uintptr` 转换与底层地址运算
- `core:mem`：`alloc` / `free` / `copy` / `zero`
- Arena 分配器与 `mem.Tracking_Allocator`
- Odin 手动内存管理的应用背景

## 对应资料

- [Odin Overview — Pointers](https://odin-lang.org/docs/overview/#pointers)
- [Odin Overview — `raw_data`](https://odin-lang.org/docs/overview/#raw_data-procedure)
- [Odin Overview — Multi-pointers](https://odin-lang.org/docs/overview/#multi-pointers)
- [Odin Overview — Allocators](https://odin-lang.org/docs/overview/#allocators)
- [Odin Overview — Tracking allocator](https://odin-lang.org/docs/overview/#tracking-allocator)
- `odin doc core:mem`

## 为什么 Odin 要手动管理内存

Odin 面向游戏、工具、图形、音频等需要可预测延迟的场景。自动 GC 会带来
不可控的停顿；隐式分配会让性能热点变得难以解释。Odin 的选择是：

- 默认零初始化，避免未初始化内存；
- 所有需要堆分配的操作都显式经过 allocator；
- `context.allocator` 和 `context.temp_allocator` 让库可以在不修改 API 的
  前提下使用调用方选择的分配策略；
- `core:mem` 提供 arena、tracking、virtual 等可组合的分配器。

这也是为什么 `make`、`append`、`strings.clone`、`json.marshal` 等都可能
分配，而释放责任在调用者手里。

## 怎么练

```sh
./koans 10
```

## 提示

- 用哪个 allocator 分配，就必须用哪个 allocator 释放。`free` 的第二个参数
  可以显式指定分配器。
- `new` 在 `context.allocator` 上分配；`new(int, my_allocator)` 可以换分配器。
- Arena 不能单独释放某一次分配，只能整体重置；它适合生命周期一致的临时数据。
- `mem.Tracking_Allocator` 是排查泄漏的好工具，也是 `odin test` 默认启用的机制。
- `[^]T` 不能解引用；`x[i]` 返回 T，`x[i:n]` 返回切片。

## 延伸

- 用 Arena 给一个树的节点分配内存，最后一次性释放。
- 故意省掉一次 `free`，看 `./koans 10` 如何报告内存泄漏。
- 用 `tracking_allocator_destroy` 前后的 `allocation_map` 观察泄漏。
