# 35 · `core:thread` 线程池与任务调度

## 你将学会

- `thread.Pool` 的 init / add_task / start / finish / destroy
- `thread.Task` 的 `procedure`、`data`、`user_index`、`allocator`
- 为什么任务之间要用原子操作或锁共享状态
- 完成队列与 `pool_pop_done`
- worker 线程的 `init_proc` / `fini_proc`
- 线程池与 `core:sync/chan` 的取舍
- 复用第 20 章的原子操作、线程生命周期与内存所有权

## 对应资料

- `odin doc core:thread`
- `$ODIN_ROOT/core/thread/thread_pool.odin`
- `$ODIN_ROOT/examples/demo/demo.odin`（`threading_example` 段）
- 第 20 章：线程、Mutex、原子操作与 channel

## 应用背景

线程池把“创建线程”和“执行任务”解耦：固定数量的 worker 从队列取任务，
避免每个请求都创建/销毁线程。它适合：

- 批量 CPU 密集任务（图像处理、编译、数值计算）；
- 服务器的工作队列；
- 游戏/仿真的并行更新。

线程池不是“自动并行”：任务之间共享的数据仍需同步；任务粒度过小会让
调度开销超过收益；任务分配器必须线程安全，或由任务独占。

Odin 的 `thread.Pool` 是显式的：

```odin
pool: thread.Pool
thread.pool_init(&pool, context.allocator, 4)
thread.pool_add_task(&pool, context.allocator, task_proc, data, user_index)
thread.pool_start(&pool)
thread.pool_finish(&pool)
thread.pool_destroy(&pool)
```

## 怎么练

```sh
./koans 35
```

## 提示

- `pool_init` 之后、`pool_start` 之前任务只入队，不会执行。
- `pool_finish` 会处理完剩余任务、join 所有 worker，然后线程池不能重启。
- 完成的任务不会自动移除；用 `pool_pop_done` 逐个取走，否则 done 队列会增长。
- 每个任务接收完整 `thread.Task`：`task.data` 是你传入的 `rawptr`，
  `task.user_index` 用于区分任务。
- 多个 worker 共享计数时必须用 `intrinsics.atomic_add` 或 Mutex；
  `counter += 1` 不是原子操作。
- 任务使用的 allocator 要么线程安全，要么只归该任务所有；不要把普通
  tracking allocator 随意跨线程共享。
- worker 中的 `context` 被设置为 `task.allocator`；在任务里分配内存时要注意。
- `thread.pool_destroy` 只释放池自身资源，不会替你释放任务数据。
- 任务回调里 panic 会终止 worker 线程；生产代码要捕获/记录错误。
- 线程池适合“任务队列”；需要流式通信/背压时用 channel 更自然。
- 线程数不是越多越好；通常从 CPU 核数开始，再按 I/O/CPU 比例调整。

## 延伸

- 用线程池并行计算一组文件的哈希，并用原子计数汇总进度。
- 给任务加“结果槽”，主线程在 `pool_finish` 后按 `user_index` 收集结果。
- 用 `sync.Mutex` 保护共享 logger，比较与原子操作的性能差异。
- 把第 20 章的 channel 生产者/消费者改写为线程池版本，比较两种设计。
- 阅读 `pool_abandon_thread`，理解为什么“强杀线程”是最后手段。
