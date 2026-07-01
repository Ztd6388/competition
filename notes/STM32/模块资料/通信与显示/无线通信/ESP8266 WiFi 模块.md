---
level: 进阶
tags: [STM32, 模块, WiFi]
source: "安信可 ESP8266 系列"
---

## 核心要点
ESP8266 是竞赛最常用的 WiFi 模块（ESP-01S），通过 AT 指令控制。支持 STA（连路由器）/ AP（自建热点）/ STA+AP 三种模式。内置 TCP/IP 协议栈，可做 HTTP 请求、TCP/UDP 透传。串口 115200bps，AT 固件上手快。

## 接线（ESP-01S）

| ESP-01S | STM32 | 说明 |
|---------|-------|------|
| VCC | 3.3V **外接** | 峰值电流 300mA，不能取 STM32 3.3V |
| GND | GND | |
| TX | USART RX | STM32 收 |
| RX | USART TX | STM32 发 |
| CH_PD/EN | 3.3V | 使能（必须拉高） |
| RST | 3.3V | 复位（或接 GPIO 可控复位） |

## 启动模式

| GPIO0 | GPIO2 | 模式 |
|-------|-------|------|
| 高 | 高 | 运行模式（正常运行 AT 固件） |
| 低 | 高 | **下载模式**（烧录固件） |

## 常用 AT 指令速查

```c
// STA 模式连 WiFi
AT+CWMODE=1                    // STA 模式
AT+CWJAP="SSID","PASSWORD"    // 连路由器

// 查看 IP
AT+CIFSR

// TCP Client 连接
AT+CIPSTART="TCP","192.168.1.100",8080
AT+CIPSEND=5                    // 发 5 字节
> hello

// 透传模式
AT+CIPMODE=1                    // 进入透传
AT+CIPSEND                      // 开始发送
// 之后所有串口数据直接发到服务器
+++                             // 退出透传（不加换行）

// 作为 Server
AT+CIPMUX=1                     // 多连接
AT+CIPSERVER=1,5000             // 开 5000 端口
```

## STM32 发 AT 指令封装

```c
void esp_send_cmd(const char *cmd, uint32_t timeout_ms) {
    HAL_UART_Transmit(&huart1, (uint8_t*)cmd, strlen(cmd), 100);
    HAL_UART_Transmit(&huart1, (uint8_t*)"\r\n", 2, 100);
    // 等回复...
}

void esp_init(void) {
    esp_send_cmd("AT", 2000);                    // 测试
    esp_send_cmd("AT+CWMODE=1", 1000);           // STA
    esp_send_cmd("AT+CWJAP=\"WiFi\",\"123456\"", 5000); // 连网
}
```

## 常见坑点
- 供电不足 → 反复重启（74880 波特率能看 `rst cause`）→ 外接独立 3.3V LDO
- AT 指令必须以 `\r\n` 结尾 → 串口助手勾选"发送新行"
- 波特率看模块版本：出厂 AT 固件 115200，烧录模式 74880
- CH_PD 不拉高 → 模块不工作
- GPIO0 默认悬空可能不稳定 → 加 10kΩ 上拉

## 相关笔记
- [[USART 实战：IDLE+DMA+环形缓冲]]
- [[通信接口选型]]
