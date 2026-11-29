# 17 · JSON、Base64、Hex 与 CSV

## 你将学会

- `encoding/json`：结构体标签、`marshal` / `unmarshal`
- JSON 动态 `Value`：Object/Array/String/Number/Bool/Null 与 `destroy_value`
- `encoding/base64`：标准/URL 字母表、无填充
- `encoding/hex`：编码、解码、校验
- `encoding/csv`：Writer/Reader、复用缓冲区

## 对应资料

- `odin doc core:encoding/json`
- `odin doc core:encoding/base64`
- `odin doc core:encoding/hex`
- `odin doc core:encoding/csv`

## 应用背景

编码库是**边界代码**的主力：网络协议、配置文件、存档、日志、API 客户端。
Odin 的编码风格是显式所有权：

- `json.marshal` 返回 `[]byte`，调用者释放；
- `json.unmarshal` 分配字符串/切片，调用者负责清理；
- `json.parse` 返回动态 `Value`，用 `json.destroy_value` 递归释放；
- Base64/Hex 的 encode/decode 都返回新分配数据；
- CSV Reader 可以选择复用 record 缓冲，避免每行分配。

把“边界”看成所有权转换点，是写出稳定序列化代码的关键。

## 怎么练

```sh
./koans 17
```

## 提示

- 结构体字段标签 `json:"name"` 决定键名；`json:"-"` 排除字段。
- JSON 数字默认解析为 f64；需要整数时看 `parse_integers` / `Unmarshal_Flags`。
- 对 `json.Object` / `json.Array` 要记得 `destroy_value`，它会递归释放。
- `base64.decode` 默认宽松，`{.Strict}` 要求规范填充与零尾部比特。
- CSV Reader 设置 `reuse_record_buffer` 后，record 只在本轮有效，不要跨轮保存。
- 如果 `writer_flush` 返回 `.Unsupported`，不是错误——底层 Writer 可能不需要 flush。

## 延伸

- 写一个 JSON 配置文件加载器：解析、校验、给出默认值。
- 用 `json.Value` 实现一个通用的 JSON 路径查询。
- 把 CSV 读入 `[]Record`，按数值列排序；注意字段所有权。
