# 24 · `core:flags`：命令行界面

## 你将学会

- `flags.parse` 的 Odin 风格与 Unix 风格
- 结构体字段 + `args` / `usage` 标签定义 CLI
- 布尔、枚举、bit_set、动态数组、map、位置参数
- `required`、`hidden`、`overflow` 与校验错误
- `flags.write_usage` 自动生成帮助文本
- `flags.Help_Request` 的错误分类处理

## 对应资料

- [Odin Overview — Command-line arguments](https://odin-lang.org/docs/overview/#command-line-arguments)
- `odin doc core:flags`
- `$ODIN_ROOT/core/flags/example/example.odin`

## 应用背景

几乎每个生产工具都需要命令行界面。手写 `os.args` 解析容易在类型转换、缺省
值、帮助文本和错误提示上重复劳动。`core:flags` 用运行时类型信息（RTTI）
把参数直接写入结构体字段，并把标签作为唯一的声明来源：

```odin
Options :: struct {
    port: int    `usage:"TCP port"`,
    name: string `args:"pos=0,required" usage:"service name"`,
}
```

它适合服务、构建工具、运维脚本和测试夹具。需要子命令、复杂嵌套或完全自定义
的错误体验时，仍可以在 `flags` 之上加一层，或直接读 `os.args`。

## 两种解析风格

```sh
# Odin 风格：-flag / -flag:value / -flag:v1,v2
app -port:8080 -verbose -mode:Prod -perms:Read,Exec gateway

# Unix 风格：--flag=value / --flag value
app --port=8080 --verbose --mode=Prod -- gateway-extra
```

两种风格互斥，由 `flags.parse` 的第三个参数选择。`--` 之后的参数进入
`overflow` 字段，这是实现“把剩余参数交给子命令”的标准做法。

## 怎么练

```sh
./koans 24
```

## 提示

- 字段名 `max_retries` 对应 `-max-retries`；下划线自动变成连字符。
- 布尔标志出现即为 `true`；显式关掉通常用 `-verbose:false` 或自定义类型。
- `required` 可以带范围，例如 `[dynamic]string` 的 `args:"required=2<4"`。
- `bit_set` 用逗号分隔选项；`card(set)` 而不是 `len(set)` 取元素个数。
- 动态数组、map、cstring 会分配内存；解析后由调用者 `delete` / 释放。
- `-help` / `-h` 不返回普通解析错误，而是 `flags.Help_Request`。
- 隐藏字段仍能解析，只是不会出现在用法文本里；不要用它存放秘密。
- 解析错误信息使用 `temp_allocator`；需要长期保存时先 clone。

## 延伸

- 给 `Options` 增加 `tags: [dynamic]string`，用重复的 `-tags:` 收集多个值。
- 用 `flags.register_flag_checker` 实现“port 必须在 1..65535”的跨字段校验。
- 写一个带 `build` / `run` / `test` 子命令的小工具：公共选项放结构体，
  子命令用第一个位置参数分派，剩余参数交给子命令自己的 `flags.parse`。
