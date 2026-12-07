# 作业 4a · 输出九九乘法表

`table.asm` 从第 9 行起倒序打印三角乘法表。

## 调试记录与复现

在 `show_cell` 入口观察 BL 和 BH，执行 `MUL BH` 后检查 AX。核对全部 45 项并检查调用前后 BX。

## 学习笔记

C 版 `show_cell` 中的 `IMUL` 计算积，主函数用 `CALL` 将每一对因子交给过程。
