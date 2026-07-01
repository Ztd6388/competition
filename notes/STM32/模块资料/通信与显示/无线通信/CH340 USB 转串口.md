---
level: 进阶
tags: [STM32, 模块, USB]
---

## 核心要点
CH340 是 USB 转 TTL 串口芯片，将电脑 USB 转为 UART 与 STM32 通信。CH340G/C/E 各版本兼容，驱动自动安装（Win10）。3.3V/5V 兼容。竞赛必备——用于串口打印调试、ISP 下载。

## 接线（CH340 模块 → STM32）

| CH340 | STM32 | 说明 |
|-------|-------|------|
| VCC | 3.3V/5V | 可选，模块可自供电 |
| GND | GND | 必须共地 |
| TXD | USART RX | PC→STM32 |
| RXD | USART TX | STM32→PC |

> CH340 TXD 接 STM32 RX，CH340 RXD 接 STM32 TX（交叉接）。

## 驱动安装
- Win10 自动识别
- 手动下载：[wch.cn](http://www.wch.cn/download/CH341SER_EXE.html)
- 设备管理器 → 端口 → `USB-SERIAL CH340 (COMx)`

## 串口调试连接

```
PC USB → CH340 → STM32 USART1
            TX → PA10(RX)
            RX → PA9(TX)
```

```c
// PC 端：串口助手 115200,8N1
printf("Hello from STM32\r\n");
// STM32 端 printf 重定向到 USART1
```

## 常见坑点
- CH340 TX/RX 与 STM32 TX/RX 交叉接→插反不通信
- COM 口被占用 → 关掉串口助手再烧录
- CH340G 晶振 12MHz 必须有 → 无晶振版本选 CH340C（内置晶振）
- 部分劣质模块波特率 > 115200 丢数据 → 降到 9600 测试

## 相关笔记
- [[USART 实战：IDLE+DMA+环形缓冲]]
- [[通信接口选型]]
