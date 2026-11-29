# Lab 02 · 包、导入与可见性

```
app/
├── main.odin          package main
└── greeting/
    └── greeting.odin  package greeting
```

## 实验

```sh
cd labs/02_packages/app
odin run .
odin check .
odin doc .            # 查看 main 包文档
odin doc greeting     # 查看子包文档
```

## 观察

- `import "greeting"` 导入当前目录下的 `greeting/` 子包。
- 导出名字必须首字母大写；`@(private)` 可以显式限制到包或文件。
- 包名（`package greeting`）与导入路径最后一段不必相同，但应保持一致。
- 一个目录只能有一个 package 名；不同目录可以是同名包。

## 练习

1. 在 `greeting` 中增加 `Farewell` 过程，调用它。
2. 移除 `VERSION` 的导出（改成小写），观察编译错误。
3. 给 `Hello` 加 `@(require_results)`，试试不接返回值会怎样。
