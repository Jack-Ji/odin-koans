# 22 · 数据导向 Odin（进阶）

## 你将学会

- `bit_field`：把字段打包进整数
- `#soa`：Structure of Arrays，以及 `soa_zip` / `soa_unzip`
- `matrix`：矩阵字面量、乘法、转置、Hadamard 积、flatten
- `#simd[N]T` 与 `core:simd`：逐 lane 运算、掩码、选择
- 内建复数与四元数
- 数据导向设计的内存布局背景

## 对应资料

- [Odin Overview — SOA data types](https://odin-lang.org/docs/overview/#soa-data-types)
- [Odin Overview — Matrix type](https://odin-lang.org/docs/overview/#matrix-type)
- [Odin Overview — SIMD vector types](https://odin-lang.org/docs/overview/#simd-vector-types)
- [Odin Overview — Complex numbers and quaternions](https://odin-lang.org/docs/overview/#complex-numbers-and-quaternions)
- `odin doc core:simd`
- `odin doc core:math/linalg`

## 应用背景

Odin 的卖点是“数据导向”：数据结构按**访问模式**设计，而不是按面向对象
的直觉设计。

- 物理系统只更新位置时，`#soa[]Vec3` 让 `pos.x` 连续存储，缓存命中率高；
- SIMD 让一次指令处理 4/8/16 个 lane，矩阵库因此能高效；矩阵默认列主序
  也是为了匹配 SIMD 寄存器；
- `bit_field` 让协议头或标志位不留填充；
- `soa_zip` 让你不复制数据就能把多个独立数组合成一个逻辑视图。

这些特性不是“炫技”，而是让编译器生成接近手写 C/汇编的代码。

## 怎么练

```sh
./koans 22
```

## 提示

- bit_field 的字段宽度必须能表示新值；编译期常量越界会编译失败，运行时
  值会被截断。
- `#soa` 的两种访问方式 `array[i].field` 与 `array.field[i]` 指向同一字节。
- 矩阵字面量按行写，但内部默认列主序；`matrix_flatten` 返回列主序数组。
- SIMD lane 不能直接下标访问；用 `simd.extract` / `replace` / `to_array`。
- 标量赋给 SIMD 向量会广播到所有 lane。
- `3 + 4i` 是 untyped complex，默认类型是 complex128；需要 f32 时显式标注。
- 四元数内存布局是 xyzw，实部 `w` 在最后。

## 延伸

- 比较 `[N]Vec3` 与 `#soa[N]Vec3` 遍历 `.x` 时的缓存行为。
- 用 `core:math/linalg` 的 `determinant` / `inverse` 处理 2x2、3x3 矩阵。
- 用 SIMD 写一个 4 lane 的点积和归一化。
