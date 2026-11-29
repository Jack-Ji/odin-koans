# 11 · 泛型、`any` 与反射

## 你将学会

- 隐式参数多态：`$T` 与类型推断
- 显式 `typeid` 参数：`zero_of :: proc($T: typeid) -> T`
- 泛型结构体 `Pair($A, $B)`
- `where` 子句、`intrinsics.type_is_*` 约束与类型等价约束
- 类型特化：`$S/[]$E`
- 编译期常量参数 `$N`
- `any` / `typeid` / 类型擦除与类型 switch
- `type_info_of` 读取大小与对齐

## 对应资料

- [Odin Overview — Parametric polymorphism](https://odin-lang.org/docs/overview/#parametric-polymorphism)
- [Odin Overview — Implicit parametric polymorphism](https://odin-lang.org/docs/overview/#implicit-parametric-polymorphism)
- [Odin Overview — where clauses](https://odin-lang.org/docs/overview/#where-clauses)
- [Odin Overview — typeid type](https://odin-lang.org/docs/overview/#typeid-type)
- [Odin Overview — any type](https://odin-lang.org/docs/overview/#any-type)
- `odin doc base:intrinsics`
- `odin doc core:reflect`

## 为什么 Odin 的泛型值得学

Odin 的泛型在**编译期**实例化，没有虚表或装箱开销。`slice.sort`、
`slice.map`、`map[K]V`、`json.marshal`、`fmt.printf` 都依赖它。容器库和
数据导向代码大量使用 `$T/[]$E` 这种特化约束，以同时获得类型安全和
零成本抽象。

`any` 则走另一条路：类型擦除，适合日志、JSON、插件边界等“运行时才
知道类型”的场景，代价是类型断言和间接访问。理解两者差异是写出高性能
Odin 代码的关键。

## 怎么练

```sh
./koans 11
```

## 提示

- `$T` 是编译期参数，不是运行时变量；每次不同类型调用会生成不同特化。
- `where` 子句只在实例化时检查；不满足约束的类型会导致编译错误，而不是
  运行时错误。
- `$S/[]$E` 表示 S 是“元素为 E 的切片”；它同时约束容器和元素。
- `any` 存的是数据指针和 typeid；传值给 `any` 会复制值。要修改原值，
  传指针并在断言后解引用。
- `type_info_of(T).size` / `.align` 可用于对齐敏感的布局代码。

## 延伸

- 写一个泛型 `map_slice(values, f)`，把 `[]T` 映射为 `[]U`。
- 给 `Pair` 增加 `swap` 过程，比较泛型结构体的字段访问。
- 用 `#assert` 在泛型过程内检查 `size_of(T) == 8` 之类的条件。
