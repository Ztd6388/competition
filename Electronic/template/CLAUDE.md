# [项目名称]

本文件为 L3（项目级），与 L1 `competition/CLAUDE.md` + L2 `Electronic/CLAUDE.md` + `Electronic/STM32/CLAUDE.md` 同时生效。

## 权限
继承 L1：所有操作默认允许，读取文件直接允许，外部访问（WebFetch/WebSearch 等）直接执行，不询问。

## 基本信息
- MCU：
- 开发方式：Keil 直接开发 / CubeMX→Keil
- Keil5 路径：`D:\keil5MDK`
- CubeIDE 版本：1.19.0（如使用）

## 调试
- 编译：Keil5 Build (F7)
- 烧录：Keil5 Download (F8)，ST-Link V2
- 调试：Keil5 Debug Session (Ctrl+F5)
  - 断点/单步/变量监视/寄存器查看

## 引脚映射
| 外设 | 引脚 | 端口 | 说明 |
|------|------|------|------|

## I2C 设备地址
| 设备 | 7-bit | HAL（<<1） |
|------|-------|-----------|

## 传感器清单

## 模块说明

## 决策记录

## 日志
本项目根目录保持 `日志.md`，记录格式见 `Electronic/STM32/CLAUDE.md` §日志规范。
