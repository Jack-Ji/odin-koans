# Lab 05 · foreign import 与 C 互操作

## 实验

```sh
cd labs/05_foreign
cc -c adder.c -o adder.o
odin run .
```

输出：

```
20 + 22 = 42
```

## 观察

- `foreign import adder "adder.o"` 把当前目录下预先编译好的对象文件链接进来。
- `foreign adder { ... }` 块内的过程只写签名，末尾用 `---` 表示“外部实现”。
- 默认调用约定是 C；参数用 `core:c` 的 `c.int` 等定宽类型，避免 ABI 歧义。
- C 的 `int32_t` 对应 `c.int`（在本平台是 32 位）；跨平台代码应使用
  `c.int32_t` 之类明确宽度类型。
- 真实项目通常链接 `.a` / `.so` / 系统库；可用 `-collection` 让路径可移植。

## 练习

1. 增加一个 `mul_i32`，从 Odin 调用。
2. 用 `@(link_name="add_i32")` 给 Odin 名字起别名，例如 `c_add`。
3. 把 `adder.o` 打成静态库：

   ```sh
   ar rcs libadder.a adder.o
   ```

   然后把 foreign import 改成 `"libadder.a"`。
4. 查看 `odin build --help` 里的 `-extra-linker-flags`、`-linker`。

## 提示

C 结构体布局必须与 Odin 结构体一致；必要时使用 `#packed`、`#align`，并
用 `size_of` / `offset_of` 写测试验证。
