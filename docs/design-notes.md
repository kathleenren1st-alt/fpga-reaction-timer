# 设计说明

## 时间基准与参数

全部时序模块由 `clk` 驱动，`tick_1ms` 是计数使能，不是新的时钟域。默认时钟 50 MHz、分频终值 49999，即每 1 ms 产生一个时钟周期宽的脉冲。

| 顶层参数 | 默认值 | 作用与范围 |
| --- | --- | --- |
| `DIV_COUNT_MAX` | 49999 | 分频终值，16 位计数器要求 0–65535 |
| `WAIT_BASE_MS` | 1000 | 最短等待 tick 数，必须为正 |
| `WAIT_STEP_MS` | 1000 | 四档之间的间隔；最大目标不应超过 13 位的 8191 |
| `SCAN_BIT` | 15 | 扫描计数高位，需至少为 1 |

等待目标为 `WAIT_BASE_MS + k × WAIT_STEP_MS`，其中 `k` 为 0–3。等待计数与反应计数共享连续运行的 tick，开始时不重置分频相位，因此计数分辨率不等于绝对时间精度。

数码管 `seg[6:0] = abcdefg`，段选和位选均低电平有效。默认 `SCAN_BIT=15` 时完整扫描一帧约 1.31 ms，约 763 Hz。BCD 转换输入由反应计数器限制在 0–9999；直接复用显示模块时应保持这一范围。

## 管脚映射

以下映射直接来自原工程 `top_constraints.ucf`。所有端口使用 LVCMOS33；时钟约束周期为 20 ns。

| 端口 | 板载资源 | FPGA 管脚 |
| --- | --- | --- |
| clk | MCLK | B8 |
| reset | SW0 | P11 |
| start | BTN0 | G12 |
| react | BTN1 | C11 |
| go_led | LD0 | M5 |
| fail_led | LD1 | M11 |
| an[0], an[1], an[2], an[3] | AN0–AN3 | F12, J12, M13, K14 |
| seg[6], seg[5], seg[4] | a, b, c | L14, H12, N14 |
| seg[3], seg[2], seg[1], seg[0] | d, e, f, g | N11, P12, L13, M12 |

## 原实验波形

图片提取自用户提供的报告，是原实验记录；未在本次整理中重新生成。旧截图可能对应开发过程中的不同版本，例如随机等待截图中的计数器位宽与当前 RTL 不完全一致，应以当前源码为准。

### 毫秒使能

仿真使用 `COUNT_MAX=4`，每 5 个时钟周期产生一次 tick。

![时钟分频波形](images/clock-divider.png)

### 等待过程

开始后保存目标值，按 tick 累加，到达目标后输出单周期 `wait_done`。

![随机等待波形](images/random-wait.png)

### 状态控制

WAIT 中 REACT 优先于 `wait_done`；同时到达时判为抢跑。RESULT 保持成绩，FAIL 清零成绩。

![状态机波形](images/reaction-fsm.png)

### 反应计数

计数仅在 `reaction_enable && tick_1ms` 时增加；`reaction_clear` 优先于计数使能。

![反应计数波形](images/reaction-counter.png)

### 数码管显示

原 Testbench 依次提供 237、1584、9999，扫描四个位选。

![数码管波形](images/sevenseg-display.png)

## 调试经验

原报告记录了两类问题：在 `always` 块内赋值的信号应使用适当的变量类型；数码管显示异常也可能来自 UCF 未正确关联。仓库中保留最终的 `reg` 声明及有效管脚约束。修改显示逻辑前，应先核对段序、有效电平和 UCF 是否实际参与实现。
