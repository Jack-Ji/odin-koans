# Project 02 · JSON 配置加载器

读取 JSON 配置文件，填入默认值，校验字段，再以 pretty JSON 打印回显。

## 目标

```sh
odin run projects/02_json_config -- projects/02_json_config/example.json
```

输出包含：

```
host  = odin-lang.org
port  = 443
debug = false
```

以及格式化后的 JSON。

## 练习

打开 `main.odin`，完成所有 `FILL_ME_IN`：

1. `host` 为空时使用 `"localhost"`；
2. `port` 为 0 时使用 `8080`；
3. `validate_config` 检查 host 非空、port 在 1..65535。

## 测试

```sh
odin test projects/02_json_config \
  -define:ODIN_TEST_FAIL_ON_BAD_MEMORY=true
```

测试覆盖：空对象默认值、显式字段、坏 JSON、非法端口、保存后重新加载。

## 所有权提示

- `json.unmarshal` 会为字符串字段分配内存，`destroy_config` 负责释放；
- `load_config` 失败时会释放已经分配的 host；
- `save_config` 返回 `[]byte`，调用者 `delete`；
- 默认值必须也是“拥有的字符串”（clone），否则 `destroy_config` 会误删
  字符串常量。

## 进阶

- 支持环境变量覆盖（`ODIN_APP_HOST` 等）。
- 添加 `timeout_seconds` 字段与范围校验。
- 写一个 `--check` 模式，只校验不输出。
