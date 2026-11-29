# 25 · `core:io` 与 `core:bufio`：流抽象

## 你将学会

- `io.Reader` / `Writer` / `Seeker` 只是 `io.Stream` 的别名
- 实现 `io.Stream_Proc`：`Read`、`Seek`、`Size`、`Query`、`EOF`
- `io.read_full`、`io.read_at`、`io.copy`、`io.write_string/int/f64`
- `Limited_Reader`、`Multi_Reader`、`Multi_Writer` 的组合
- `bytes.Buffer` 与 `strings.Reader` 作为内存流
- `bufio.Scanner` 的分行 token 与 `bufio.Writer` 的缓冲/flush

## 对应资料

- `odin doc core:io`
- `odin doc core:bufio`
- [Odin Overview — string format printing](https://odin-lang.org/docs/overview/#string-format-printing)
- `$ODIN_ROOT/core/io/io.odin`、`multi.odin`、`util.odin`

## 应用背景

Odin 的 IO 不是围绕继承层次，而是围绕一个函数指针结构体：

```odin
Stream :: struct {
    procedure: Stream_Proc,
    data:      rawptr,
}
```

`Reader`、`Writer`、`Seeker` 都只是 `Stream` 的别名，因此同一个值既能读、
也能写、也能 seek，能力由 `Query` 和具体实现决定。标准库里的文件、socket、
压缩流、内存缓冲因此可以互换；`bufio`、`archive`、`compress`、`encoding`
都在这个抽象上组合。

这种设计的代价是：实现自定义流时必须正确区分 `EOF` 与 `Unexpected_EOF`，
并明确哪些 mode 返回 `.Unsupported`。收益是任何数据源都能接入同一套工具。

## 怎么练

```sh
./koans 25
```

## 提示

- 读端返回 `(0, .EOF)` 表示正常结束；读满固定长度却提前结束通常是 `.Unexpected_EOF`。
- `io.read_full` 要求恰好填满缓冲区；`io.read` 允许短读。
- `io.copy` 内部用有限缓冲区循环，不会一次把整个流读入内存。
- `Limited_Reader` 到上限后返回 `.EOF`，底层流位置仍然前进。
- `Multi_Reader`/`Multi_Writer` 初始化会分配，记得 `destroy`。
- `bytes.Buffer` 的零值即可用，但要 `bytes.buffer_destroy`。
- `bufio.Scanner` 的 `scanner_text` 是内部缓冲的视图，下一次 `scan` 后失效；
  需要保留就 clone。
- `bufio.Writer` 在 `flush` 之前不保证写出；忘记 flush 是常见 bug。

## 延伸

- 给 `Mem_Stream` 实现 `.Write` 与 `.Read_At`，让它成为完整的可读写内存文件。
- 用 `io.tee_reader` 实现“读取时同时写日志”的调试流。
- 用 `bufio.Reader` 的 `peek` / `unread_byte` 写一个识别前导 BOM 的读取器。
- 用 `io.Section_Reader` 从一个大 buffer 中切出多个独立记录再解析。
