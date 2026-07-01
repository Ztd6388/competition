---
level: 进阶
tags: [STM32, 模块, LCD]
---

## 核心要点
竞赛常用 TFT LCD 屏（中景园/正点原子），小屏（≤3.5寸）通过 SPI 驱动，大屏（≥4.3寸）通过 FSMC 8080 并口驱动。SPI 接线少速度慢，适合简单界面；FSMC 接线多速度快，适合高分辨率动态显示。

| 接口 | 典型分辨率 | 驱动 IC | 引脚数 | 刷新速度 | 适用场景 |
|------|----------|--------|--------|---------|---------|
| SPI | 128×160~320×480 | ST7789/ILI9341 | 5~7 | 慢 | 数据显示、简单菜单 |
| 8080 并口（FSMC） | 480×800~800×480 | NT35510/SSD1963 | 20+ | 快 | 图形界面、实时曲线 |

## SPI 接线（中景园 2.8寸）

| 屏幕引脚 | STM32 引脚         | 说明                 |
| ---- | ---------------- | ------------------ |
| VCC  | 3.3V             | 供电                 |
| GND  | GND              | 地                  |
| SCL  | PB13 (SPI2_SCK)  | SPI 时钟             |
| SDA  | PB15 (SPI2_MOSI) | SPI 数据             |
| RES  | PB12             | 复位                 |
| DC   | PB10             | 数据/命令选择            |
| CS   | PB9              | 片选（常低可接地）          |
| BLK  | PB11 (PWM)       | 背光（可选，直接接 3.3V 最亮） |

## 驱动流程

```c
// 1. 硬件复位
HAL_GPIO_WritePin(RES_GPIO_Port, RES_Pin, GPIO_PIN_RESET);
HAL_Delay(100);
HAL_GPIO_WritePin(RES_GPIO_Port, RES_Pin, GPIO_PIN_SET);
HAL_Delay(100);

// 2. 初始化序列（厂家提供）
LCD_Init();  // 包含一堆寄存器配置

// 3. 设置显示区域
LCD_Address_Set(0, 0, 239, 319);  // 全屏

// 4. 刷颜色
LCD_Fill(0, 0, 239, 319, BLACK);
```

## 关键函数

```c
// 设置绘图窗口
void LCD_Address_Set(uint16_t x1, uint16_t y1, uint16_t x2, uint16_t y2);

// 画点
void LCD_DrawPoint(uint16_t x, uint16_t y, uint16_t color);

// 填充矩形
void LCD_Fill(uint16_t x1, uint16_t y1, uint16_t x2, uint16_t y2, uint16_t color);

// 显示字符串（需字库）
void LCD_ShowString(uint16_t x, uint16_t y, char *str);

// 16-bit RGB565 颜色
#define WHITE  0xFFFF
#define BLACK  0x0000
#define RED    0xF800
```

## 常见问题
- 花屏 → 接线不良 or 速率太快 → 降 SPI 分频 / 增大 FSMC DataSetup
- 不亮 → 背光没接 / RES 时序不够
- 颜色不对 → RGB 字节序反了（RGB vs BGR）
- 刷屏慢 → SPI 用 DMA 发送；FSMC 用全屏窗口+连续写 RAM

## 大屏方案（FSMC 8080 并口）

4.3 寸及以上屏推荐 FSMC 16-bit 并口，将 LCD 映射到内存地址空间，通过 `LCD->LCD_REG` / `LCD->LCD_RAM` 直接操作。详见 [[FSMC 接口配置]] 和 [[NT35510 LCD 驱动]]。

## 相关笔记
- [[通信接口选型]]
- [[定时器配置与 PWM]]
- [[FSMC 接口配置]]
- [[NT35510 LCD 驱动]]
