# 30 · 图像与二进制编码：PNG、QOI、endian、varint、UUID

## 你将学会

- `core:image` 的 `Image` 结构与像素布局
- PNG 的内存编解码与签名
- QOI 的内存编解码与魔数
- `core:encoding/endian` 的显式字节序读写
- `core:encoding/varint` 的 LEB128 变长整数
- `core:encoding/uuid` 的 v4/v7 生成、格式化与解析
- 二进制协议中“长度/版本/字节序”的常见约定

## 对应资料

- `odin doc core:image`
- `odin doc core:image/png`
- `odin doc core:image/qoi`
- `odin doc core:encoding/endian`
- `odin doc core:encoding/varint`
- `odin doc core:encoding/uuid`
- [QOI specification](https://qoiformat.org/qoi-specification.pdf)

## 应用背景

图像库和网络协议共享同一组底层问题：**字节布局、变长编码、标识与校验**。

- PNG 使用 zlib 压缩 + 逐行 filter，文件以固定签名开头；
- QOI 用简单 opcode 逐像素编码，解码器只有几十行；
- 网络包/文件格式通常用固定字节序（大端或小端）写整数；
- LEB128 用“每字节 7 位 + 续位”表示任意精度整数，Protobuf、DWARF 都在用；
- UUID 是 128 位标识，文本格式固定 36 字符，v4 随机、v7 时间有序。

`core:image` 统一了 `Image`（宽、高、通道、深度、pixels 动态数组），各格式
包注册自己的加载/保存函数。理解 pixels 的布局（行优先、通道交错、8/16 位）
是避免“图像倒置/偏色”的关键。

## 怎么练

```sh
./koans 30
```

## 提示

- `Image.pixels` 是 `[dynamic]u8`，长度必须等于 `width * height * channels * depth/8`。
- 图像行优先，像素通道按 RGB(A) 顺序交错存放。
- PNG 的 8 字节签名是 `89 50 4E 47 0D 0A 1A 0A`；它同时用于检测传输损坏。
- `png.load_from_bytes` 返回 `^Image`，用 `png.destroy` 释放；QOI 同理。
- `endian.put_*` 返回 `bool`，缓冲区不足时返回 `false`；`get_*` 返回 `(value, ok)`。
- 不要用 `transmute` 直接在主机序和网络序之间转换；显式 `endian` 更可移植。
- LEB128 的每个字节最高位是续位；解码 300 得到 `[0xac, 0x02]`。
- `decode_uleb128` 对截断输入返回 `.Buffer_Too_Small`，不要忽略错误。
- UUID v4 需要加密随机源：把 `context.random_generator` 设为
  `crypto.random_generator()`，否则会触发断言。
- `uuid.to_string(id, buf[:])` 使用调用者缓冲区，不分配；`uuid.read` 解析文本。
- UUID 的 version 位在第 6 字节、variant 位在第 8 字节。

## 延伸

- 手写一个 4x4 棋盘 PNG，并验证读回像素。
- 用 `endian` 实现一个带魔数、版本、长度字段的二进制文件头。
- 用 LEB128 编码一组整数，比较与定长 `u64` 的体积。
- 生成 1000 个 UUID v7，验证字符串排序与时间顺序一致。
