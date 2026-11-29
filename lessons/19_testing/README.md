# 19 · 测试方法与工具

## 你将学会

- Odin 测试模型：`odin test`、`@(test)`、`^testing.T`
- `testing.expect` / `expect_value` / `expectf`
- 表驱动测试、边界值与错误路径
- `t.seed`、`set_fail_timeout`、`cleanup`
- 测试与内存 tracking allocator 的关系
- `odin test` 的常用编译期选项
- 测试驱动开发（红 → 绿 → 反思）

## 对应资料

- [Odin Docs — Running Tests](https://odin-lang.org/docs/testing/)
- `odin doc core:testing`
- 本项目的 `docs/testing.md`

## 这一章的特殊之处

其它章节让你填测试里的期望值；这一章让你**实现被测代码**。`mathx.odin`
里的四个函数只有契约注释和占位返回值，测试文件体现了契约：

1. 先读测试，理解行为；
2. 运行 `./koans 19` 看红色；
3. 实现函数直到绿色；
4. 想一想：测试覆盖了哪些边界？还缺什么？

这是测试驱动开发的常见节奏：**测试是规格**，实现是让规格成立。

## 怎么练

```sh
./koans 19
```

单独运行某个测试：

```sh
odin test lessons/19_testing \
  -define:ODIN_TEST_NAMES=lesson_19_testing.test_gcd
```

## 测试工具箱

```sh
# 运行当前目录的测试
odin test .

# 显示每个测试的内存报告
odin test . -define:ODIN_TEST_ALWAYS_REPORT_MEMORY=true

# 固定随机种子以复现失败
odin test . -define:ODIN_TEST_RANDOM_SEED=12345

# 输出 JSON 报告，供 CI 消费
odin test . -define:ODIN_TEST_JSON_REPORT=report.json

# 对多包项目运行所有 @(test)
odin test tests -all-packages

# 只跑失败测试（名称从上次输出复制）
odin test . -define:ODIN_TEST_NAMES=lesson_19_testing.test_gcd

# 关闭 fancy 进度条，适合 CI
odin test . -define:ODIN_TEST_FANCY=false
```

## 提示

- 一个测试只做一件事；失败信息会直接指向测试名，不要写 `test_everything`。
- 表驱动测试让“输入 → 期望”一眼可见，也方便加案例。
- 测试应该覆盖成功、边界和失败三类路径；空输入、负值、零值、超大值都值得考虑。
- 测试里不要依赖全局随机源；用 `t.seed` 创建局部生成器。
- 泄漏也是失败：本项目的 runner 启用了 `ODIN_TEST_FAIL_ON_BAD_MEMORY=true`。
- `cleanup` 只在测试崩溃、超时、信号等情况下才需要；普通资源用 `defer`。
- 测试不是越多越好；覆盖行为边界，而不是实现细节。

## 延伸

- 为 `clamp_percent` 增加一个表驱动案例，覆盖 `min(int)` / `max(int)`。
- 给 `gcd` 写一个性能基准（用 `Stopwatch` + 固定输入），观察不同算法的差异。
- 用 `-sanitize:address` 或 `-sanitize:thread` 构建有并发/内存 bug 的程序，看看工具报告。
