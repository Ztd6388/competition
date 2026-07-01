---
level: 进阶
tags: [STM32, 硬件, F4]
---

## 与 VET6 的差异
STM32F407ZGT6 是 F407 系列的旗舰型号，封装更大、Flash 和 SRAM 更多。

| 参数 | F407VET6 | F407ZGT6 |
|------|----------|----------|
| Flash | 512KB | **1MB** |
| SRAM | 192KB | **192KB** |
| 封装 | LQFP100 | LQFP144 |
| GPIO | 82 | **114** |
| FSMC | ❌ | ✅（外扩 SRAM/NOR/NAND） |

## 何时用 ZGT6
- 需要外扩 SRAM（通过 FSMC）驱动大屏
- Flash ≥ 1MB 需求（大固件/字库/图片）
- 引脚 ≥ 100 需求
- STM32F4 旗舰开发板（正点原子探索者）

## 常见开发板
- 正点原子探索者 F4（主控 F407ZGT6）
- 外扩 1MB SRAM + 16MB SPI Flash

其余与 [[STM32F407VET6]] 相同。

## 相关笔记
- [[STM32F103C8T6]]
- [[STM32F407VET6]]
