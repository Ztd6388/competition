---
level: 进阶
tags: [STM32, 模块, 调试]
source: "ST-LINK V2 使用说明"
---

# ST-Link V2 调试器

## 核心要点
ST-Link V2 是 STM32/STM8 的官方在线调试器和编程器，USB 供电，通过 SWD 接口连接目标芯片。功能：烧录固件、在线调试（断点/单步/变量查看）、固件升级。竞赛必备——没有它就无法下载程序和调试。

## 接线（SWD 模式）

| ST-Link V2 | STM32 | 说明 |
|------------|-------|------|
| SWDIO | PA13 | 数据线 |
| SWCLK | PA14 | 时钟线 |
| GND | GND | 共地 |
| 3.3V | 3.3V | 可选（一般由目标板自供电） |

> 只接 4 根线即可。不需要 NRST（除非芯片已深度睡眠）。

## SWD vs SWIM

| 接口 | 适用芯片 | 引脚 |
|------|----------|------|
| SWD | STM32 全系列 | SWDIO + SWCLK |
| SWIM | STM8 全系列 | SWIM + RST |

## 驱动安装
- Win10 自动识别为 `ST-Link Debug`（设备管理器 → 通用串行总线设备）
- 手动安装：`st-link_v2_usbdriver.exe`（光盘或网上找）

## 三种使用方式

### 1. CubeIDE 内调试（图形化）
CubeIDE → Debug Config → ST-Link GDB Server → 直接下断点/单步/看变量。

### 2. CLI：OpenOCD + GDB
```bash
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg
arm-none-eabi-gdb firmware.elf
  target extended-remote :3333
  load
```

### 3. AI：embedded-debugger MCP
```c
// connect → halt → read_memory → flash_erase → flash_program → run
// 22 工具，不需要手动 GDB
```

## 常见坑点
- CubeIDE 和 MCP/OpenOCD 互斥→同一个 ST-Link 不能同时被两个程序占用
- 固件过旧→用 STM32 ST-LINK Utility → ST-LINK → Firmware Update 升级
- SWD 连接时目标板必须上电→如果目标板独立供电，ST-Link 的 3.3V 可以不接
- PA13/PA14 被配置为 GPIO 后下次就连不上了→按住复位上电→擦除→恢复

## 相关笔记
- [[HAL 库常见问题与调试]]
- [[启动流程与 HardFault]]
