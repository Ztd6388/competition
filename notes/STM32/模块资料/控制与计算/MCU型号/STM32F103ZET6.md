---
tags: [STM32, MCU, F103]
source: "I题 非接触式控制盘"
date: 2026-06-25
---

## 核心要点
STM32F103ZET6 是 F103 高容量系列旗舰，LQFP144 封装，512KB Flash + 64KB SRAM。相比 C8T6（LQFP48, 64KB/20KB），引脚多 3 倍、Flash 大 8 倍、SRAM 大 3 倍，适合需要 FSMC 并口 LCD、多路传感器、大代码量的复杂项目。

## 关键参数

| 参数 | ZET6 | C8T6（对比） |
|------|------|-------------|
| 封装 | LQFP144 | LQFP48 |
| Flash | 512 KB | 64 KB |
| SRAM | 64 KB | 20 KB |
| GPIO | 112 | 37 |
| 定时器 | 8 个（2×高级+4×通用+2×基本） | 4 个（1×高级+3×通用） |
| FSMC | ✅ 有 | ❌ 无 |
| SDIO | ✅ 有 | ❌ 无 |
| 主频 | 72MHz | 72MHz |
| ADC | 3 个（21 通道） | 2 个（10 通道） |
| 工作电压 | 2.0~3.6V | 同 |

## 实际项目配置（I 题 非接触式控制盘）

| 外设 | 实例 | 引脚 | 用途 |
|------|------|------|------|
| TIM1_CH1 | 高级定时器 | PA8 | 40kHz PWM 超声发射 |
| TIM2_CH1 | 通用定时器 | PA0 | 输入捕获 回波检测 |
| TIM3_CH1 | 通用定时器 | PA6 | 1kHz PWM 电机调速 |
| ADC1_IN1 | 12位 ADC | PA1 | 风扇电压采样（1:4 分压） |
| I2C1 | — | PB6/PB7 | OLED SSD1306 |
| FSMC | Bank1 NE1 | PD0~15 + PE7~15 | 4.3" NT35510 LCD 16-bit 并口 |
| EXTI0~3 | — | PE0~PE3 | S1~S4 光电开关手势检测 |
| GPIO | — | PB0/PB1 | TB6612 IN1/IN2 方向 |
| GPIO | — | PE5/PB5 | LED 指示灯 |
| GPIO | — | PG0/PG1 | LCD RST/BL |
| GPIO | — | PD11 | LCD RS（软件控制） |

## 时钟树
HSE 8MHz → PLL×9 = 72MHz SYSCLK → AHB=72M, APB1=36M, APB2=72M, ADC/6=12MHz

## C8T6 → ZET6 移植注意事项
- FSMC 引脚固定，不可随意更换——先查数据手册 FSMC 引脚映射再分配
- 144 脚芯片有 GPIOF/GPIOG，C8T6 没有
- ADC 通道和定时器通道数量大幅增加，多外设可避免资源冲突
- CubeMX 生成代码时注意 `STM32F103xE` 宏定义（非 `STM32F103x8`）

## 常见坑点
- FSMC 初始化必须在 GPIO 时钟开启后、其他外设之前
- LQFP144 焊接检查：PA8/PA11/PA12 等 USB 相关引脚焊连会导致系统不启动
- ZET6 的 `PC13`（RTC 输出）驱动能力极弱，不适合驱动 LED

## 相关笔记
- [[STM32F103C8T6]]
- [[战舰V3 开发板综合]]
- [[FSMC 接口配置]]
- [[SPL 标准库使用指南]]
- [[时钟树配置]]
