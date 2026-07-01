---
level: 进阶
tags: [STM32, 调试]
---

## 核心要点
STM32 调试三板斧：(1) ST-Link + OpenOCD 基础连接；(2) embedded-debugger MCP（probe-rs）AI 直连调试；(3) RTT（Real-Time Transfer）双向通信——不占用 UART 引脚，比 printf 快 100 倍。

## 调试工具链

| 工具 | 用途 | 命令/操作 |
|------|------|-----------|
| OpenOCD + GDB | 传统命令行调试 | `openocd -f interface/stlink.cfg -f target/stm32f1x.cfg` |
| embedded-debugger MCP | AI 直连 ST-Link | 22 工具：断点/内存/Flash/RTT |
| RTT | printf 替代，在线日志 | `rtt_attach` → `rtt_read` 查看输出 |
| CubeIDE Debug | 图形化调试 | 与 MCP/OpenOCD 互斥，不能同时连接 |

## 连接前检查清单
- [ ] 万用表测 VCC-GND 是否短路
- [ ] ST-Link 接线：SWDIO(PA13)、SWCLK(PA14)、GND、3.3V
- [ ] 确认没有 CubeIDE 调试会话在运行（互斥）
- [ ] `scoop list` 确认 arm-gcc + openocd 已安装

## HAL 库调试常见问题

### 1. HAL_Init 或外设 Init 失败
必须检查返回值，失败进 Error_Handler。在 Error_Handler 设断点定位。

### 2. I2C 设备无响应
- 设备地址是否正确（7-bit vs 8-bit HAL 地址 << 1）
- SDA/SCL 是否有上拉电阻（4.7kΩ）
- I2C 速度是否匹配（标准模式 100kHz，快速 400kHz）

### 3. 定时器配置
```c
// 公式：ARR = (TimerClock / Prescaler / TargetFreq) - 1
// 例：72MHz → 1kHz 中断
// ARR = (72000000 / 72 / 1000) - 1 = 999
htim2.Init.Prescaler = 71;    // 72MHz / 72 = 1MHz
htim2.Init.Period = 999;      // 1MHz / 1000 = 1kHz
```

### 4. 非阻塞延时
```c
// 不用 HAL_Delay() 冻结主循环
uint32_t last_tick = 0;
while (1) {
    if (HAL_GetTick() - last_tick >= 100) {  // 每 100ms
        last_tick = HAL_GetTick();
        // 执行周期性任务
    }
    // 其他逻辑继续运行
}
```

### 5. 寄存器直接操作（ISR 中）
```c
// ISR 中直接读 DR 寄存器，绕过 HAL 保证低延迟
uint8_t data = (uint8_t)(I2C1->DR);
```

## 调试时的安全注意事项
- ⚠️ AI 写寄存器可能损坏硬件，操作前确认
- ⚠️ 首次上电前万用表测 VCC-GND 短路
- ⚠️ 调试前先接 ST-LINK 验证程序正常，再接外设模块
- ⚠️ 调试会话与 CubeIDE 互斥

## 相关笔记
- [[STM32F103C8T6]]
