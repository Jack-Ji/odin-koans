# 20 · 并发：线程、Mutex、原子操作与 channel

## 你将学会

- `core:thread`：创建、启动、join、destroy
- `sync.Mutex` 保护临界区
- `sync.atomic_add` 无锁计数
- `core:sync/chan`：缓冲 channel、send/recv、close
- 生产者/消费者模式
- `sync.Wait_Group` 等待一组任务
- 竞态检测与线程生命周期管理

## 对应资料

- `odin doc core:thread`
- `odin doc core:sync`
- `odin doc core:sync/chan`
- [Odin Overview — Implicit context system](https://odin-lang.org/docs/overview/#implicit-context-system)

## 应用背景

Odin 面向对延迟敏感的系统，线程和同步原语是标准库的一等公民：

- 游戏引擎把渲染、物理、资源加载分到不同线程；
- 服务器用 channel/任务队列在 worker 之间分发请求；
- 数据管线用原子操作或分区并行处理大批量数据，避免锁开销；
- 线程上下文中的 allocator 和 logger 可以独立设置，避免全局竞争。

Odin 没有 GC，跨线程生命周期必须由你保证：谁创建线程、谁 join、谁 destroy、
共享数据活多久、channel 何时关闭。这些问题在测试里同样重要。

## 怎么练

```sh
./koans 20
```

## 提示

- `thread.create_and_start_with_data(&state, worker)` 把指针传给新线程；**state
  必须活到线程 join 完成**。
- 每个成功创建的线程都需要 `join` 和 `destroy`；`join` 只等待，`destroy`
  还会释放线程资源。
- `sync.atomic_add` 适合单个计数；涉及多个字段或不变式时用 Mutex。
- `chan.send` 在缓冲满时阻塞；`chan.recv` 在空时阻塞（直到 close 或消息）。
- `chan.close` 只应由发送方调用一次；关闭后 send 失败，recv 返回 ok=false。
- `Wait_Group` 的 `add` 要在启动 worker 前完成，否则 `wait` 可能提前返回。
- 用 `-sanitize:thread` 运行你的程序，让 ThreadSanitizer 检查数据竞争。

## 延伸

- 用 Wait_Group + channel 实现一个固定大小的 worker pool。
- 用一个无缓冲 channel 实现两个线程的 ping-pong。
- 把 Mutex 版本改成 `sync.RW_Mutex`，让多个读者并行。
- 故意删掉 atomic，用 `-sanitize:thread` 观察数据竞争报告。
