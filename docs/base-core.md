# `base` 与 `core` 库地图

Odin 的库分为三层：`base`（语言/运行时底座）、`core`（标准库）、`vendor`
（C 库绑定）。本页给出一张带应用背景的地图，并指出本项目哪些章节动手练过。

## 1. `base`：语言的一部分

| 包 | 角色 | 应用背景 | 本项目章节 |
|---|---|---|---|
| `base:builtin` | 编译器内建过程/类型 | `len`、`size_of`、`type_of`、`raw_data`、`soa_zip` 等不经过普通函数调用，直接影响类型检查与代码生成 | 01/03/06/22/23 |
| `base:intrinsics` | 底层原语 | 位操作、原子操作、SIMD、检查算术、原始内存、类型谓词；标准库的构建块 | 11/22/23 |
| `base:runtime` | 运行时 | 入口、默认 context、allocator、logger、RTTI、源码位置、错误处理 | 10/13/18/23 |
| `base:sanitizer` | Sanitizer 接口 | 与 ASan/MSan/TSan 协作 | 工具链文档 |

### 为什么 `base` 不能当普通库对待

- `builtin` 的包名是保留的，很多实体由编译器识别，不能按普通包导入/文档化。
- `intrinsics` 的语义和目标平台/CPU 强相关；误用会导致 UB 或无法交叉编译。
- `runtime` 每个程序都链接；它的 API 变动会影响所有人，因此使用要克制。

### `context` 是 `base:runtime` 的核心

```odin
context.allocator        // 长期分配
context.temp_allocator   // 短期/帧分配
context.logger           // 日志器
context.user_ptr/index   // 用户数据
context.random_generator // 随机源
```

所有使用 Odin 调用约定的过程都隐式接收 context。库可以在不改签名的前提下
被调用方替换分配策略和日志目的地。这是 Odin 的标准库设计基础。

## 2. `core`：标准库分组

### 2.1 基础 I/O 与系统

| 包 | 典型用途 | 章节 |
|---|---|---|
| `core:fmt` | 格式化输出、构造字符串、写 Writer | 14 |
| `core:io` | Reader/Writer/Stream 抽象，格式化/复制工具 | 14/25 |
| `core:os` | 文件、目录、环境变量、参数、临时文件、进程 | 14 |
| `core:bufio` | 带缓冲的读写、Scanner 逐行/逐词扫描 | 14/25 |
| `core:flags` | 命令行解析、位置参数、必填校验、用法生成 | 24 |
| `core:path/filepath`, `core:path/slashpath` | 跨平台路径处理 vs URL/固定斜杠 | 14 |
| `core:bytes` | []byte 搜索/切分/Buffer | 15 |
| `core:time` | 时刻、时长、日期、Stopwatch、RFC3339/ISO8601 | 18 |
| `core:log` | 结构化日志、等级、文件/控制台/多路 logger | 18 |

### 2.2 文本与数字

| 包 | 典型用途 | 章节 |
|---|---|---|
| `core:strings` | UTF-8 字符串操作、Builder、Intern、Reader | 08/15 |
| `core:strconv` | 数字/布尔解析与无分配格式化 | 15 |
| `core:unicode`, `core:unicode/utf8`, `/utf16` | 字符分类、大小写、编解码 | 08/15 |
| `core:fmt` | `%v`/`%q`/宽度/精度/参数下标 | 14 |
| `core:text/match`, `core:text/regex`, `core:text/scanner` | 模式匹配、捕获、词法分析 | 26 |
| `core:text/table` | 终端表格、对齐、HTML/Markdown | 26 |

### 2.3 集合、数学与算法

| 包 | 典型用途 | 章节 |
|---|---|---|
| `core:slice` | filter/mapper/reduce/min/max/二分查找 | 16 |
| `core:sort` | 通用 Interface 排序 | 16 |
| `core:container/queue` | 双端队列、BFS、任务队列 | 16 |
| `core:container/priority_queue` | 调度器、Dijkstra | 16 |
| `core:container/avl`, `rbtree`, `lru`, `pool`, `small_array` | 专用容器、缓存、对象池 | 31 |
| `core:container/handle_map` | 句柄表 | 延伸 |
| `core:math` | 三角/指数/取整/插值 | 16 |
| `core:math/rand` | 可复现随机生成器、分布、shuffle/perm | 16 |
| `core:math/big` | 任意精度整数、有理数、进制转换 | 34 |
| `core:math/linalg` | 矩阵/向量/四元数 | 22 |
| `core:math/bits` | 位操作辅助 | 23 |

### 2.4 编码、时间、压缩、加密

| 包 | 典型用途 | 章节 |
|---|---|---|
| `core:encoding/json` | 配置、API、存档；结构体标签/动态 Value | 17 |
| `core:encoding/base64`, `hex`, `base32` | 二进制到文本 | 17 |
| `core:encoding/csv` | 表格导入导出 | 17 |
| `core:encoding/endian`, `varint`, `uuid` | 二进制协议、变长整数、ID | 30 |
| `core:encoding/xml`, `ini`, `cbor` | 其它格式 | 延伸 |
| `core:crypto/*` | 哈希、HMAC、AES、ChaCha20、SHA、TLS、X25519… | 27 |
| `core:hash/xxhash` | 快速非加密哈希 | 27 |
| `core:compress/*` | deflate/gzip/zlib/lz4/xz/bzip2 | 28 |
| `core:archive/*` | tar/zip/7z | 28 |
| `core:image/png`, `core:image/qoi` | 图像编解码、像素布局 | 30 |

### 2.5 并发与测试

| 包 | 典型用途 | 章节 |
|---|---|---|
| `core:thread` | 创建线程、线程池、join/destroy | 20/35 |
| `core:sync` | Mutex/RW_Mutex/Wait_Group/Once/原子操作封装 | 20 |
| `core:sync/chan` | 有类型 channel、生产者/消费者 | 20 |
| `core:testing` | 测试 runner、断言、超时、内存检查 | 19 |
| `core:prof/spall` | Spall 性能剖析 | 延伸 |

### 2.6 反射、内存与低层

| 包 | 典型用途 | 章节 |
|---|---|---|
| `core:mem` | 分配器、arena、scratch、tracking、virtual 内存 | 10/31 |
| `core:reflect` | 结构体字段、标签、类型信息 | 09/11 |
| `core:simd` | SIMD 向量操作 | 22 |
| `core:sys/*` | 平台系统调用绑定（Linux/Windows/Darwin…） | 延伸 |
| `core:net` | 地址、TCP/UDP、DNS、网络接口 | 29 |
| `core:nbio` | 非阻塞 I/O | 延伸 |
| `core:dynlib` | 动态库加载 | 延伸 |
| `core:odin/*` | 用 Odin 写的 Odin 解析器/格式化工具 | 延伸 |

## 3. 学习与应用建议

- 先会查：`odin doc core:foo`，再读 `$ODIN_ROOT/core/foo` 源码。
- 先看包注释和 `doc.odin`，它们通常给出完整示例。
- 理解 API 的所有权：返回视图还是新分配？需要谁释放？
- 理解 allocator：哪些函数接收 `allocator` 参数？默认用哪个 context？
- 理解线程安全：包是否说明并发限制？
- 用 `-vet` 和测试检查未使用导入/变量；用 tracking allocator 测泄漏。
- 不要为每一个小任务引入大库；Odin 的标准库通常已经够用。
- 平台相关代码优先用文件后缀/构建标签隔离，而不是散落 `when`。

## 4. 推荐阅读顺序

1. `core:fmt` / `strings` / `os` / `bufio`：写工具。
2. `core:slice` / `sort` / `math` / `rand`：处理数据。
3. `core:encoding/json` / `time` / `log`：写服务/配置。
4. `core:thread` / `sync`：并发。
5. `core:flags` / `core:io` / `core:text`：写 CLI 与文本工具。
6. `core:crypto` / `compress` / `archive` / `image` / `net`：协议与文件格式。
7. `core:mem` / `reflect` / `intrinsics` / attributes：写高性能或基础设施。
8. `core:math/big` / `core:thread` 线程池：大数与任务调度。
9. `vendor`：需要图形、音频、物理、脚本时再学。
