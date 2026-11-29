# 16 · 数学、随机、排序与容器

## 你将学会

- `core:math`：平方根、幂、取整、三角函数、常量
- `core:math/rand`：确定性随机生成器、shuffle、perm
- `core:sort`：原地排序与有序性检查
- `core:slice`：filter、mapper、reduce、min/max、二分查找
- `core:container/queue` 与 `core:container/priority_queue`

## 对应资料

- `odin doc core:math`
- `odin doc core:math/rand`
- `odin doc core:sort`
- `odin doc core:slice`
- `odin doc core:container/queue`
- `odin doc core:container/priority_queue`

## 应用背景

这些包是数据导向程序的日常工具：

- 游戏和仿真用 `math` / `rand` 做物理、噪声、抽样；
- 排行榜、调度器和事件循环用 `sort` / `priority_queue`；
- 数据处理用 `slice.filter` / `mapper` / `reduce` 组合；
- 任务系统、BFS、消息队列用 `container/queue`。

在测试中使用**局部种子生成器**而不是全局随机源，可以让失败可复现。这是
Odin 测试框架向每个测试传递 `t.seed` 的原因。

## 怎么练

```sh
./koans 16
```

## 提示

- `math.sqrt` 等是过程组，字面量参数可能导致重载歧义；用 `f64(...)` 明确类型。
- `rand.create_u64(seed)` + `rand.default_random_generator(&state)` 得到可复现生成器。
- `rand.perm` 会分配 `[]int`，需要 `delete`；`rand.shuffle` 原地修改切片。
- `slice.filter` / `mapper` 返回新分配的切片，`reduce` 不分配。
- `queue.Queue` 和 `priority_queue.Priority_Queue` 都需要 `init` / `destroy`。
- 优先队列的 `less` 决定“谁先出队”；要最大堆就反转比较。

## 延伸

- 用 `priority_queue` 实现 Dijkstra 算法。
- 用 `rand` 生成 10000 个样本，统计各区间频次并用 `fmt` 输出。
- 用 `slice.reduce` 实现 join，与 `strings.join` 比较分配行为。
