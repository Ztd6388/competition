---
level: 速查
tags: [STM32, 调试, probe-rs, MCP]
date: 2026-06-27
---

## 核心要点
embedded-debugger MCP 提供 22 个 probe-rs 工具，Claude 可以直接操控 ST-Link。比起命令行，MCP 可以做到断点→读内存→写寄存器→继续跑，全程不离开对话。

## 常用命令速查

### 连接与状态

| 命令 | 参数 | 示例 |
|------|------|------|
| `list_probes` | 无 | 查看所有连接的探针 |
| `connect` | `probe_selector: "auto"`, `target_chip: "STM32F103ZETx"`, `connect_under_reset: true` | **首次连接** |
| `disconnect` | `session_id: "xxx"` | 断开调试 |
| `get_status` | `session_id` | 查看 PC/SP/状态 |
| `probe_info` | `session_id` | 探针详细信息 |

### 运行控制

| 命令 | 用途 |
|------|------|
| `halt` | 暂停 CPU |
| `run` | 继续运行 |
| `reset` | 复位（默认 hardware，halt_after_reset: true） |
| `step` | 单步执行一条指令 |

### 内存与寄存器

| 命令 | 参数 | 示例 |
|------|------|------|
| `read_memory` | `address: "0x40010C0C"`, `size: 4`, `format: "hex"` | 读 GPIOB ODR |
| `write_memory` | `address: "0x20000000"`, `data: "DEADBEEF"`, `format: "hex"` | 写 SRAM |
| `set_breakpoint` | `address: "0x08000100"` | 设硬件断点 |
| `clear_breakpoint` | `address` | 取消断点 |

### Flash 烧录

| 命令 | 参数 | 说明 |
|------|------|------|
| `flash_erase` | `erase_type: "all"` | 全片擦除 |
| `flash_program` | `file_path: "build/firmware.elf"` | 烧录 ELF |
| `flash_verify` | `file_path`, `address`, `size` | 校验 |
| `run_firmware` | `file_path`, `reset_after_flash: true` | **一键部署**（擦除→烧录→校验→运行） |

### RTT 通信

| 命令 | 说明 |
|------|------|
| `rtt_attach` | 连接 RTT 通道（需目标代码支持） |
| `rtt_read` | 读 RTT 上行通道 |
| `rtt_write` | 写 RTT 下行通道 |
| `rtt_channels` | 列出可用通道 |
| `rtt_detach` | 断开 RTT |

## 实战技巧

### 查看 HardFault 现场

```python
# 以 Python pseudocode 说明流程
connect("auto", "STM32F103ZETx", connect_under_reset=True)
halt()
pc  = read_memory(0xE000ED28, 4, "hex")   # CFSR
hfsr = read_memory(0xE000ED2C, 4, "hex")   # HFSR
bfar = read_memory(0xE000ED38, 4, "hex")   # BFAR
sp_val = get_status().sp
# 从 SP 回溯调用栈
```

### 验证 LED 闪烁

```python
connect("auto", "STM32F103ZETx", connect_under_reset=True)
halt()
odr1 = read_memory("0x40010C0C", 4, "hex")  # GPIOB
run()
sleep(0.6)
halt()
odr2 = read_memory("0x40010C0C", 4, "hex")
# odr1 != odr2 → LED 在闪烁
```

### 读取外设寄存器（快速排错）

```python
# 检查时钟是否正常
rcc_cr   = read_memory("0x40021000", 4, "hex")  # HSEON=bit16, PLLON=bit24
rcc_cfgr = read_memory("0x40021004", 4, "hex")  # SWS=bit2-3 (0x08=PLL)
```

## 常见问题

| 问题 | 原因 | 解决 |
|------|------|------|
| `connect` 超时 | MCU 在 HardFault/WFI | `connect_under_reset: true` |
| `halt` 失败 | MCP 连接不稳定 | disconnect → OpenOCD 命令行 `reset halt` → 重连 MCP |
| `read_memory` 返回 0 | 地址不对或外设时钟未开 | 先读 `0xE000ED00`（CPU ID）验证总线畅通 |

## 相关笔记
- [[STM32 下载与调试指南]]
- [[J-Link 使用指南]]
- [[SPL 标准库使用指南]]
- [[SPL 常见问题与调试]]
- [[STM32索引]]
