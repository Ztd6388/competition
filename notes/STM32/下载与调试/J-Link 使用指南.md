---
level: 进阶
tags: [STM32, 调试, J-Link]
date: 2026-06-27
---

## 核心要点
J-Link 是 SEGGER 公司的 ARM 调试探针，速度比 ST-Link 快（最高 15MHz SWD），支持 RTT 高速双向通信。有实体 J-Link 和板载 J-Link OB 两种。本指南覆盖 J-Link 作为 ST-Link 备用方案的配置和差异。

## 何时用 J-Link

- ST-Link 损坏或不在身边
- 需要 RTT 高速日志（比串口快 100 倍）
- 需要 J-Scope 实时变量监控
- 调试 STM32F4/H7 等需要更高速 SWD 的芯片

## 接线

| J-Link (20-pin) | STM32 |
|-----------------|-------|
| VTref (1) | 3.3V |
| SWDIO (7) | PA13 (SWDIO) |
| SWCLK (9) | PA14 (SWCLK) |
| GND (4) | GND |
| NRST (15) | NRST（可选，建议接） |

## 工具安装

```bash
# J-Link GDB Server（SEGGER 官方）
scoop install jlink

# J-Link MCP（VS Code 扩展已安装：klievan.jlink-mcp）
# 提供 AI 可调用的 J-Link 操作接口
```

## 烧录

### J-Link 直烧

```bash
JLinkExe -device STM32F103ZET6 -if SWD -speed 4000 \
  -CommanderScript burn.jlink
```

`burn.jlink` 内容：
```
erase
loadfile build/firmware.hex
r
g
exit
```

### VS Code Cortex-Debug（配置好就能用）

`launch.json` 中 J-Link 后端：
```json
{
    "name": "Cortex Debug (J-Link)",
    "cwd": "${workspaceFolder}",
    "executable": "build/firmware.elf",
    "request": "launch",
    "type": "cortex-debug",
    "servertype": "jlink",
    "device": "STM32F103ZET6",
    "interface": "swd",
    "svdFile": "STM32F103.svd"
}
```

## RTT 双向通信（J-Link 独有）

RTT（Real-Time Transfer）可在不影响实时性的情况下以 MB/s 速度收发数据，比串口 printf 快 100 倍。

目标端代码：
```c
#include "SEGGER_RTT.h"

SEGGER_RTT_printf(0, "ADC=%d, PWM=%d\n", adc_val, pwm_val);
```

主机读取：
```bash
JLinkRTTClient
```

## J-Link vs ST-Link

| | J-Link | ST-Link V2 |
|------|--------|-----------|
| SWD 速度 | 最高 15MHz | 最高 4MHz |
| 价格 | 贵（~300 元） | 便宜/免费（板载） |
| RTT | ✅ | ❌ |
| J-Scope | ✅ | ❌ |
| STM32 专用 | ✅ | ✅ |
| 竞赛适用 | 预算充足时 | 默认 |

## MCP 集成

VS Code 已安装 `klievan.jlink-mcp`（v0.3.2）。如果未来切换到 J-Link，可以通过 MCP 在 Claude 中直接操控 J-Link 烧录和调试。

## 相关笔记
- [[STM32 下载与调试指南]]
- [[ST-Link V2 调试器]]
- [[SPL 标准库使用指南]]
- [[STM32索引]]
