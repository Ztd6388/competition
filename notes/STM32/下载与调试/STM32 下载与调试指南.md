---
level: 入门
tags: [STM32, 下载, 调试, 工具链]
date: 2026-06-27
---

## 核心要点
STM32 开发的下载和调试离不开三个工具：**probe-rs**（快速烧录）、**OpenOCD**（可靠复位诊断）、**Cortex-Debug**（VS Code 图形化调试）。三者分工明确——日常用 probe-rs，卡死用 OpenOCD，深度调试用 Cortex-Debug。

## 环境

| 工具                  | 版本         | 安装方式        |
| ------------------- | ---------- | ----------- |
| `arm-none-eabi-gcc` | 15.2.Rel1  | scoop       |
| `probe-rs`          | 0.31.0     | scoop       |
| `openocd`           | 0.12.0     | scoop       |
| `make`              | 4.4.1      | scoop       |
| ST-Link V2          | 固件 V2J46S7 | 正点原子战舰V3 板载 |
| Cortex-Debug        | 1.12.1     | VS Code 扩展  |

## 下载（烧录）

### 方法一：probe-rs CLI（首选）

```bash
make flash
# 等价于：
probe-rs download build/firmware.elf --chip STM32F103ZETx --connect-under-reset
probe-rs reset --chip STM32F103ZETx
```

优点：快（0.8s），中文路径兼容。**必须加 `--connect-under-reset`**——MCU 在 HardFault 或 WFI 状态时，不带此参数会连不上。

芯片名建议用 `STM32F103ZETx`（通配符结尾），不是 `STM32F103ZET6`。

### 方法二：OpenOCD（备用救援）

```bash
make flash-openocd
# 等价于（从项目目录执行，用相对路径避免中文乱码）：
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
  -c "init; reset init; flash write_image erase build/firmware.elf; reset run; exit"
```

优点：`reset halt` 总能接管 CPU，即使 probe-rs 连不上。缺点：慢（2s），命令行参数中的中文路径会乱码。

### 方法三：probe-rs MCP

使用 embedded-debugger MCP 的 `run_firmware` 工具（22 个调试工具之一），适合 AI 辅助操作。

## 调试

### 方法一：VS Code Cortex-Debug（推荐）

唯一可用的 VS Code 调试扩展。`F5` 启动，支持断点、变量查看、外设寄存器（需要 SVD 文件）。

需要：
- `.vscode/launch.json` — 调试配置（OpenOCD + probe-rs 两套后端）
- `STM32F103.svd` — 外设寄存器描述文件（从 cmsis-svd-data 下载，867KB）

补充：**ARM Embedded Debug** 和 **STM32CubeIDE Debugger** 不兼容纯 Makefile SPL 项目，不要用。

### 方法二：OpenOCD + GDB 命令行

```bash
# 终端1：启动 OpenOCD GDB 服务器
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg -c "init; reset init"

# 终端2：GDB 连接
arm-none-eabi-gdb -q build/firmware.elf
(gdb) target extended-remote :3333
(gdb) monitor reset halt
(gdb) load              # 烧录
(gdb) break main        # 设断点
(gdb) continue          # 跑到 main
(gdb) monitor mdw 0x40010C0C  # 读 GPIOB ODR
(gdb) monitor reg pc    # 读 PC
```

### 方法三：OpenOCD 命令行诊断

不需要 GDB，直接查寄存器：

```bash
# 查 HardFault 状态
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
  -c "init; reset halt; mdw 0xE000ED28 1; reg pc sp; exit"

# CFSR (Configurable Fault Status Register) = 0xE000ED28
# 非零 = 发生了 HardFault / MemManage / BusFault / UsageFault
```

常用诊断寄存器：

| 地址 | 寄存器 | 说明 |
|------|--------|------|
| 0xE000ED28 | CFSR | 故障类型：bit0=IACCVIOL, bit1=DACCVIOL, bit4=MUNSTKERR, bit7=UNALIGNED, bit12=INVPC |
| 0xE000ED2C | HFSR | HardFault 状态：bit30=FORCED（其他 fault 升级导致） |
| 0xE000ED34 | MMFAR | MemManage 出错地址 |
| 0xE000ED38 | BFAR | BusFault 出错地址 |

## 三种工具的配合策略

| 场景 | 工具 |
|------|------|
| 日常改代码→烧录验证 | `make flash`（probe-rs，0.8s） |
| 快速看芯片状态（PC/复位原因/HardFault） | `pwsh scripts/debug-check.ps1` |
| 程序卡死、probe-rs 连不上 | OpenOCD `reset halt`（救援，2s） |
| 需要断点/单步/看变量 | VS Code `F5`（Cortex-Debug） |
| 需要读寄存器/内存（已 halt 后） | OpenOCD `mdw` 或 embedded-debugger MCP |

## debug-check.ps1 — 一键状态检查

```bash
pwsh scripts/debug-check.ps1 STM32F103ZETx
```

自动：检测 probe-rs 版本 → 检测 ST-Link USB → 读 PC/SP → 读 CFSR/HFSR（HardFault 状态）→ 读 RCC_CSR（复位源）。

先尝试正常连接读寄存器，失败自动加 `--connect-under-reset` 重试。输出包含复位原因（上电/外部引脚/看门狗/软件复位）和 HardFault 诊断。普通运行状态 3 秒出结果。

## probe-rs MCP 使用策略

### 方法四：RTT 串口打印

不需要 UART 引脚、不需要 USB-TTL 模块。走 ST-Link 调试线读取 MCU printf 输出：

```bash
pwsh scripts/rtt-monitor.ps1 -Timeout 10    # 读 10 秒
pwsh scripts/rtt-monitor.ps1 -Timeout 0     # 持续监视（Ctrl+C 停止）
```

C 代码侧只需在 `main()` 开头初始化 RTT：

```c
#include <SEGGER_RTT.h>
SEGGER_RTT_Init();
printf("Hello from MCU\n");  // 输出自动走 RTT 通道 0
```

### 工具配合策略（更新）

| 场景 | 工具 |
|------|------|
| 日常改代码→烧录验证 | `make flash`（probe-rs，0.8s） |
| 快速看芯片状态 | `pwsh scripts/debug-check.ps1` |
| 看 printf 输出 | `pwsh scripts/rtt-monitor.ps1` |
| 程序卡死、probe-rs 连不上 | OpenOCD `reset halt`（救援，2s） |
| 交互式内存/断点 | embedded-debugger MCP（仅已 halt 后） |

embedded-debugger MCP（22 工具）连接成功率不稳定。**不再是主力**——仅用于已通过 CLI 确认芯片在运行且可连接的场景。连接前先用 `pwsh scripts/debug-check.ps1` 确认状态。

## 常见下载调试问题

### probe-rs 连不上

```
Error: Connecting to the chip was unsuccessful.
```

原因：MCU 在 HardFault 或 WFI 中。解决：加 `--connect-under-reset`。

### OpenOCD 找不到文件

```
Error: couldn't open 'c:/Users/.../I��_...elf'
```

原因：OpenOCD 的命令行参数不支持中文路径。解决：从项目目录执行，用相对路径 `build/firmware.elf`。

### probe-rs MCP connect 成功但 halt 失败

```
An ARM specific error occurred.
```

原因：MCP 的 `connect_under_reset` 不够可靠。解决：改用 OpenOCD 命令行 `reset halt`。

### HardFault 诊断

```bash
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
  -c "init; reset halt; mdw 0xE000ED28 1; mdw 0xE000ED2C 1; reg pc sp; exit"
```

如果 CFSR 的 bit30（FORCED）=1，说明是其他 fault 升级来的——先看 MFSR/UFSR/BFSR 子字段。

常见原因：
- 外设时钟没开就写寄存器
- 访问 NULL 指针或野指针
- 数组越界写入
- 栈溢出（SRAM 不够）

## 相关笔记
- [[SPL 标准库使用指南]]
- [[SPL 常见问题与调试]]
- [[战舰V3 开发板综合]]
- [[STM32索引]]
