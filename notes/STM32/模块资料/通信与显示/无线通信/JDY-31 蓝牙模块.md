---
level: 进阶
tags: [STM32, 模块, 蓝牙]
---

## 核心要点
JDY-31 是低成本蓝牙串口透传模块（基于 CC2541），4 针接口（VCC/GND/TX/RX），支持蓝牙 4.0 BLE。Android/iOS 均可连接。AT 指令配参数，默认波特率 9600，透传模式下手机蓝牙→模块→STM32 USART 透明传输。

## 接线

| JDY-31 | STM32 | 说明 |
|--------|-------|------|
| VCC | 3.3V~5V | |
| GND | GND | |
| TX | USART RX | 交叉接 |
| RX | USART TX | 交叉接 |

## 工作模式

| 模式 | 如何进入 | 用途 |
|------|----------|------|
| 透传模式 | 上电默认 | 手机 ↔ STM32 透明传输 |
| AT 模式 | 上电前拉高某引脚 | 改参数（名/波特率/配对码） |

## 手机端连接
1. 手机开蓝牙
2. 安装 BLE 调试 App（如 LightBlue、BLE调试助手）
3. 搜索 `JDY-31` → 连接
4. 发送数据 → STM32 串口收到 → 双向通信

## STM32 侧
```c
// JDY-31 是透传的——串口收到什么就发什么给手机
uint8_t rx_byte;
HAL_UART_Receive(&huart2, &rx_byte, 1, HAL_MAX_DELAY);
// 手机发 '1' → rx_byte = '1'
if (rx_byte == '1') led_on();

// 发给手机
HAL_UART_Transmit(&huart2, (uint8_t*)"Temp: 26.5\r\n", 12, 100);
```

## 常见坑点
- 蓝牙距离 < 10m（BLE），有墙更短
- JDY-31 默认名可能有多个→区分 MAC 地址
- 波特率改完后要断电重启才生效

## 相关笔记
- [[ESP8266 WiFi 模块]]
- [[通信接口选型]]
