---
level: 入门
tags: [STM32, GPIO, 基础]
---

## 核心要点
GPIO 是最基础的外设——控制引脚的高低电平。输入模式读外部信号；输出模式驱动 LED/继电器等。STM32F1 的 GPIO 支持 8 种模式。

## 8 种模式

| 模式 | 用途 | 配置 |
|------|------|------|
| 推挽输出（PP） | 驱动 LED、继电器 | `Output Push Pull` |
| 开漏输出（OD） | I2C、线与 | `Output Open Drain` |
| 复用推挽 | UART TX、SPI SCK | `Alternate Function Push Pull` |
| 复用开漏 | I2C SDA/SCL | `Alternate Function Open Drain` |
| 浮空输入 | 按键（需外部上下拉） | `Input` |
| 上拉输入 | 按键（默认高电平） | `Input` + Pull-up |
| 下拉输入 | 按键（默认低电平） | `Input` + Pull-down |
| 模拟输入 | ADC | `Analog` |

## HAL 操作

```c
// 输出
HAL_GPIO_WritePin(GPIOB, GPIO_PIN_0, GPIO_PIN_SET);   // PB0 = 1
HAL_GPIO_WritePin(GPIOB, GPIO_PIN_0, GPIO_PIN_RESET); // PB0 = 0
HAL_GPIO_TogglePin(GPIOB, GPIO_PIN_0);                // PB0 翻转

// 输入
GPIO_PinState state = HAL_GPIO_ReadPin(GPIOA, GPIO_PIN_1);
if (state == GPIO_PIN_SET) { /* PA1 为高 */ }
```

## 寄存器直操作（更快）

```c
GPIOB->ODR |=  (1 << 0);   // PB0 = 1
GPIOB->ODR &= ~(1 << 0);   // PB0 = 0
GPIOB->BSRR = (1 << 0);    // PB0 = 1（原子操作，不改变其他位）
GPIOB->BRR  = (1 << 0);    // PB0 = 0（原子操作）
```

## CubeMX 配置
1. Pinout → 点击引脚 → 选择功能（GPIO_Output/GPIO_Input）
2. System Core → GPIO → 配置 Pull-up/Pull-down、Speed（默认 High）
3. 用户标签（User Label）取名方便代码引用

## 常见坑点
- 开漏输出不加上拉 → 引脚一直低电平
- PB3/PB4 是 JTAG 引脚，默认被占用→先用 CubeMX SYS 关掉 JTAG
- 输出速度设太高 → EMI 问题（一般 Medium 够用）

## 相关笔记
- [[外部中断与 NVIC]]
- [[C语言基础]]
