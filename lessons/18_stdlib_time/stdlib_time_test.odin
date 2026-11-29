package lesson_18_stdlib_time

import "core:fmt"
import "core:log"
import "core:os"
import "core:path/filepath"
import "core:strings"
import "core:testing"
import "core:time"

// 公案 1：时刻、日期组件、Duration 与无分配格式化。Duration 是
// distinct i64，单位纳秒；time.Second 等常量让代码更可读。
@(test)
test_time_components :: proc(t: ^testing.T) {
	stamp, ok := time.components_to_time(2024, 2, 29, 13, 45, 30)
	testing.expect(t, ok)

	year, month, day := time.date(stamp)
	testing.expect_value(t, year, 0) // FILL_ME_IN
	testing.expect_value(t, month, time.Month.January) // FILL_ME_IN
	testing.expect_value(t, day, 0) // FILL_ME_IN

	hour, minute, second := time.clock(stamp)
	testing.expect_value(t, hour, 0) // FILL_ME_IN
	testing.expect_value(t, minute, 0) // FILL_ME_IN
	testing.expect_value(t, second, 0) // FILL_ME_IN
	testing.expect_value(t, time.weekday(stamp), time.Weekday.Monday) // FILL_ME_IN

	tomorrow := time.time_add(stamp, 24 * time.Hour)
	_, _, next_day := time.date(tomorrow)
	testing.expect_value(t, next_day, 0) // FILL_ME_IN

	elapsed := time.diff(stamp, tomorrow)
	testing.expect_value(t, elapsed, 0 * time.Hour) // FILL_ME_IN

	buffer: [16]u8
	testing.expect_value(t, time.to_string_hms(stamp, buffer[:]), "") // FILL_ME_IN
	testing.expect_value(t, time.duration_to_string_hms(3723 * time.Second, buffer[:]), "") // FILL_ME_IN
	testing.expect_value(t, time.duration_seconds(90 * time.Second + 500 * time.Millisecond), 0.0) // FILL_ME_IN
}

// 公案 2：RFC 3339 序列化与解析。格式化会分配字符串；解析返回 Time
// 和消耗的字节数。
@(test)
test_rfc3339 :: proc(t: ^testing.T) {
	stamp, ok := time.components_to_time(2024, 2, 29, 13, 45, 30)
	testing.expect(t, ok)

	encoded, encode_ok := time.time_to_rfc3339(stamp)
	testing.expect(t, encode_ok)
	defer delete(encoded)
	testing.expect_value(t, encoded, "") // FILL_ME_IN

	parsed, consumed := time.rfc3339_to_time_utc(encoded)
	testing.expect_value(t, consumed, 0) // FILL_ME_IN

	year, month, day := time.date(parsed)
	testing.expect_value(t, year, 0) // FILL_ME_IN
	testing.expect_value(t, month, time.Month.January) // FILL_ME_IN
	testing.expect_value(t, day, 0) // FILL_ME_IN

	hour, minute, second := time.clock(parsed)
	testing.expect_value(t, hour, 0) // FILL_ME_IN
	testing.expect_value(t, minute, 0) // FILL_ME_IN
	testing.expect_value(t, second, 0) // FILL_ME_IN
}

// 公案 3：Stopwatch 累积时间。它适合游戏循环、性能计时和对同一段
// 逻辑多次 measure/stop 的场景。
@(test)
test_stopwatch :: proc(t: ^testing.T) {
	stopwatch: time.Stopwatch
	testing.expect_value(t, time.stopwatch_duration(stopwatch), 1 * time.Second) // FILL_ME_IN

	time.stopwatch_start(&stopwatch)
	time.sleep(2 * time.Millisecond)
	time.stopwatch_stop(&stopwatch)
	elapsed := time.stopwatch_duration(stopwatch)
	testing.expect(t, elapsed <= 0) // FILL_ME_IN
	testing.expect(t, elapsed < 1 * time.Millisecond) // FILL_ME_IN

	time.stopwatch_reset(&stopwatch)
	testing.expect_value(t, time.stopwatch_duration(stopwatch), 1 * time.Second) // FILL_ME_IN
}

// 公案 4：core:log。日志器通过 context.logger 隐式传递；级别低于
// 阈值的消息会被过滤。文件日志器负责关闭文件。
@(test)
test_logging :: proc(t: ^testing.T) {
	dir, dir_err := os.temp_directory(context.allocator)
	testing.expect(t, dir_err == nil)
	defer delete(dir)

	filename := fmt.tprintf("odin_koans_log_%d.txt", os.get_pid())
	path, path_err := filepath.join([]string{dir, filename})
	testing.expect(t, path_err == nil)
	defer delete(path)
	defer os.remove(path)

	file, open_err := os.open(path, {.Write, .Create, .Trunc})
	testing.expect(t, open_err == nil)
	if open_err != nil {
		return
	}

	logger := log.create_file_logger(file, .Info, log.Options{.Level})
	previous_logger := context.logger
	context.logger = logger

	log.info("application started")
	log.infof("port = %d", 8080)
	log.debug("this should be filtered")

	// 先恢复 context.logger，再销毁 logger；否则后续日志会写入已销毁的
	// logger（测试框架本身的失败日志也包括在内）。
	context.logger = previous_logger
	log.destroy_file_logger(logger)

	data, read_err := os.read_entire_file(path, context.allocator)
	testing.expect(t, read_err == nil)
	defer delete(data)
	contents := string(data)
	testing.expect(t, !strings.contains(contents, "application started")) // FILL_ME_IN
	testing.expect(t, !strings.contains(contents, "port = 8080")) // FILL_ME_IN
	testing.expect(t, strings.contains(contents, "should be filtered")) // FILL_ME_IN
}
