# FPGA Reaction Timer

基于 **Basys2 / Spartan-3E** 的反应速度测试仪课程项目，使用 Verilog HDL 实现随机等待、抢跑检测、毫秒计时与四位七段数码管显示。

Verilog course project on a Digilent Basys2 board: variable waiting time, false-start detection, and a four-digit reaction-time display in milliseconds.

## 功能与操作

1. 将 SW0 置为 1，保持至少一个时钟周期后回到 0，复位系统。
2. 按 START（BTN0）开始测试，等待 GO 灯。
3. GO（LD0）亮后按 REACT（BTN1），数码管显示本次反应时间，单位 ms。
4. 提前按 REACT 会进入 FAIL，LD1 点亮，本次成绩清零。
5. 成绩显示或 FAIL 状态下，可再次按 START 开始下一轮。

默认从 **1、2、3、4 秒**四档等待时间中选择；使用自由运行的 2 位计数器在开始时采样，结果依赖按键时刻，并非真随机数。反应计数范围为 **0–9999 ms**，达到 9999 后保持。1 ms 是计数分辨率，未进行测量精度标定。

## 硬件与工具

| 项目 | 配置 |
| --- | --- |
| 开发板 | Digilent Basys2 |
| FPGA | XC3S100E-4CP132 / Spartan-3E |
| 板载时钟 | 50 MHz（需确认板上时钟设置） |
| 设计与实现 | Xilinx ISE Design Suite 14.7 |
| 原实验仿真 | ISim |
| 下载工具 | Digilent Adept |

## 模块设计

![原实验报告系统框图](docs/images/architecture.png)

| 模块 | 实现 |
| --- | --- |
| `top` | 连接五个子模块，保留参数化仿真接口 |
| `clock_divider` | 每 50000 个系统时钟产生一个单周期 tick，作为 1 ms 计数使能 |
| `random_wait` | 采样自由运行计数器，选择等待档位，完成时输出单周期脉冲 |
| `reaction_fsm` | 控制 IDLE、WAIT、GO、RESULT、FAIL 五个状态 |
| `reaction_counter` | GO 时计数，RESULT 时保持，9999 饱和 |
| `sevenseg_display` | Double Dabble 二进制转 BCD，动态扫描四位显示 |

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> WAIT: start
    WAIT --> FAIL: react（优先）
    WAIT --> GO: wait_done 且无 react
    GO --> RESULT: react
    RESULT --> WAIT: start
    FAIL --> WAIT: start
```

同步高电平复位可从任意状态返回 IDLE。GO 灯只在 GO 状态点亮，反应后熄灭并保持成绩。

## 仓库结构

```text
rtl/           6 个可综合 Verilog 模块
sim/           6 个原实验 Testbench
constraints/   Basys2 UCF 管脚与 20 ns 时钟约束
ise/           整理后的 ISE 14.7 工程
scripts/       可选 Icarus Verilog 仿真运行脚本
docs/          设计说明、实现记录与原报告图片
```

## 在 ISE 中重建

1. 将仓库放在较短的英文路径下，打开 `ise/reaction_timer.xise`。
2. 确认器件是 `Spartan3E / xc3s100e / cp132 / -4`，Implementation 顶层为 `top`。
3. 确认 6 个 `rtl/*.v` 用于综合；`sim/*_tb.v` 仅用于行为仿真。已从工程中移除原 Testbench 的 Implementation 关联。
4. 确认 `constraints/basys2.ucf` 已加入实现工程。原工程另有一个空 UCF，整理时已移除。
5. 依次执行 **Synthesize - XST → Implement Design → Generate Programming File**，再用 Adept 下载新生成的 `top.bit`。

若工程无法直接打开，可新建相同器件的 ISE 工程，添加 `rtl/` 下全部源文件和该 UCF，以 `top` 为顶层。不要将仿真顶层用于综合。

## 仿真

在 ISE 的 Simulation 视图中选择 `sim/` 内任一个 Testbench，运行 Behavioral Simulation。`top_tb` 展示正常反应和抢跑两条路径。原 Testbench 使用较小参数压缩时间，因此其波形横轴不代表硬件上的真实等待时长。

安装 Icarus Verilog 并将 `iverilog`、`vvp` 加入 PATH 后，也可运行：

```powershell
python scripts/run_sim.py
python scripts/run_sim.py --bench top_tb
```

脚本对每个 Testbench 指定独立仿真顶层，并以非交互模式处理原有 `$stop`。这些 Testbench 主要用于观察波形，**没有自动断言**；编译和运行成功不能代替功能检查。本次整理环境没有可用的 ISE / Icarus Verilog，未重新执行 HDL 仿真或上板测试。

原报告中的状态机波形：

![原报告状态机仿真](docs/images/reaction-fsm.png)

更多模块波形见 [设计说明](docs/design-notes.md)，原工程时序与资源记录见 [实现结果](docs/implementation-results.md)。原 ISE 报告记载 50 MHz 时钟约束满足，最终布线无错误。

## 当前版本与后续改进

当前 RTL 直接使用按键输入，尚未实现独立的输入同步、消抖与边沿检测。实际按键可能抖动；异步输入也需要同步处理。长按 START 在快速完成一轮测试后可能立即触发下一轮。可将这些输入处理作为后续迭代。

后续还可增加最佳成绩、多次平均值、更丰富的伪随机等待策略，以及带断言的回归仿真。

## 项目来源

整理自本人课程实验代码 `reaction_test.zip` 及配套实验报告。报告文件名含“数字钟”，但正文与源码实际实现反应速度测试仪，因此仓库采用 `fpga-reaction-timer` 命名。本次整理保留原 HDL 逻辑，清理乱码注释与工程生成文件，调整工程文件路径，并补充文档。未将原 Word 报告及其元数据直接公开。

未指定开源许可证；如需授权他人复用，可由作者后续选择许可证。
