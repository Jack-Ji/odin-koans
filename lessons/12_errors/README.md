# 12 · 错误处理

## 你将学会

- 返回 `(value, ok)` / `(value, err)` 的显式错误处理
- `or_return`：自动传播末尾错误
- `or_else`：为缺失值提供默认值
- `or_continue` / `or_break`：把检查融入循环，支持标签跳转
- 用 union 表达多种错误，并用类型 switch 分类
- `#optional_ok`
- Odin 为什么没有异常

## 对应资料

- [Odin Overview — or_else expression](https://odin-lang.org/docs/overview/#or_else-expression)
- [Odin Overview — or_return operator](https://odin-lang.org/docs/overview/#or_return-operator)
- [Odin Overview — or_continue / or_break](https://odin-lang.org/docs/overview/#or_continue-operator)
- [Odin Overview — Unions](https://odin-lang.org/docs/overview/#unions)
- [Odin Overview — Attributes](https://odin-lang.org/docs/overview/#attributes)

## 为什么 Odin 不用异常

异常会把控制流藏进任意函数调用中，使性能分析、资源清理和错误类型推理变
困难。Odin 选择**显式**错误返回值：

- 每个可能失败的调用在类型里写清楚；
- `or_return` / `or_continue` 把常见样板压缩到一行；
- `defer` 负责清理，不依赖 finally；
- 错误值通常是 enum/union，可以穷举，也可以携带上下文。

代价是：你必须在每一层决定“传播、转换还是处理”。这正是错误处理的核心
设计工作。

## 怎么练

```sh
./koans 12
```

## 提示

- `or_return` 检查表达式的最后一个值：nil 表示成功；非 nil 表示错误；
  bool 则以 `false` 表示错误。
- 多返回值过程使用 `or_return` 时，所有返回值必须命名，才能裸 `return`。
- union `#shared_nil` 让各错误枚举的 `.None` 归一为 nil，便于 `err == nil`
  判断。
- `or_continue` / `or_break` 只在循环里使用；它们同样接受标签。
- `#optional_ok` 只改变调用端的便利性，不改变失败语义。

## 延伸

- 给 `load_number` 增加一个带行号/文件名的错误结构体。
- 用 `defer` + 错误返回值写一个“打开文件并保证关闭”的函数。
- 比较 `or_return` 链式传播与手动 `if err != nil` 的代码量。
