# Project 03 · 并发平方和管线

用 `core:thread`、`core:sync/chan` 实现一个 worker pool：主线程把任务放进
jobs channel，多个 worker 计算平方并写入 results channel，主线程汇总。

## 目标

```sh
odin run projects/03_concurrent_pipeline
# sum of squares 1..10 = 385
```

## 练习

打开 `main.odin`，完成两个 `FILL_ME_IN`：

1. worker 把 `value * value` 写入 results 通道；
2. `sum_of_squares` 在成功路径返回真实 `sum` 和 `true`。

然后运行：

```sh
odin test projects/03_concurrent_pipeline \
  -define:ODIN_TEST_FAIL_ON_BAD_MEMORY=true
```

## 设计提示

- jobs 缓冲容量等于任务数，主线程可以先发完再 close，不会死锁；
- results 也有足够容量；主线程恰好接收 `len(values)` 个结果；
- `chan.close(jobs)` 是 worker 的结束信号；
- 所有 channel 和线程都在函数返回前销毁；
- 测试不依赖结果顺序，只比较和。

## 进阶

- 把平方函数改成可以传入的 `proc(int) -> int`。
- 用 Wait_Group 控制 worker 的完成，而不是先收结果再 join。
- 用 `-sanitize:thread` 运行，检查数据竞争。
