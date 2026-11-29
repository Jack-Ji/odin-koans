# 27 · `core:crypto` 与 `core:hash`：哈希、MAC 与随机数

## 你将学会

- `core:crypto/sha2` 的一次性哈希与流式哈希
- 已知答案测试（KAT）与 RFC 测试向量
- `core:crypto/hmac` 的消息认证与验证
- `core:hash` 的 CRC-32、Adler-32、`core:hash/xxhash`
- `crypto.rand_bytes` 与常量时间比较
- `final` 自动 reset、上下文复用与敏感数据清理

## 对应资料

- `odin doc core:crypto`
- `odin doc core:crypto/sha2`
- `odin doc core:crypto/hmac`
- `odin doc core:hash`
- `odin doc core:hash/xxhash`
- [RFC 4231 — HMAC test vectors](https://datatracker.ietf.org/doc/html/rfc4231)

## 应用背景

哈希函数在工程里有三类常见用途，混用会出安全问题：

1. **完整性/校验和**：CRC-32、Adler-32、xxHash。速度快，但可以被恶意
   构造碰撞，只用于意外损坏检测、分片、哈希表。
2. **加密摘要**：SHA-2、SHA-3、BLAKE2。用于内容寻址、数字签名、
   密码派生（实际密码应使用 Argon2/scrypt/PBKDF2 等 KDF）。
3. **消息认证**：HMAC。用密钥证明消息未被篡改；不要用 `H(key || msg)`
   这种自制结构。

`crypto.rand_bytes` 读取操作系统 CSPRNG，适用于令牌、盐、nonce。不要用
`core:math/rand` 生成安全材料。

## 怎么练

```sh
./koans 27
```

## 提示

- `sha2.final` 写完摘要后会自动把 context reset；再次使用前必须 `init_*`。
- `final` 的第二个参数长度必须至少是摘要长度，否则 ensure 失败。
- `update` 可以任意分块；摘要只取决于字节序列。
- SHA-256("abc") 是标准 KAT，适合作为第一次实现的冒烟测试。
- HMAC 的 tag 长度等于底层哈希的摘要长度；`hmac.verify` 使用常量时间比较。
- `hash.crc32` 的默认 seed 为 0，对应常见 CRC-32/ISO-HDLC。
- xxHash 的 seed 是函数的一部分；不同 seed 的结果不可互比。
- `crypto.compare_constant_time` 返回 `int`：相等为 1，不等为 0。
- `crypto.zero_explicit` 不会被编译器优化掉，适合清理密钥/tag 缓冲。
- 十六进制编码会分配；测试里记得 `delete`。

## 延伸

- 用 `sha2.Context_512` 计算 SHA-512，并与 `sha512sum` 对比。
- 实现“文件分块计算 SHA-256”，只保留固定大小的读缓冲。
- 用 `hmac.Context` 流式认证多条消息，避免拼接大缓冲。
- 比较 CRC-32、xxHash、SHA-256 对同一 100 MB 数据的吞吐量。
