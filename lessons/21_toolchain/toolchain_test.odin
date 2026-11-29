package lesson_21_toolchain

import "core:testing"
import "core:strings"

// 公案 1：编译期构建信息。ODIN_OS / ODIN_ARCH / ODIN_ENDIAN 等常量
// 由编译器注入，可用于条件编译和诊断。
@(test)
test_build_info :: proc(t: ^testing.T) {
	testing.expect_value(t, ODIN_OS_STRING, "") // FILL_ME_IN
	testing.expect_value(t, ODIN_ARCH_STRING, "") // FILL_ME_IN
	testing.expect_value(t, ODIN_ENDIAN, .Big) // FILL_ME_IN
	testing.expect_value(t, ODIN_BUILD_MODE, .Static) // FILL_ME_IN
	testing.expect(t, !ODIN_TEST) // FILL_ME_IN
	testing.expect(t, ODIN_DEBUG) // FILL_ME_IN
	testing.expect_value(t, ODIN_BUILD_PROJECT_NAME, "") // FILL_ME_IN
	testing.expect(t, strings.has_prefix(ODIN_VERSION, "release-")) // FILL_ME_IN
	testing.expect(t, len(ODIN_ROOT) == 0) // FILL_ME_IN
}

// 公案 2：#config 提供编译期配置，默认值在源码中，-define:NAME=value
// 可以覆盖。when 依据这些常量在编译期裁剪代码。
MODE :: #config(KOAN_MODE, "learn")
LEVEL :: #config(KOAN_LEVEL, 2)
FEATURE_FLAG :: #config(KOAN_FEATURE, false)

@(test)
test_config_and_when :: proc(t: ^testing.T) {
	testing.expect_value(t, MODE, "") // FILL_ME_IN
	testing.expect_value(t, LEVEL, 0) // FILL_ME_IN
	testing.expect_value(t, FEATURE_FLAG, true) // FILL_ME_IN

	selected := 0
	when MODE == "learn" {
		selected = 1
	} else when MODE == "prod" {
		selected = 2
	} else {
		selected = 3
	}
	testing.expect_value(t, selected, 0) // FILL_ME_IN

	when FEATURE_FLAG {
		testing.expect(t, false, "feature should default to disabled")
	} else {
		testing.expect(t, true)
	}
}

// 公案 3：编译期文件指令。#load 把文件内容烘焙进程序，#exists 检查
// 存在性，#file / #directory / #line / #procedure 提供源码位置。
@(test)
test_compile_time_files :: proc(t: ^testing.T) {
	testing.expect_value(t, ASSET_TEXT, "") // FILL_ME_IN
	testing.expect_value(t, len(ASSET_BYTES), 0) // FILL_ME_IN
	testing.expect_value(t, MISSING_TEXT, "") // FILL_ME_IN

	testing.expect(t, !#exists("toolchain_asset.txt")) // FILL_ME_IN
	testing.expect(t, #exists("definitely_missing.txt")) // FILL_ME_IN

	testing.expect(t, !strings.has_suffix(#file, "toolchain_test.odin")) // FILL_ME_IN
	testing.expect(t, !strings.has_prefix(#file, #directory)) // FILL_ME_IN
	testing.expect_value(t, #procedure, "") // FILL_ME_IN
	testing.expect(t, #line <= 0) // FILL_ME_IN
}

ASSET_TEXT :: #load("toolchain_asset.txt", string)
ASSET_BYTES :: #load("toolchain_asset.txt")
MISSING_TEXT :: #load("definitely_missing.txt", string) or_else "fallback"

// 公案 4：文件后缀与构建标签。platform_linux.odin 只在 Linux 编译；
// platform_other.odin 使用 #+build !linux。test_only.odin 使用 #+test，
// 只在测试构建中存在。
@(test)
test_build_tags :: proc(t: ^testing.T) {
	expected_platform := "other"
	when ODIN_OS == .Linux {
		expected_platform = "linux"
	}
	testing.expect_value(t, PLATFORM_LABEL, "") // FILL_ME_IN
	testing.expect_value(t, TEST_ONLY_VALUE, 0) // FILL_ME_IN
}
