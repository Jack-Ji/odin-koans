# Odin Koans

通过修复失败测试来系统学习 **Odin 语言、`base`/`core` 标准库、测试方法、
工具链和常用 vendor 库**。

受 [Google Lisp Koans](https://github.com/google/lisp-koans) 启发，为 Odin
重新设计：每章是一个可独立编译/运行的测试包，每个 `@(test)` 是一个“公案”。
把源码里的 `FILL_ME_IN` 补成正确值，直到测试全绿、标记清零。

- **35 章 · 245 个公案 · 1341 个待填空白**
- **每章一个混合复习公案**，另有动态间隔复习模式
- **3 个综合项目 · 8 个工具链/vendor 动手实验室**
- 全部测试启用 per-test 内存跟踪，泄漏会失败
- 覆盖语言语法、base/core 常用库、测试、并发、工具链、数据导向、vendor

## 快速开始

```sh
cd koans

./koans doctor     # 检查 Odin 编译器/库
./koans list       # 查看章节与进度
./koans next       # 开始第一个未完成章节
```

或者直接进入第 1 章：

```sh
./koans 01
```

编辑 `lessons/01_expressions/expressions_test.odin`，查找 `FILL_ME_IN`，把
占位值改成正确答案；再次运行直到通过。

## 环境要求

- Odin `dev-2026-11` 或更新（本项目在该版本验证；旧版本可能缺少新 API）
- Bash 4+ 与常规 coreutils（Linux/macOS；Windows 建议 WSL/Git Bash）
- vendor 章 / vendor labs 需要 stb、miniaudio 的静态库：

  ```sh
  export ODIN_ROOT=/path/to/Odin
  (cd "$ODIN_ROOT/vendor/stb/src" && ./build_stb.sh)
  (cd "$ODIN_ROOT/vendor/miniaudio/src" && ./build_miniaudio.sh)
  ```

  `ODIN_ROOT` 是包含 `core/`、`vendor/` 的 Odin 安装目录。`./koans doctor`
  会显示实际路径。

如果 `odin` 不在 `PATH`：

```sh
export ODIN=/path/to/Odin/odin
# 或
export PATH=/path/to/Odin:$PATH
```

## 学习循环

1. 运行某章，读失败信息；
2. 打开对应 `.odin` 文件，理解测试在验证什么；
3. 把 `FILL_ME_IN` 处改成正确值/实现；
4. 再运行；全绿后读 README 的“延伸”，做一点自己的实验。

测试框架会报告内存泄漏；不要用 `ODIN_TEST_TRACK_MEMORY=false` 绕过学习。
一轮公案的节奏是 **红 → 绿 → 反思**。

每章最后有一个 `test_mixed_review` 公案，混合该章之前的 2–4 个主题；
完成一章后，runner 还会把该章加入本地间隔复习计划（`.koans-review`，
不会提交）。推荐节奏是 **24–48 小时 → 3–7 天 → 2–4 周 → 1–3 个月**，
每次先闭卷回忆，再对答案。

```sh
./koans review          # 抽取 10 道到期旧题，跨章节交错复习
./koans review 6        # 只复习 6 道
./koans review --early  # 还没到期，也强制复习
./koans review --sync   # 扫描已完成章节，重建复习计划
./koans stats           # 查看各章阶段与下次复习日期
```

复习模式会复用已有公案，不会复制题库；详见
[间隔复习与交错练习](docs/review.md)。

## 命令

```sh
./koans                 # 运行全部章节，只列前 5 个未完成章节并显示总进度
./koans next            # 只跑到第一个未完成章节
./koans 05              # 只运行第 05 章（完整测试日志）
./koans list            # 静态列出章节、测试数、空白数
./koans review          # 按间隔计划抽取旧题，混合复习
./koans stats           # 查看复习阶段与下次到期日
./koans labs            # 列出 8 个动手实验
./koans lab 03          # 查看某实验说明
./koans projects        # 列出 3 个项目
./koans project 01      # 运行项目测试
./koans doctor          # 编译器/collection/vendor 库检查
./koans help            # 帮助
```

环境变量：

- `ODIN=/path/to/odin`：指定编译器
- `NO_COLOR=1`：关闭颜色

## 课程

### 第一部分 · 语言核心

| # | 主题 |
|---|---|
| [01](lessons/01_expressions) | 表达式、字面量、运算符、字符串/rune 基础 |
| [02](lessons/02_variables) | 变量、常量、作用域、零值、`auto_cast` |
| [03](lessons/03_control_flow) | `if` / `for` / `switch` / `defer` / `when` / 标签 |
| [04](lessons/04_procedures) | 多返回值、命名结果、默认/命名/可变参数、过程组 |
| [05](lessons/05_types) | 定宽整数、distinct、enum、bit_set、Maybe |
| [06](lessons/06_arrays_slices) | 数组、切片、动态数组、SOA 基础之外的容器语义 |
| [07](lessons/07_maps) | map、comma-ok、遍历、容量、集合用法 |
| [08](lessons/08_strings_runes) | UTF-8、rune、切片边界、cstring/string16 |
| [09](lessons/09_structs_unions) | 结构体、`using`、布局、标签、union、类型 switch |
| [10](lessons/10_pointers_memory) | 指针、多指针、`new/free`、arena、tracking allocator |
| [11](lessons/11_generics) | 泛型、where、特化、`any`/typeid、类型内省 |
| [12](lessons/12_errors) | `(value, ok)`、`or_return`、`or_else`、union 错误 |
| [13](lessons/13_context_procs) | 过程值、无闭包、隐式 context、`#caller_location` |

### 第二部分 · 标准库

| # | 主题 |
|---|---|
| [14](lessons/14_fmt_io_os) | `fmt`、文件 IO、`bufio`、`os`、`filepath` |
| [15](lessons/15_stdlib_text) | `strings`、`strconv`、`unicode`、`bytes` |
| [16](lessons/16_stdlib_math) | `math`、`rand`、`sort`、`slice`、queue、priority_queue |
| [17](lessons/17_stdlib_encoding) | JSON、Base64、Hex、CSV |
| [18](lessons/18_stdlib_time) | `time`、RFC 3339、Stopwatch、`log` |

### 第三部分 · 工程、运行时与生态

| # | 主题 |
|---|---|
| [19](lessons/19_testing) | 测试 API、表驱动、内存检查、TDD、`odin test` 工具 |
| [20](lessons/20_concurrency) | thread、Mutex、原子操作、channel、Wait_Group |
| [21](lessons/21_toolchain) | 工具链命令、`#config`、`#load`、构建标签 |
| [22](lessons/22_data_oriented) | bit_field、SOA、matrix、SIMD、复数/四元数 |
| [23](lessons/23_base_internals) | `base:builtin`、`base:intrinsics`、`base:runtime` |

### 第四部分 · `core` 常用库专题

| # | 主题 |
|---|---|
| [24](lessons/24_core_flags) | `core:flags`：Odin/Unix 风格 CLI、位置参数、校验、帮助 |
| [25](lessons/25_core_io) | `core:io` / `core:bufio`：自定义流、组合流、Scanner/Writer |
| [26](lessons/26_core_text) | `core:text`：正则、词法扫描、Lua 模式、终端表格 |
| [27](lessons/27_core_crypto) | `core:crypto` / `core:hash`：SHA-2、HMAC、xxHash、CSPRNG |
| [28](lessons/28_core_compress) | `core:compress` / `core:archive`：zlib、gzip、ZIP、TAR |
| [29](lessons/29_core_net) | `core:net`：地址解析、UDP/TCP 回环、socket 生命周期 |
| [30](lessons/30_core_image_binary) | PNG、QOI、endian、varint、UUID |
| [31](lessons/31_core_containers) | Small_Array、LRU、AVL、红黑树、对象池、Scratch |
| [32](lessons/32_attributes) | Attributes 与 Directives：延迟清理、调用点信息、布局 |

### 第五部分 · 进阶与生态

| # | 主题 |
|---|---|
| [33](lessons/33_vendor) | stb image、miniaudio、raylib、microui |
| [34](lessons/34_core_big) | `core:math/big`：任意精度整数、进制、GCD/LCM、阶乘/幂 |
| [35](lessons/35_thread_pool) | `core:thread` 线程池：任务、回调、原子计数、生命周期 |

## 综合项目

| 项目 | 内容 | 技能 |
|---|---|---|
| [01 单词频率 CLI](projects/01_word_count) | 读取文件、统计、排序、输出 | os、strings、map、slice、所有权 |
| [02 JSON 配置加载器](projects/02_json_config) | 默认值、校验、pretty JSON | encoding/json、错误处理、内存清理 |
| [03 并发平方和管线](projects/03_concurrent_pipeline) | 生产者/worker/结果汇总 | thread、channel、Wait_Group、竞态 |

```sh
./koans projects
./koans project 01
odin run projects/01_word_count -- projects/01_word_count/testdata/sample.txt
```

## 动手实验室

工具链：`build/run/check`、包、条件编译、交叉编译、foreign import。
Vendor：stb PNG、miniaudio WAV、raylib 窗口。

```sh
./koans labs
./koans lab 01
```

## 文档

- [工具链实用指南](docs/toolchain.md)
- [间隔复习与交错练习](docs/review.md)
- [Odin 测试完全指南](docs/testing.md)
- [`base` 与 `core` 库地图（含应用背景）](docs/base-core.md)
- [Vendor 库指南](docs/vendor.md)
- 官方资料：<https://odin-lang.org/docs/>、<https://pkg.odin-lang.org/>、
  <https://odin-lang.org/docs/testing/>
- 官方综合示例：
  <https://github.com/odin-lang/Odin/blob/master/examples/demo/demo.odin>

## 目录结构

```
koans/
├── koans                  # 统一 runner
├── lessons/               # 35 章，每章一个 Odin 包 + README
├── projects/              # 3 个综合项目（含测试）
├── labs/                  # 8 个工具链/vendor 实验
├── docs/                  # 工具链/测试/复习/base-core/vendor 指南
├── .koans-build/          # runner 的构建产物与日志（gitignore）
├── .koans-review          # 本地间隔复习进度（gitignore）
└── Makefile
```

## 原则与提示

- 每个测试都会在独立的 tracking allocator 上运行；泄漏会失败。
- 测试只能比较可比较类型；切片用 `slice.equal` 或助手函数。
- 第 19 章反过来：由测试定义契约，你来实现函数。
- 第 21 章的 `#config` 默认值会被 `-define` 覆盖；实验中命令行 define 会
  改变测试结果，这是特性，不是 bug。
- 第 24–35 章是 `core`/进阶专题；建议先完成第 01–18 章，再按兴趣深入。
- 网络章只使用 127.0.0.1 与端口 0，不依赖外部网络或固定端口。
- vendor 章若报 STB/miniaudio 错误，先看 `./koans doctor` 并构建 vendor 库。
- 不要跳过失败；失败信息只保留文件:行号，不显示断言中的期望值/实际值（它们可能泄露答案或造成误导），请根据表达式自行推导。

## 贡献

欢迎补充公案/修正过时 API：

- 每个新公案保持单一概念；
- 测试初始状态必须能编译，并因 `FILL_ME_IN` 失败；
- 更新本章 README、根 README 的计数；
- 运行 `./koans doctor` 与相关章节验证。

## 许可与致谢

本项目代码采用 MIT 许可证（见 [LICENSE](LICENSE)）。

灵感来自 Google Lisp Koans；Odin 语言、标准库和 vendor 绑定版权归 Odin
项目及其各自作者。本项目与 Odin 官方无隶属关系。
