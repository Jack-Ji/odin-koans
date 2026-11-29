# 26 · `core:text`：正则、扫描与表格

## 你将学会

- `core:text/regex`：编译、捕获组、迭代、flag、释放
- `core:text/scanner`：词法 token、负值 token 常量、位置信息
- `core:text/match`：Lua 风格模式、捕获、全局匹配与替换
- `core:text/table`：表头/数据行、单元格对齐、ASCII 输出
- 三类文本工具的取舍：正则、轻量模式、手写扫描器

## 对应资料

- `odin doc core:text/regex`
- `odin doc core:text/scanner`
- `odin doc core:text/match`
- `odin doc core:text/table`
- [Odin Overview — string type](https://odin-lang.org/docs/overview/#string-type)

## 应用背景

文本处理通常落在三种任务上：

1. **结构化提取**：日志、URL、配置项。正则表达式的捕获组最直接，
   `core:text/regex` 提供 PCRE 风格的括号、量词和 flag。
2. **词法分析**：把源码/DSL 切成标识符、数字、字符串、注释。手写状态机
   容易在 Unicode 和转义上出错，`core:text/scanner` 已经处理了这些。
3. **轻量查替**：只需要“字母串/数字串”时，`core:text/match` 的 Lua 风格
   模式（`%a+`、`%d+`）比完整正则更小更快。

`core:text/table` 则是另一类需求：把结构化数据渲染成对齐的终端表格、HTML
或 Markdown。它和 `fmt` 的区别是列宽计算与每格对齐。

## 怎么练

```sh
./koans 26
```

## 提示

- `regex.create` 分配编译结果，`regex.destroy` 释放；捕获结果单独
  `destroy_capture`，迭代器用 `destroy_iterator`。
- 捕获组 `groups[0]` 是完整匹配，`groups[1]` 才是第一个括号。
- 正则默认是字节语义；处理 Unicode 时加 `.Unicode` flag。
- `create_iterator` 适合多次匹配；单次匹配用 `match_and_allocate_capture`。
- `scanner.scan` 返回 `rune`：普通字符就是自身，标识符/数字等是负值常量
  （`scanner.Ident`、`scanner.Int`），结束是 `scanner.EOF`。
- token 文本用 `s.src[s.tok_pos:s.tok_end]` 取得；位置在 `s.pos`。
- `text/match` 的 `%a`/`%d`/`%s` 是字符类，`()` 捕获；`matcher_capture(0)`
  对应第一个括号组。
- `gsub` 可以写入 `strings.Builder`，避免为结果单独分配。
- `write_plain_table` 会重新计算列宽；修改单元格后再次输出即可。
- 表格的 `header` 也占一行，所以 `nr_rows` 包含表头。

## 延伸

- 用正则解析 `key=value` 配置行，跳过注释与空行。
- 用 `scanner.Scanner` 写一个只识别数字和运算符的四则运算 tokenizer。
- 用 `matcher_init` 实现不区分大小写的单词计数。
- 用 `table` 输出 Markdown 表格，并比较 `write_markdown_table` 与
  `write_plain_table` 的宽度处理。
