# Odin 测试完全指南

Odin 的测试是语言/编译器的一等功能：`@(test)` 过程、`^testing.T` 上下文、
`odin test` runner、每测试 allocator、随机种子、信号处理和进度报告都由
`core:testing` 提供。本指南覆盖日常测试写法与本项目用到的工具。

## 1. 最小测试

```odin
package example

import "core:testing"

@(test)
addition_works :: proc(t: ^testing.T) {
	testing.expect_value(t, 2 + 2, 4)
}
```

```sh
odin test .
```

要求：

- 过程带 `@(test)`；
- 恰好一个 `^testing.T` 参数；
- 返回值为空；
- 与测试包是同一 package（或使用 `-all-packages` 测试依赖包）。

`@(test)` 可在任意 `.odin` 文件，不要求 `_test.odin` 后缀。

## 2. 断言 API

| API | 用途 |
|---|---|
| `testing.expect(t, cond, msg)` | 布尔条件 |
| `testing.expectf(t, cond, fmt, args...)` | 带格式信息的布尔条件 |
| `testing.expect_value(t, got, want)` | 可比较类型；自动生成 got/want 信息 |
| `testing.fail(t)` | 直接失败 |
| `testing.fail_now(t, msg)` | 立即终止测试 |
| `testing.failed(t)` | 本测试是否已有失败 |

注意：

- `expect_value` 要求 `intrinsics.type_is_comparable(T)`；切片/map 需要自己写
  辅助断言（`slice.equal`）。
- 一个测试可以有多个断言；全部都会执行（`fail_now` 除外）。
- 失败不会 panic，会记录到测试 runner 并在结尾统一报告。
- `log.error` / `log.fatal` 也会让测试失败。

示例：切片断言

```odin
// loc 转发调用点，失败时报告测试中的调用行，而不是这个辅助函数。
expect_slice :: proc(t: ^testing.T, got: []$T, want: []T, loc := #caller_location) {
	testing.expectf(t, slice.equal(got, want), "expected %v, got %v", want, got, loc = loc)
}
```

## 3. 表驱动测试

```odin
@(test)
clamp_table :: proc(t: ^testing.T) {
	cases := [?]struct{ in, want: int }{
		{-1, 0}, {0, 0}, {50, 50}, {101, 100},
	}
	for c in cases {
		testing.expectf(t, clamp(c.in) == c.want,
			"clamp(%d) = %d, want %d", c.in, clamp(c.in), c.want)
	}
}
```

优点：输入/期望一目了然，新增案例成本低。配合 `t.seed` 可以写可复现的
随机测试。

## 4. 内存检查

每个测试默认在一个 tracking allocator 上运行。泄漏、double free 会被报告：

```
[WARN] < 1.00KiB/1.00KiB> < 1.00KiB> (0/1) :: pkg.test
       +++ leak 1.00KiB @ ... [file.odin:8:test()]
```

常用 define：

```sh
odin test . -define:ODIN_TEST_TRACK_MEMORY=false        # 关掉（不推荐）
odin test . -define:ODIN_TEST_ALWAYS_REPORT_MEMORY=true # 每个测试都输出报告
odin test . -define:ODIN_TEST_FAIL_ON_BAD_MEMORY=true   # 泄漏/坏释放=失败
```

测试结束时，测试线程的 allocator 会被整体清理，因此一个测试的泄漏不会污染
后续测试；但 `FAIL_ON_BAD_MEMORY` 会让该测试判失败。

`testing.expect_leaks(t, client_test, verifier)` 可以在一段客户端代码上共享
tracker，并由自定义 `verifier` 检查 `allocation_map`。

## 5. 随机、时间与超时

- `t.seed`：本轮共享随机种子。用 `rand.create_u64(t.seed)` 创建局部生成器，
  避免全局随机状态和不可复现失败。
- `-define:ODIN_TEST_RANDOM_SEED=n`：固定整轮种子。
- `testing.set_fail_timeout(t, 2*time.Second)`：看门狗；超时测试立即失败。
  每次调用都会重置计时器；`time.MAX_DURATION` 关闭。
- 测试默认并行运行；如果测试共享全局状态，用 `-define:ODIN_TEST_THREADS=1`
  固定单线程，或改写为无共享状态。

## 6. 资源清理

普通资源用 `defer`：

```odin
f, err := os.open(path)
if !testing.expect_value(t, err, nil) { return }
defer os.close(f)
```

`testing.cleanup` 只用于测试可能崩溃/超时/收到信号的情况——`defer` 在这种
情况下不会执行。cleanup 在 runner 主线程以更高权限运行，**绝不能**再失败、
panic 或非法访问内存。

```odin
testing.cleanup(t, proc(data: rawptr) {
	os.close((^os.File)(data))
}, f)
```

## 7. 运行部分测试与多包

```sh
# 只跑一个测试
odin test . -define:ODIN_TEST_NAMES=pkg.test_name

# 只跑多个（包名可选）
odin test . -define:ODIN_TEST_NAMES=test_a,test_b

# 失败后 runner 会给出可直接复制的命令
```

多包项目：

```odin
// tests/tests.odin
package tests

@(require) import "foo"
@(require) import "bar"
```

```sh
odin test tests -all-packages
```

## 8. 机器可读/CI 输出

```sh
odin test . \
  -define:ODIN_TEST_FANCY=false \
  -define:ODIN_TEST_TRACK_MEMORY=true \
  -define:ODIN_TEST_FAIL_ON_BAD_MEMORY=true \
  -define:ODIN_TEST_JSON_REPORT=report.json
```

常用 define 总结：

| Define | 默认 | 说明 |
|---|---|---|
| `ODIN_TEST_THREADS` | 0（自动） | 线程数 |
| `ODIN_TEST_TRACK_MEMORY` | true | 每测试 tracking allocator |
| `ODIN_TEST_FAIL_ON_BAD_MEMORY` | false | 泄漏/坏释放判失败 |
| `ODIN_TEST_ALWAYS_REPORT_MEMORY` | false | 总是输出内存报告 |
| `ODIN_TEST_NAMES` | "" | 只跑指定测试 |
| `ODIN_TEST_FANCY` | true | 动画进度条 |
| `ODIN_TEST_RANDOM_SEED` | 自动 | 固定种子 |
| `ODIN_TEST_LOG_LEVEL` | debug/info | 日志级别 |
| `ODIN_TEST_JSON_REPORT` | "" | JSON 报告路径 |
| `ODIN_TEST_GO_TO_ERROR` | false | 失败位置可被编辑器捕获 |

## 9. 测试设计建议

- 一个测试聚焦一个行为；表驱动覆盖多组输入。
- 覆盖成功、边界、错误三类路径；空输入、负值、零、最大/最小值。
- 先写测试再实现（TDD）；测试是契约，不是实现镜像。
- 断言消息包含实际输入，便于定位。
- 测试内存所有权和清理；泄漏应是失败。
- 用 `-sanitize:thread` 跑并发测试。
- 不要依赖测试执行顺序；不要共享可变全局状态。
- 随机测试固定种子，并记录种子。
- 对 I/O 使用临时目录，`defer` 删除文件。
- 性能基准用 `core:time.Stopwatch` 写独立程序；`odin test` 不是基准框架。

## 10. 本项目 runner

```sh
./koans              # 所有章节 + 进度
./koans next         # 下一章
./koans 19           # 单章
./koans project 01   # 项目测试
./koans doctor       # 环境检查
```

runner 对每章执行：

```sh
odin test <lesson> \
  -define:ODIN_TEST_FANCY=false \
  -define:ODIN_TEST_THREADS=1 \
  -define:ODIN_TEST_TRACK_MEMORY=true \
  -define:ODIN_TEST_FAIL_ON_BAD_MEMORY=true \
  -define:ODIN_TEST_LOG_LEVEL=error
```

它还会统计源码中的 `FILL_ME_IN` 标记，只有“测试全绿且无标记”才算完成。
