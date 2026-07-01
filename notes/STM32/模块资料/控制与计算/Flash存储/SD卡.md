---
level: 进阶
tags: [STM32, 存储, SD卡, SPI, SDIO]
---

# SD 卡

## 基本信息
- 接口：SPI 或 SDIO
- 协议：V1.0 / V2.0
- 参考路径：`Electronic/参考资料/模块资料/6，SD卡资料/`

## 关键文件
- `SD卡中文数据手册.pdf` — 指令集 + 时序
- `SD卡V1.0协议/` `SD卡V2.0协议/` — 完整协议
- `CSD_Register.pdf` — CSD 寄存器定义
- `SD卡接口规范.pdf` — 电气特性

## 两种接口方式
| | SPI | SDIO |
|------|-----|------|
| 线数 | 4 线 | 6 线 |
| 速度 | 慢（≤25Mbps） | 快（≤50MHz） |
| MCU 支持 | 任意 SPI | 需硬件 SDIO |
| F103ZET6 | ✅ | ✅ |

## STM32 使用要点
- SDIO 模式：CubeMX 中启用 SDIO，4-bit 宽度
- SPI 模式：初始化前发 74+ 个时钟脉冲让卡进入 SPI 模式
- FATFS 移植：`diskio.c` 中实现 `disk_read/disk_write` 即可挂载文件系统

## 相关笔记
- [[W25QXX Flash 存储]]
- [[SPI 实战：多设备与 DMA 高速传输]]
