#+test
package lesson_21_toolchain

// 这个文件只在 `odin test` 时被编译；`odin build` / `odin run` 看不到它。
TEST_ONLY_VALUE :: 123
