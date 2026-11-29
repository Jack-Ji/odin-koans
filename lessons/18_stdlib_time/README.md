# 18 · `core:time` 与 `core:log`

## 你将学会

- `time.Time`、`time.Duration` 的单位与运算
- 日期/时间组件、星期、`time_add` / `diff`
- 无分配的 `to_string_hms` / `duration_to_string_hms`
- RFC 3339 格式化与解析
- `time.Stopwatch`
- 通过 `context.logger` 使用 `core:log`，以及文件 logger 的所有权

## 对应资料

- `odin doc core:time`
- `odin doc core:time/datetime`
- `odin doc core:log`
- [Odin Overview — Implicit context system](https://odin-lang.org/docs/overview/#implicit-context-system)

## 应用背景

时间是所有程序都要处理的“外部状态”：

- 日志需要可比较、可解析的时间戳，RFC 3339 是跨语言交换的标准格式；
- 游戏循环和性能分析用 Stopwatch / Tick 测量单调时间；
- 调度器、缓存、证书需要 Duration 运算；
- 库不应该直接写 stdout/stderr，而应通过 `context.logger` 让应用决定输出目的地。

`core:log` 把 logger 放进隐式 context，因此一个库函数不需要 `logger` 参数就能
被应用统一重定向到文件、控制台或多路输出。这与 allocator 的设计完全一致。

## 怎么练

```sh
./koans 18
```

## 提示

- `time.Duration` 是 distinct i64，单位纳秒；`time.Second`、`time.Millisecond`
  是 Duration 常量。
- `time.date` / `time.clock` 把 Time 拆成组件；`components_to_time` 是反向构造。
- `to_string_hms` 不分配，写入你提供的缓冲区。
- `time_to_rfc3339` 分配字符串；`rfc3339_to_time_utc` 返回 `(Time, consumed)`。
- logger 是**有所有权**的对象。先恢复 `context.logger`，再销毁 logger；否则
  在销毁后仍可能有人通过旧 context 写日志（测试框架的失败日志也算）。
- 文件 logger 会关闭它持有的文件句柄，不要再 close 一次。

## 延伸

- 用 `Stopwatch` 测量一个排序算法，对比不同数据规模。
- 用 `core:log` 的多 logger 把日志同时写到控制台和文件。
- 解析一个 RFC 3339 时间戳并计算距离现在多久。
