---
level: 进阶
tags: [STM32, 硬件, F4]
---

## 核心要点
STM32F407VET6 是 Cortex-M4 内核的高性能 MCU，带 FPU（硬件浮点）和 DSP 指令。与 F103 的主要区别：主频翻倍、Flash/SRAM 大幅增加、外设更多。LQFP100 封装。

## 关键参数

| 参数    | F103C8T6  | F407VET6            |
| ----- | --------- | ------------------- |
| 内核    | Cortex-M3 | **Cortex-M4 + FPU** |
| 主频    | 72MHz     | **168MHz**          |
| Flash | 64KB      | **512KB**           |
| SRAM  | 20KB      | **192KB**           |
| GPIO  | 37        | 82                  |
| USART | 3         | 4+2(UART)           |
| SPI   | 2         | 3                   |
| I2C   | 2         | 3                   |
| ADC   | 2×12-bit  | 3×12-bit            |
| USB   | 1         | 2 (FS+HS)           |
| SDIO  | ❌         | ✅                   |
| 以太网   | ❌         | ✅                   |

## 何时用 F407
- 需要浮点运算（姿态解算、FFT、滤波）
- 需要大量 SRAM（图像处理、大 buffer）
- 需要以太网/SDIO/高速 USB
- F103 跑不下的复杂应用

## 注意事项
- HAL 库不同：STM32Cube_FW_F4 系列
- 时钟树更复杂：PLL 有多级
- 供电：部分引脚需要 VCAP 电容
- 启动文件：`startup_stm32f407xx.s`

## 相关笔记
- [[STM32F103C8T6]]
- [[STM32F407ZGT6]]
