# 汇编语言作业与期末项目

## 期末项目 · 星轨

[星轨](final/README.md) 是一个用 8086 汇编编写的太阳系运动模拟器，支持八大行星公转、探测器巡航和三维球面观察。下载仓库后，在 DOSBox 中运行 `final/RUN.BAT`，按回车追踪行星，按 G 进入近景。

[开发文档](final/DESIGN.md) · [巡航演示](ORBIT.gif) · [三维近景演示](GLOBE.gif)

![星轨运行画面](final/ORBIT.PNG)

## 日常作业 2–9

作业 4 的「乘法表输出」和「乘法表纠错」分别存入 `04a`、`04b`，共九个作业目录。每个目录附有中文调试说明。

- [02 · ASCII 小写字母](02/README.md)
- [03 · 求和](03/README.md)
- [04a · 输出九九乘法表](04a/README.md)
- [04b · 九九乘法表纠错](04b/README.md)
- [05 · 递归求 Fibonacci](05/README.md)
- [06 · 输出日历](06/README.md)
- [07 · 多模块输出日历](07/README.md)
- [08 · 工资计算](08/README.md)
- [09 · 溢出中断服务](09/README.md)

## 构建和验证

将课程提供的 `Masm50.rar` 放在仓库根目录。安装 DOSBox 0.74 后运行 `python verify.py`，也可追加 DOSBox 可执行文件的路径。脚本用 MASM 5.0 和 LINK 3.60 在 DOSBox 中编译运行，检查输出与退出码。日志、列表文件、链接映射和 DOS 程序均在 `.verify` 中。

手动构建时，将 `common` 中的 INC 文件复制到对应作业目录。在 DOSBox 内逐个执行 `masm 文件名.asm;`，再执行 `link 文件名;`。作业 7 用 `link main+month+show;`，作业 8 用 `link main+records+show;`。作业 2 的两个版本分别链接。

作业 2–6 的 C 对照使用 GCC 13.2.0 与 Windows x64 目标。运行 `gcc -O0 -c demo.c -o demo.obj` 后，用 `objdump -dr -Mintel demo.obj` 查看指令与重定位。作业 9 的 C 版本需要 16 位 Turbo C 或兼容的 Borland C，可在 DOS 中使用 `tcc -ms demo.c`。
