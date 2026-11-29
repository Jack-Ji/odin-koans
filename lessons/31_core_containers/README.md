# 31 · `core:container` 与内存分配器：专用容器与池

## 你将学会

- `Small_Array(N, T)`：栈上定长、无分配的向量
- `lru.Cache(K, V)`：按最近使用淘汰的缓存
- `avl.Tree(T)`：有序平衡树与迭代器
- `rbtree.Tree(K, V)`：key → value 红黑树、upsert
- `pool.Pool(T)`：对象复用，减少分配/初始化
- `mem.Scratch`：固定后备缓冲区的临时分配器
- 每种结构的适用场景与所有权

## 对应资料

- `odin doc core:container/small_array`
- `odin doc core:container/lru`
- `odin doc core:container/avl`
- `odin doc core:container/rbtree`
- `odin doc core:container/pool`
- `odin doc core:mem`（`Scratch`、`TLSF`、`Arena`）
- `odin doc core:container/queue`、`core:container/priority_queue`

## 应用背景

`core:container` 不是“另一个 stdlib 容器大礼包”，而是为特定场景准备的
数据结构：

| 结构 | 典型场景 | 代价 |
|---|---|---|
| `Small_Array` | 小集合、协议字段、避免堆分配 | 容量固定，超出即失败 |
| `LRU` | HTTP 缓存、数据库页缓存、解析结果 | map + 双向链表 |
| `AVL` / `rbtree` | 有序集合、范围查询、按 key 查找 | 每次操作 O(log n) |
| `pool.Pool` | 大量同类型短命对象、游戏实体 | 元素需 intrusive link |
| `mem.Scratch` | 一帧/一次请求内的临时字符串/切片 | 生命周期极短，可能回绕失效 |

选择容器时先问：数据量上限是否已知？是否需要顺序？是否需要淘汰策略？
是否要避免分配？Odin 的容器通常把 allocator 显式暴露出来，便于嵌入到
arena、scratch 或自定义分配器中。

## 怎么练

```sh
./koans 31
```

## 提示

- `Small_Array` 的 `push_back` 返回 `bool`；满了只是失败，不会扩容。
- `small_array.len` / `cap` / `space` 是普通过程；`small_array.get` 接收值。
- `lru.get` 会更新最近使用顺序；`lru.peek` 不会。`set` 已存在的 key 也会刷新。
- LRU 的 `destroy(cache, call_on_remove)` 必须传 bool；需要清理 value 时在回调里做。
- AVL 的 `find_or_insert` 遇到重复值返回 `inserted=false`，不覆盖。
- AVL 迭代器第一次 `iterator_next` 返回第一个节点，不是“跳过第一个”。
- RBT 的 `find_or_insert` 不覆盖已有 key；`upsert` 才更新 value。
- `rbtree.init_ordered` 要求 key 可排序；自定义比较用 `init_cmp`。
- 对象池元素必须有 `link: ^T` 字段；`pool.init(&p, "link")` 用字段名绑定。
- `pool.put` 会清零元素；不要把仍在使用的指针留在池里。
- `Scratch` 分配超过剩余空间会回绕，旧指针立即失效；需要长期存活的数据
  应使用 arena 或普通 allocator。
- `mem.scratch_free_all` 只重置偏移，不释放后备缓冲区；`scratch_destroy`
  才释放缓冲区本身。

## 延伸

- 用 `Small_Array` 实现一个不分配的固定深度调用栈。
- 给 LRU 加 `on_remove` 回调，统计淘汰次数。
- 用 AVL 实现按区间查询 `[lo, hi]`；用 RBT 实现配置项覆盖。
- 用 `pool.Pool` 管理粒子/实体，并在 `put` 前重置状态。
- 用 `mem.TLSF` 创建固定大小的堆，并比较它与 `Scratch` 的碎片行为。
