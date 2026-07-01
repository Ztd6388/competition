---
level: 速查
tags: [STM32, 速查]
---

# STM32 引脚功能速查

## STM32F103C8T6 关键引脚

| 引脚 | 功能 | 复用 | 注意事项 |
|------|------|------|----------|
| PA0 | GPIO / ADC_IN0 / WKUP | TIM2_CH1 | Standby 唤醒引脚 |
| PA1 | GPIO / ADC_IN1 | TIM2_CH2 | |
| PA2 | GPIO / ADC_IN2 / USART2_TX | TIM2_CH3 | |
| PA3 | GPIO / ADC_IN3 / USART2_RX | TIM2_CH4 | |
| PA4 | GPIO / ADC_IN4 / SPI1_NSS | | |
| PA5 | GPIO / ADC_IN5 / SPI1_SCK | | |
| PA6 | GPIO / ADC_IN6 / SPI1_MISO | TIM3_CH1 | |
| PA7 | GPIO / ADC_IN7 / SPI1_MOSI | TIM3_CH2 | |
| PA8 | GPIO / USART1_CK | TIM1_CH1 | |
| PA9 | GPIO / **USART1_TX** | TIM1_CH2 | 常用串口 TX |
| PA10 | GPIO / **USART1_RX** | TIM1_CH3 | 常用串口 RX |
| PA11 | GPIO / USART1_CTS / USB_DM | |
| PA12 | GPIO / USART1_RTS / USB_DP | |
| **PA13** | **SWDIO** | GPIO | 调试接口，可用作 GPIO 但需关 JTAG |
| **PA14** | **SWCLK** | GPIO | 调试接口 |
| PA15 | GPIO / SPI1_NSS | TIM2_CH1_ETR | 默认 JTDI，关 JTAG 后当 GPIO |

| PB0 | GPIO / ADC_IN8 | TIM3_CH3 | |
| PB1 | GPIO / ADC_IN9 | TIM3_CH4 | |
| PB2 | GPIO / BOOT1 | | 启动选择 |
| PB3 | GPIO / SPI1_SCK | TIM2_CH2 | 默认 JTDO，关 JTAG 后可用 |
| PB4 | GPIO / SPI1_MISO | TIM3_CH1 | 默认 JNTRST |
| PB5 | GPIO / SPI1_MOSI | TIM3_CH2 | |
| **PB6** | GPIO / **I2C1_SCL** | TIM4_CH1 | 常用 I2C |
| **PB7** | GPIO / **I2C1_SDA** | TIM4_CH2 | 常用 I2C |
| PB8 | GPIO / I2C1_SCL(Remap) | TIM4_CH3 | I2C1 重映射 |
| PB9 | GPIO / I2C1_SDA(Remap) | TIM4_CH4 | I2C1 重映射 |
| PB10 | GPIO / I2C2_SCL | TIM2_CH3 | |
| PB11 | GPIO / I2C2_SDA | TIM2_CH4 | |
| PB12 | GPIO / SPI2_NSS | | |
| PB13 | GPIO / **SPI2_SCK** | | LCD / W25Q |
| PB14 | GPIO / SPI2_MISO | | |
| PB15 | GPIO / **SPI2_MOSI** | | LCD / W25Q |

| **PC13** | GPIO | | 板载 LED（Blue Pill） |
| PC14 | OSC32_IN | | LSE 晶振 |
| PC15 | OSC32_OUT | | LSE 晶振 |

## 常驻占用的引脚

| 引脚 | 用途 | 释放方法 |
|------|------|----------|
| PA13, PA14 | SWD 调试 | 不要占（除非 IO 真不够） |
| PA15, PB3, PB4 | JTAG | SYS → Debug: Serial Wire（关 JTAG） |
| PC14, PC15 | LSE | 不用 RTC 就当 GPIO |

## 通信接口默认引脚

| 外设 | 默认引脚 | 备选 |
|------|----------|------|
| USART1_TX/RX | PA9 / PA10 | PB6 / PB7（Remap） |
| I2C1_SCL/SDA | PB6 / PB7 | PB8 / PB9（Remap） |
| SPI1_SCK/MOSI/MISO | PA5 / PA7 / PA6 | |
| SPI2_SCK/MOSI/MISO | PB13 / PB15 / PB14 | |

## 相关笔记
- [[STM32索引]] — STM32 知识库导航
