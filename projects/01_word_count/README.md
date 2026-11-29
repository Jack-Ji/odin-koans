# Project 01 · 单词频率 CLI

用 `core:os`、`core:strings`、`core:map`、`core:slice` 写一个真正的命令行工具：
读取文本文件，统计单词频率，按频率排序输出。

## 目标

```sh
odin run projects/01_word_count -- projects/01_word_count/testdata/sample.txt
```

输出类似：

```
      4  fun
      4  the
      2  fox
      ...
```

## 练习

打开 `main.odin`，完成所有 `FILL_ME_IN`：

1. 更新已有单词的计数；
2. 记录第一次出现的单词；
3. 实现排序比较：次数降序，次数相同按单词字典序升序。

测试会同时检查行为与内存泄漏：

```sh
odin test projects/01_word_count \
  -define:ODIN_TEST_FAIL_ON_BAD_MEMORY=true
```

## 所有权提示

- `strings.fields` 分配一个 `[]string`，要 `delete`；
- `strings.to_lower` 分配新字符串；插入 map 后所有权归 map；
- `destroy_counts` 会逐个释放 map 的 key，再释放 map；
- `sorted_counts` 返回的切片只借用 key，只需 `delete(entries)`。

## 进阶

- 支持从标准输入读取（`-` 参数）。
- 用 `core:flags` 添加 `--top N` 选项。
- 统计字符频率或二元组频率。
