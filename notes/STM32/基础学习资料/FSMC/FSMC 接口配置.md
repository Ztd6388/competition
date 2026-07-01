---
level: 核心
tags: [STM32, 外设, FSMC, LCD]
source: "I题 非接触式控制盘"
date: 2026-06-25
---

## 核心要点
FSMC（Flexible Static Memory Controller）是 STM32F1 高容量系列的外设，可将 TFT LCD 当作外部 SRAM 映射到内存地址空间，通过 8080 并口时序实现高速数据传输。比 SPI 快 10~100 倍，适合 4.3 寸及以上高分辨率屏。

仅 F103xE/xG（ZET6/VET6 等）支持，C8T6/CBT6 无 FSMC。

## 内存映射

FSMC Bank1 分为 4 个子区，每个对应一个片选：

| Bank | 片选 | 地址范围 | 典型用途 |
|------|------|----------|----------|
| NOR/PSRAM 1 | NE1 | 0x6000 0000 | — |
| NOR/PSRAM 2 | NE2 | 0x6400 0000 | — |
| NOR/PSRAM 3 | NE3 | 0x6800 0000 | — |
| NOR/PSRAM 4 | NE4 | 0x6C00 0000 | LCD（本方案） |

## 8168 位数据总线映射

| FSMC 信号 | F103 引脚 | 说明 |
|-----------|----------|------|
| D0~D3 | PD14/PD15/PD0/PD1 | 低 4 位 |
| D4~D7 | PE7/PE8/PE9/PE10 | |
| D8~D12 | PE11/PE12/PE13/PE14/PE15 | |
| D13~D15 | PD8/PD9/PD10 | 高 3 位 |
| NE4 (CS) | PG12 | 片选 |
| NWE (WR) | PD5 | 写使能 |
| NOE (RD) | PD4 | 读使能 |

> **注意**：FSMC 引脚是硬件固定的，不可通过 CubeMX 随意更换。分配引脚前先查数据手册 FSMC 映射表。

## 8080 并口时序

```
写周期：CS↓ → RS 建立 → WR↓ → DATA 有效 → WR↑ → CS↑
读周期：CS↓ → RS 建立 → RD↓ → 等待 → DATA 锁存 → RD↑ → CS↑
```

NT35510 实测时序参数（72MHz HCLK）：

| 参数 | 值 | 说明 |
|------|-----|------|
| AddressSetup | 0 | 地址建立时间 |
| AddressHold | 0 | 地址保持时间 |
| DataSetup | 15 | 数据建立时间（HCLK 周期） |
| DataHold | 3 | 数据保持时间（extended mode） |

## FSMC 寄存器结构体定义

```c
#define LCD_BASE  ((uint32_t)(0x6C000000 | 0x7FE))
#define LCD       ((LCD_TypeDef *)LCD_BASE)

typedef struct {
    volatile uint16_t LCD_REG;  // RS=0 → 写命令
    volatile uint16_t LCD_RAM;  // RS=1 → 写数据
} LCD_TypeDef;
```

- `LCD_BASE` 对应 Bank1 NE1 基址
- `0x7FE` 偏移量使 A10(RS) 线在写命令时为 0、写数据时为 1
- 通过 `LCD->LCD_REG = cmd` 和 `LCD->LCD_RAM = data` 直接操作

## CubeMX 配置要点

```
FSMC → NOR/PSRAM/SRAM → Chip Select: NE4
Memory type: SRAM
Memory data width: 16 bits
Address/data multiplex: Disable
Extended mode: Enable（写/读时序独立）
Timing: AddressSetup=0, DataSetup=15, BusTurnAround=0
Extended Timing: AddressSetup=0, DataSetup=3

GPIO 速度：所有 FSMC 引脚设为 High（50MHz）
NADV: Disconnected（不用地址锁存）
```

## 初始化序列

```c
void LCD_Init(void) {
    // 1. 硬件复位（用 GPIO 模拟）
    HAL_GPIO_WritePin(GPIOG, GPIO_PIN_0, GPIO_PIN_RESET);
    HAL_Delay(20);
    HAL_GPIO_WritePin(GPIOG, GPIO_PIN_0, GPIO_PIN_SET);
    HAL_Delay(20);

    // 2. 背光开
    HAL_GPIO_WritePin(GPIOG, GPIO_PIN_1, GPIO_PIN_SET);

    // 3. 读 LCD ID → 确定驱动 IC
    // 4. 执行驱动 IC 初始化序列
    // 5. 设置扫描方向
    // 6. 清屏
}
```

## RS 线：硬件地址线 vs GPIO 软件控制

| 方案 | 实现 | 优缺点 |
|------|------|--------|
| FSMC 地址线 | RS 接 FSMC_A10，通过不同地址区分 | 硬件自动切换，速度快，但多占一个 FSMC 地址引脚 |
| GPIO 软件 | RS 接任意 GPIO，写前手动设 0/1 | 灵活，省 FSMC 引脚，但速度稍慢（每次多两条 GPIO 操作） |

本方案用 **GPIO 软件控制**（PD11），实测 480×800 刷新仍流畅。

## 常见坑点
- **忘记开启 FSMC 时钟**→`__HAL_RCC_FSMC_CLK_ENABLE()` 必须调用
- **GPIO 速度设太低**→FSMC 数据线应设 `GPIO_SPEED_FREQ_HIGH`
- **DataSetup 太小**→屏幕花屏或颜色错乱，逐步增大到稳定
- **数据宽度 8/16 位选错**→16 位屏配 8 位模式只显示一半颜色
- **NADV 未断开**→`__HAL_AFIO_FSMCNADV_DISCONNECTED()`，否则数据线冲突

## 相关笔记
- [[TFT LCD 驱动（中景园）]]
- [[STM32F103ZET6]]
- [[内存布局与优化]]
