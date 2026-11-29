# 05 · 类型、枚举与 bit_set

## 你将学会

- 定宽整数、符号、范围与 `size_of`
- 类型别名 `Alias :: int` 与 `distinct` 新类型
- 枚举、显式序号、枚举的 `min`/`max` 与迭代
- 枚举数组
- `bit_set` 的并、交、差、对称差、成员判断与 `card`
- `cast` 类型转换、`transmute` 位重解释、数组逐元素转换
- `#no_nil` union 与“必定有值”的建模
- `Maybe(T)` 与 `.?` / `or_else`，以及 `Maybe(^T)` 的无 tag 表示
- 隐式 selector `.Member`、枚举数组范围初始化、`#sparse` 与 `#partial switch`

## 对应资料

- [Odin Overview — Basic types](https://odin-lang.org/docs/overview/#basic-types)
- [Odin Overview — Type alias / Distinct types](https://odin-lang.org/docs/overview/#type-alias)
- [Odin Overview — Type conversion: cast / transmute](https://odin-lang.org/docs/overview/#type-conversion)
- [Odin Documentation — `#no_nil`](https://odin-lang.org/docs/directives/#no_nil)
- [Odin Overview — Enumerations](https://odin-lang.org/docs/overview/#enumerations)
- [Odin Overview — Bit sets](https://odin-lang.org/docs/overview/#bit-sets)
- [Odin Overview — Useful idioms: Maybe(T)](https://odin-lang.org/docs/overview/#maybet)

## 怎么练

```sh
./koans 05
```

## 提示

- `min(T)` / `max(T)` 作用于整个类型；`min(a, b)` 作用于两个值，两者长得像但语义不同。
- `u8(big)` 会发生截断，不会因为值超出范围而自动 panic。定宽整数的溢出行为需要你有意识地处理。
- 枚举成员可以带显式值（例如 HTTP 状态码）；迭代枚举时第二个值是序号（序号不一定是成员的值，见 `Status`）。
- `distinct` 类型能防止把“用户 ID”和“订单 ID”混用，这是一种零成本的安全措施。

## 延伸

- 给 `Permission` 增加 `Admin`，观察 `card` 和集合运算如何变化。
- 尝试声明 `Maybe(Permission)`，并把集合放进 `Maybe`。
