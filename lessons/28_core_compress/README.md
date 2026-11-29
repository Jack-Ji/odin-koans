# 28 · `core:compress` 与 `core:archive`：压缩与归档

## 你将学会

- zlib / gzip 的区别与往返
- `core:compress/deflate` 的一次性 API 与校验和
- ZIP 的创建、遍历、按路径查找与解压
- TAR 的顺序布局、块填充与读取
- 压缩流与 `io.Stream` 的关系
- 内存归档在测试中的用法

## 对应资料

- `odin doc core:compress/deflate`
- `odin doc core:archive/zip`
- `odin doc core:archive/tar`
- `$ODIN_ROOT/core/archive/zip/README.md`
- `$ODIN_ROOT/core/archive/tar/README.md`
- [RFC 1950 — zlib](https://datatracker.ietf.org/doc/html/rfc1950)、
  [RFC 1952 — gzip](https://datatracker.ietf.org/doc/html/rfc1952)

## 应用背景

压缩和归档解决不同问题：

- **压缩**把字节序列变短，例如 gzip、zlib、LZ4、XZ；
- **归档**把多个文件与目录打成一个包，例如 ZIP、TAR；
- ZIP 同时做归档和逐成员压缩；TAR 只归档，常与 gzip 组合成 `.tar.gz`。

Odin 的实现完全用 Odin 编写，不依赖 zlib 动态库。`core:compress` 定义了
统一的 `compress.Context`，`core:archive` 在同一套接口上注册 zip/tar/7z，
因此可以按“打开 → 迭代 → 解压”的相同流程处理不同格式。

## 怎么练

```sh
./koans 28
```

## 提示

- zlib 头以 `0x78` 开头，gzip 头以 `0x1f 0x8b` 开头；魔数不是完整性校验。
- `decompress_zlib` 会校验 Adler-32；篡改尾部会产生 `Checksum_Failed`。
- 解压时 `expected_output_size` 是可选提示；给准确值能避免扩容和二次校验问题。
- `[dynamic]u8` 的所有权归调用者，`delete` 释放。
- ZIP 写入 `io.Stream` 时，先 `commit` 再 `close_writer`；commit 写中央目录。
- `zip.find` 返回 `(File_Info, Handle, ok, err)`；找不到时 `ok=false`、
  `err=nil`，这不是错误。
- `zip.extract` 会检查 CRC；损坏的成员返回错误而不是部分数据。
- TAR 以 512 字节块组织，末尾有零块；内存归档大小通常有填充。
- 归档 API 的迭代器/reader 通常都有成对的 create/destroy、open/close。
- 生产代码解压外部归档时要防范路径穿越；`core:archive` 的整体解压接口
  会做安全清理，逐成员处理则要自己检查。

## 延伸

- 用 `deflate.Writer` / `deflate.Reader` 流式压缩一个大于内存的文件。
- 生成 `.tar.gz`：先写 tar 到 buffer，再用 gzip 压缩整个 buffer。
- 用 `zip.update` 向已有归档添加文件（需要可 seek 的流或路径）。
- 比较同样数据的 zlib 压缩率与 gzip（gzip 多约 18 字节头尾）。
