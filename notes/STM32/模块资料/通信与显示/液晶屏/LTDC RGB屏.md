---
level: 进阶
tags: [STM32, LCD, LTDC, F4]
---

# LTDC RGB 屏驱动

## 适用场景
STM32F4/F7/H7 系列自带 LTDC 外设，可直驱 RGB 接口屏（无需外部驱动 IC）。

## 与 FSMC 8080 屏的对比
| | LTDC RGB | FSMC 8080 (NT35510 等) |
|------|----------|----------------------|
| MCU | F4/F7/H7 | F1/F4/F7 |
| 线数 | 24 条（R8+G8+B8） | 16 条（8080 并口） |
| 帧率 | 60fps | ~15fps（受限于 MCU 写 GRAM） |
| 刷屏 | 硬件自动 | 逐像素软件写 |
| 显存 | SDRAM 做帧缓冲 | 屏内 GRAM |

## 参考路径
`Electronic/参考资料/模块资料/26，LTDC/`

## 关键文件
- `LTDC LCD(RGB屏)实验.pptx` — 实验教程
- `LTDC LCD(RGB屏)实验（课堂总结）.pdf` — 课堂总结
- `器件手册/` — 屏参数和控制器 datasheet

## STM32F103 不支持 LTDC
**本比赛用的是 STM32F103ZET6，无 LTDC 外设**。只能通过 FSMC 8080 或 SPI 驱屏。
此笔记仅供后续使用 F4/F7 时参考。

## 相关笔记
- [[NT35510 LCD 驱动]]
- [[TFT LCD 驱动（中景园）]]
- [[FSMC 接口配置]]
