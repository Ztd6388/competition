---
level: 进阶
tags: [STM32, 模块, 显示]
---

# OLED 显示屏（SSD1306）

## 核心要点
OLED 显示屏（0.96 寸，128×64 像素）是竞赛最常用的微型显示器，SSD1306 驱动 IC。I2C 四线（VCC/GND/SCL/SDA）最方便，也有 SPI 版本。适合显示传感器数值、调试信息和简单菜单。

## I2C 接线

| OLED | STM32 |
|------|-------|
| VCC | 3.3V |
| GND | GND |
| SCL | PB6 (I2C1_SCL) |
| SDA | PB7 (I2C1_SDA) |

默认 I2C 地址：`0x3C << 1 = 0x78`

## 驱动核心

```c
#define OLED_ADDR (0x3C << 1)

void OLED_WriteCmd(uint8_t cmd) {
    uint8_t buf[2] = {0x00, cmd};
    HAL_I2C_Master_Transmit(&hi2c1, OLED_ADDR, buf, 2, 100);
}

void OLED_WriteData(uint8_t data) {
    uint8_t buf[2] = {0x40, data};
    HAL_I2C_Master_Transmit(&hi2c1, OLED_ADDR, buf, 2, 100);
}
```

## 常用函数

```c
void OLED_Init(void);
void OLED_Clear(void);
void OLED_ShowChar(uint8_t x, uint8_t y, char c);
void OLED_ShowString(uint8_t x, uint8_t y, char *s);
void OLED_Refresh(void);
```

坐标范围：x 0~127, y 0~7（8 页 = 64 像素高）

## 常见坑点
- OLED 不亮 → I2C 地址不对（0x3C vs 0x3D，看模块背面电阻）
- 只显示一半 → 刷新范围设置不对
- 未调用 Refresh() → 显存改了但不显示

## 实测修正（2026-06-26, AI_V1 项目）

### I2C 通信阻塞问题
在战舰V3（STM32F103ZET6, HAL v1.8.7）上，**`HAL_I2C_Mem_Write` 在未检测到设备时不会返回，会永久阻塞 MCU**。

- **现象**：调用 `OLED_Init` → LED瞬间亮后熄灭 → MCU卡死不复位（probe-rs确认PC停在while(1)附近）
- **排查**：跳过 OLED_Init 后 LED 常亮、LCD 正常工作
- **结论**：在该 HAL 版本和硬件组合下，OLED I2C 通信暂不可用。**V1 项目的 CLAUDE.md 也记录 OLED 未调通**
- **V1 的 OLED 驱动（`HAL_I2C_Mem_Write` 方案）从未在战舰 V3 上验证通过**

### 排查时需确认
- I2C 地址：`0x78` (0x3C<<1) 或 `0x7A` (0x3D<<1)，看模块背面电阻
- PB6/PB7 是否有外部上拉：万用表测空闲电压应为~3.3V

## SPL 对照

```c
#define OLED_ADDR 0x3C  // SPL 中 I2C_Send7bitAddress 内部已左移

void OLED_WriteCmd(uint8_t cmd) {
    I2C_GenerateSTART(I2C1, ENABLE);
    while (!I2C_CheckEvent(I2C1, I2C_EVENT_MASTER_MODE_SELECT));
    I2C_Send7bitAddress(I2C1, OLED_ADDR, I2C_Direction_Transmitter);
    while (!I2C_CheckEvent(I2C1, I2C_EVENT_MASTER_TRANSMITTER_MODE_SELECTED));
    I2C_SendData(I2C1, 0x00);  // 命令前缀
    I2C_SendData(I2C1, cmd);
    I2C_GenerateSTOP(I2C1, ENABLE);
}

void OLED_WriteData(uint8_t data) {
    // 同上，前缀改为 0x40
    I2C_SendData(I2C1, 0x40);
    I2C_SendData(I2C1, data);
    I2C_GenerateSTOP(I2C1, ENABLE);
}
```

> SPL 的 `I2C_Send7bitAddress` 直接传 7-bit 地址即可（`0x3C`），不需要左移。详见 [[SPL I2C 通信]]。

## 相关笔记
- [[通信接口选型]]
- [[TFT LCD 驱动（中景园）]]
- [[战舰V3 板载外设冲突]]
- [[SPL I2C 通信]]

