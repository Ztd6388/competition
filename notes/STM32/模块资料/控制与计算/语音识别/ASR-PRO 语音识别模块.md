---
level: 进阶
tags: [STM32, 模块, 语音]
source: "天问 ASR-PRO 鹿小班开发板"
---

# ASR-PRO 语音识别模块

## 核心要点
ASR-PRO 是低成本离线语音识别模块（天问科技），内置 2MB/4MB Flash，识别率 98% 以上，无需联网。通过天问 Block 图形化编程或 C 语言开发，支持 UART/I2C/PWM/GPIO 通信。STM32 通过串口发指令控制，ASR-PRO 识别语音→串口返回结果。

## 关键参数

| 参数 | 值 |
|------|-----|
| 识别率 | >98% |
| 识别距离 | 最远 10 米 |
| 响应时间 | < 0.1 秒 |
| 供电 | 3.6V~5V，>500mA |
| 通信接口 | 3×UART + I2C + 6×PWM + 10×GPIO |
| 串口默认 | 9600bps |
| SRAM | 640KB |

## STM32 集成方式

**模式**：ASR-PRO 独立运行，识别到关键词→串口发编码→STM32 收到后执行动作。

```
语音 "开灯" → ASR-PRO 识别 → 串口发 "01\r\n" → STM32 收到 → GPIO 开灯
```

```c
// STM32 侧接收
uint8_t cmd[8];
HAL_UART_Receive(&huart2, cmd, 8, HAL_MAX_DELAY);
if (strncmp((char*)cmd, "01", 2) == 0) led_on();
if (strncmp((char*)cmd, "02", 2) == 0) led_off();
```

## 天问 Block 编程流程
1. 安装天问 Block → 选设备 ASRPRO
2. 拖拽图形化模块：`唤醒词→响应动作→串口输出`
3. 生成模型 → 2M 编译下载
4. 用 Type-C 连接开发板一键下载

## 常见坑点
- Type-C 必须用数据线（不能是只充电的线）
- 供电 > 500mA→电脑 USB 口功率足够，勿用充电宝
- 生成模型需要联网注册天问账号→仅首次
- 语音识别的词条越多识别率越低→控制在 20 条以内

## 相关笔记
- [[USART 实战：IDLE+DMA+环形缓冲]]
- [[JDY-31 蓝牙模块]]
