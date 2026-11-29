# 14 · fmt、IO、OS 与路径

## 你将学会

- `fmt` 常用动词、宽度、精度、参数下标
- `fmt.tprintf` / `fmt.sbprintf` / `fmt.bprintf` 三种内存输出方式
- `os.write_entire_file` / `os.read_entire_file`
- 用 `os.open` + `fmt.fprintf` 写文件，用 `bufio.Scanner` 读行
- 临时目录、路径拼接/清理、`os.exists`
- `os.args`、环境变量
- 手动清理文件、字符串和 Scanner 缓冲区

## 对应资料

- `odin doc core:fmt`
- `odin doc core:os`
- `odin doc core:bufio`
- `odin doc core:path/filepath`
- [Odin Overview — Implicit context system](https://odin-lang.org/docs/overview/#implicit-context-system)

## 应用背景

`fmt` + `os` + `bufio` 是 Odin CLI 工具最常见的底座组合：

- 编译器和构建工具用它们解析参数、读写源码；
- 服务端程序用 `bufio.Scanner` 流式处理日志；
- 测试工具用 `fmt.tprintf` 生成诊断信息；
- 路径库让同一份代码跨 Linux/Windows/macOS 运行。

Odin 的 `string` 不可变、许多 API 返回“分配过的字符串”，因此 IO 代码里
**谁分配、谁释放**必须时刻记在脑子里。`fmt.tprintf` 用 `temp_allocator`，
`fmt.aprintf` 用普通 allocator，`fmt.bprintf` 写入你提供的固定缓冲区。

## 怎么练

```sh
./koans 14
```

## 提示

- `%v` 是默认格式，结构体会带类型名；`%#v` 会展开成多行。
- `%q` 输出带引号的 Odin 字符串字面量，适合日志和调试。
- `fmt.bprintf` 的缓冲区不够时会截断；返回值是实际写入的字符串。
- 文件读取返回 `[]byte`；用 `string(data)` 零拷贝查看。
- `bufio.Scanner` 的 token 指向内部缓冲区，下一次 `scan` 会覆盖它；需要保留就克隆。
- `filepath.join` 会做规范化，`a/b/../c/file.txt` 会变成 `a/c/file.txt`。

## 延伸

- 写一个小工具：读取一个文件并按行号打印。
- 用 `os.read_dir` / `os.walk` 遍历目录（查看 `odin doc core:os`）。
- 用 `fmt.bprintf` 实现无分配的简单日志缓冲区。
