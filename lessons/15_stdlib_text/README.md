# 15 · 文本处理：strings、strconv、unicode、bytes

## 你将学会

- `strings` 的查询/视图操作 vs 会分配的操作
- `strings.Builder` 的所有权
- `strconv` 的数字/布尔解析与无分配格式化
- Unicode 分类与大小写转换
- `bytes` 的搜索、切分、clone、`bytes.Buffer`
- 常见文本处理场景中的所有权限

## 对应资料

- `odin doc core:strings`
- `odin doc core:strconv`
- `odin doc core:unicode`
- `odin doc core:bytes`

## 应用背景

文本处理是最常见的 Odin 库任务之一：配置文件、源代码工具、日志、CLI 输出、
协议解析。Odin 把“分配”显式化，这些包通常提供三类 API：

1. **视图**：返回原数据的切片，例如 `strings.split` 的元素、`bytes.trim`；
2. **分配**：返回新字符串/切片，例如 `strings.join`、`bytes.clone`，要 `delete`；
3. **写入调用者缓冲区**：例如 `strconv.write_int`、`strings.Builder`，由调用者
   管理内存。

知道每个函数属于哪一类，是避免泄漏和 use-after-free 的关键。

## 怎么练

```sh
./koans 15
```

## 提示

- `strings.split` 只分配切片数组，元素指向原字符串；`delete(parts)` 即可。
- `strings.replace` 的第二个返回值 `was_allocation` 告诉你是否需要释放结果。
- `strconv.parse_*` 返回 `(value, ok)`；错误不用异常表示。
- `strconv.write_*` 写入你提供的 `[]byte`，不会分配。
- `bytes.Buffer` 是动态数组包装，零值即可用，最后要 `buffer_destroy`。
- `unicode` 函数按 rune 工作，`strings.to_upper` 才按整个字符串转换并分配。

## 延伸

- 写一个单词计数器：`strings.fields` + map + `strconv` 输出。
- 用 `bytes.Buffer` 实现一个分块写入的日志缓冲区。
- 比较 `strings.index` / `strings.index_byte` / `strings.index_rune` 的返回单位。
