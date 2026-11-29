# 09 · 结构体与 union

## 你将学会

- 结构体声明、字面量、零值、值复制与比较
- 嵌套结构体与 `using` 字段提升
- `using` 语句、子类型多态与 `#subtype` 字段
- 内存布局：对齐填充、`#packed`、`size_of` / `offset_of`
- 结构体标签与 `core:reflect` 读取标签
- 带标签 union、类型断言、类型 switch、`#partial switch`

## 对应资料

- [Odin Overview — Structs](https://odin-lang.org/docs/overview/#structs)
- [Odin Overview — Struct directives](https://odin-lang.org/docs/overview/#struct-directives)
- [Odin Overview — Struct field tags](https://odin-lang.org/docs/overview/#struct-field-tags)
- [Odin Overview — Unions](https://odin-lang.org/docs/overview/#unions)
- [Odin Overview — using statement / subtype polymorphism](https://odin-lang.org/docs/overview/#using-statement)
- [Odin Documentation — `#subtype`](https://odin-lang.org/docs/directives/#subtype)
- `odin doc core:reflect`

## 怎么练

```sh
./koans 09
```

## 提示

- 普通结构体按最大字段对齐。一个 `u8` + `u32` 的结构体通常是 8 字节，而不是 5 字节。
- `#packed` 可以消除填充，但可能导致未对齐访问，在部分平台有性能或正确性代价。
- `using` 让内层字段可被直接访问；它不会改变内存布局，只是提供语法提升。
- union 的零值是 `nil`；`v.(T)` 类型不符会 panic，`v.(T)` 的逗号 ok 形式不会。
- 类型 switch 的 `case:` 分支对应 union 为 nil 的情况。

## 延伸

- 用 `reflect.struct_fields_zipped` 写一个通用字段打印器。
- 设计一个 `Shape` union，支持圆和矩形，并写面积计算函数。
- 给结构体加上 `json:"..."` 标签，为下一章的编码练习做准备。
