# 07 · Map

## 你将学会

- `make(map[K]V)`、插入、读取、删除、`in` / `not_in`
- “逗号 ok” 惯用法与读取缺失键的零值行为
- map 字面量与 `#+feature dynamic-literals`
- 遍历 map（顺序未定义）、按引用修改值
- map 值类型为结构体时的修改方式
- `len` / `cap` / `clear` / `reserve` / `shrink`
- `or_else` 与用 map 当集合

## 对应资料

- [Odin Overview — Maps](https://odin-lang.org/docs/overview/#maps)
- [Odin Overview — or_else expression](https://odin-lang.org/docs/overview/#or_else-expression)
- `odin doc builtin`

## 怎么练

```sh
./koans 07
```

## 提示

- map 的迭代顺序没有保证。测试只依赖总和或集合，不依赖顺序。
- 不能写 `m["k"].field = v`。要么整体写回，要么用 `p, ok := &m["k"]`。
- map 字面量会使用当前上下文分配器，因此需要 `#+feature dynamic-literals`，
  并且用 `defer delete(m)` 释放。
- nil map 可以读、可以查询、可以遍历；写入 nil map 则会 panic。
- `or_else` 的右侧只在缺少键时求值。

## 延伸

- 统计一段文本中每个单词出现的次数；输出时先按次数排序。
- 用 `map[string]bool` 实现集合，并比较与 `bit_set` 的适用场景。
