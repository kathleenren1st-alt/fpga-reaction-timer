# 原工程实现记录

以下数据摘自用户提供的 reaction_test.zip 中的原始 ISE 报告，属于历史构建记录。本次整理没有重新运行 ISE，也没有重新上板测试；文件路径或工程设置调整后仍应重新综合与实现。

| 来源 | 项目 | 记录 |
| --- | --- | --- |
| top.syr | 综合错误 | 0 |
| top.syr | 综合警告 | 9，包含未使用信号及常量位裁剪 |
| top.syr | 综合 Slices | 144 / 960 |
| top.syr | Slice Flip Flops | 73 / 1920 |
| top.syr | 四输入 LUT | 263 / 1920 |
| top.par | 实现 Slices | 146 / 960 |
| top.par | IOB | 17 / 83 |
| top.par | 布局、布线 | 完成，无错误，最终 0 unrouted |
| top.twr | 时钟约束 | 20 ns，50 MHz |
| top.twr | 时序错误 | 0，All constraints were met |
| top.twr | Minimum period | 8.200 ns（原工具报告统计值） |

实验报告描述了下载至 Basys2 后完成正常反应、抢跑判定和重复测试。此处保留该实验记录；未提供实物照片或演示视频，不将其作为本次独立复测结果。
