# 34 · `core:math/big`：任意精度整数

## 你将学会

- `big.Int` 的零值、`set` / `atoi` / `itoa` 与比较
- `add` / `sub` / `mul` / `divmod` 的 dest 语义
- 阶乘、幂、平方根、组合数
- GCD/LCM 与按位运算
- 2..=64 进制输入输出与 raw 缓冲区
- 分配器所有权、`big.destroy` 与错误枚举
- 用已有语法（循环、字符串、错误处理）组织大数算法

## 对应资料

- `odin doc core:math/big`
- `$ODIN_ROOT/core/math/big/public.odin`
- `$ODIN_ROOT/core/math/big/radix.odin`
- `$ODIN_ROOT/examples/demo/demo.odin`（`arbitrary_precision_mathematics` 段）
- [GNU MP 手册 — Integer Functions](https://gmplib.org/manual/Integer-Functions)

## 应用背景

定宽整数会在溢出时回绕或触发检查；密码学、组合数学、大数财务计算、
编译期常量求值等场景需要任意精度整数。`core:math/big` 用动态 `DIGIT`
数组表示符号和幅值，支持加减乘除、模运算、GCD/LCM、素性测试、
进制转换和字节打包。

它的 API 风格与普通 Odin 算术不同：

```odin
sum: big.Int
big.add(&sum, &a, &b)   // sum = a + b，返回值是错误
defer big.destroy(&sum)
```

`dest` 必须由调用者提供；函数可能为它分配/扩容内部数组。`big.Int` 的零值
可直接使用，`big.destroy` 可重复调用。错误是 `big.Error` 枚举，涵盖内存、
除零、非法字符、缓冲区不足等。

## 怎么练

```sh
./koans 34
```

## 提示

- `big.set(&x, 123)` 从整数构造，`big.set(&x, "123")` 从十进制字符串构造。
- `big.atoi(&x, "ff", 16)` 的进制范围是 2..=64；十六进制输出是大写。
- `big.itoa` 分配结果字符串，需要 `delete`；`big.itoa(&x, 16, buf[:])`
  写入调用者缓冲区，不分配。
- 所有运算都返回 `big.Error`；不要忽略除零和非法输入。
- `divmod` 一次得到商和余数；除数为零返回 `.Division_by_Zero`。
- `big.Int` 是可变的；`big.set(&c, &a)` 才是深拷贝，`c = a` 只复制头部。
- `big.destroy` 接收多个 `^Int`，适合一组临时变量统一清理。
- 大数运算的复杂度高于定宽整数；热路径先评估是否真的需要任意精度。
- 负数按补码语义参与位运算；先用小数验证，再推广到任意精度。
- `big.Int` 的字符串长度可以作为快速量级检查，但不要用它替代正确性比较。

## 延伸

- 实现一个命令行大数计算器：支持 `+ - * / % ^ !` 和不同进制输入。
- 用 `big.Int` 计算斐波那契数列第 1000 项，并统计位数。
- 用 `big.gcd_lcm` 化简分数，再实现一个简单的有理数类型。
- 阅读 `big.prime` 的素性测试，比较 Miller-Rabin 与试除法。
