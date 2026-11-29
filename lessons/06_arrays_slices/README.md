# 06 · 数组、切片与动态数组

## 你将学会

- 固定长度数组、`[?]T` 长度推断、指定下标初始化、数组编程
- 数组赋值是值复制，切片是对底层存储的引用
- 切片表达式、nil 切片，以及“切片没有 cap”这一 Odin 特性
- `make`、`copy`、`delete`
- 动态数组 `[dynamic]T` 的 append/reserve/resize/clear/pop/remove
- 固定容量动态数组 `[dynamic; N]T`
- 带下标/范围的复合字面量与编译期常量复合字面量

## 对应资料

- [Odin Overview — Fixed arrays](https://odin-lang.org/docs/overview/#fixed-arrays)
- [Odin Overview — Array programming](https://odin-lang.org/docs/overview/#array-programming)
- [Odin Overview — Slices](https://odin-lang.org/docs/overview/#slices)
- [Odin Overview — Dynamic arrays](https://odin-lang.org/docs/overview/#dynamic-arrays)
- [Odin Overview — Dynamic N fixed capacity dynamic array](https://odin-lang.org/docs/overview/#dynamic-nt-fixed-capacity-dynamic-array)
- `odin doc builtin`

## 怎么练

```sh
./koans 06
```

## 提示

- 切片内部是**指针 + 长度**，没有 capacity；不要带着 Go 的 `cap(slice)` 直觉。
  只有动态数组、map 等拥有可增长存储的类型才有 `cap`。
- `delete` 只释放动态数组/map/用 `make` 分配的切片等拥有所有权的存储；
  用字面量创建的切片不需要也不能这样删除。
- 对切片再切片时，下标相对于当前切片；共享同一块底层字节。
- `for &value in values` 可以修改切片元素；字符串不可这样遍历。

## 延伸

- 用 `[dynamic; 8]int` 实现一个栈：push 时检查 `append` 的返回值。
- 试着把动态数组打印出来，再观察 `resize` 后新增的零值。
