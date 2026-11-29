# 08 · 字符串、rune 与 UTF-8

## 你将学会

- Odin `string` 的本质：UTF-8 字节序列 + 长度
- 字节索引、rune 解码、`len` 与 `utf8.rune_count` 的区别
- 按 rune 迭代字符串时得到的字节下标
- 字符串切片与 UTF-8 边界
- `[]u8` / `[]rune` / `cstring` / `string16` 之间的转换与所有权
- 转义字符串、原始字符串和多行字符串

## 对应资料

- [Odin Overview — Strings](https://odin-lang.org/docs/overview/#string-type)
- [Odin Overview — String type conversions](https://odin-lang.org/docs/overview/#string-type-conversions)
- [Odin Overview — cstring](https://odin-lang.org/docs/overview/#cstring-type)
- [Odin Overview — string16](https://odin-lang.org/docs/overview/#string16-and-cstring16-types)
- `odin doc core:unicode/utf8`
- `odin doc core:strings`

## 怎么练

```sh
./koans 08
```

## 提示

- `text[i]` 得到的是 `u8`，永远只访问一个字节。
- `for r, byte_index in text` 的第二个值是**字节下标**；对 ASCII 文本它恰好
  等于字符序号，对中文和 emoji 就不等于了。
- 字符串切片按字节进行；切在码点中间不会自动报错，只会得到无效 UTF-8。
  用 `utf8.valid_string` 检查。
- `transmute([]u8)text` 是零拷贝别名；`utf8.string_to_runes` 会分配，需要
  `delete`。
- `cstring` 是给 C 的零结尾字符串；`len(cstring)` 需要扫描到 NUL，是 O(n)。
- `string16` 的 `len` 是 u16 码元数量；emoji 通常占两个码元。

## 延伸

- 写一个函数，统计字符串中 ASCII、非 ASCII 和 emoji 各有多少个 rune。
- 比较 `for r in text` 与 `for i in 0..<len(text)` 的遍历次数。
