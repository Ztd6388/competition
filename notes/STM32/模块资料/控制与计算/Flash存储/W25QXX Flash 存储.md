---
level: 进阶
tags: [STM32, 模块, 存储]
---

## 核心要点
W25QXX 系列 SPI NOR Flash 是 STM32 外扩存储的首选（W25Q64 = 8MB）。SPI 四线通信，擦写寿命 10 万次，支持单块/扇区/全片擦除。用于存字库、图片、数据日志、OTA 固件。比 STM32 内部 Flash 大 100+ 倍。

## 选型

| 型号 | 容量 | 字节数 |
|------|------|--------|
| W25Q16 | 16Mbit | 2MB |
| W25Q32 | 32Mbit | 4MB |
| W25Q64 | 64Mbit | 8MB |
| W25Q128 | 128Mbit | 16MB |

## 接线（SPI）

| W25Q | STM32 | 说明 |
|------|-------|------|
| CS | GPIO (SPI_NSS) | 片选 |
| DO | SPI_MISO | 数据输出 |
| WP | 3.3V | 写保护（拉高=不禁写） |
| DI | SPI_MOSI | 数据输入 |
| CLK | SPI_SCK | 时钟 |
| HOLD | 3.3V | 保持（拉高=不禁） |

## 基础读写

```c
// 读 JEDEC ID（验证通信）
uint8_t id_cmd = 0x9F, id[3];
W25Q_CS_LOW;
HAL_SPI_Transmit(&hspi1, &id_cmd, 1, 100);
HAL_SPI_Receive(&hspi1, id, 3, 100);
W25Q_CS_HIGH;
// id = {EF, 40, 17} 表示 W25Q64

// 读数据
void W25Q_Read(uint32_t addr, uint8_t *buf, uint16_t len) {
    uint8_t cmd[4] = {0x03, addr>>16, addr>>8, addr};
    W25Q_CS_LOW;
    HAL_SPI_Transmit(&hspi1, cmd, 4, 100);
    HAL_SPI_Receive(&hspi1, buf, len, 1000);
    W25Q_CS_HIGH;
}

// 写前必须擦除（4KB 扇区）
void W25Q_EraseSector(uint32_t addr);
void W25Q_WritePage(uint32_t addr, uint8_t *buf, uint16_t len);
```

## 常见坑点
- 写之前必须擦除→擦除单位 4KB 扇区→改 1 字节也要擦整扇
- SPI 速度可到 80MHz→但杜邦线长就降速（4 分频 = 18MHz 稳定）
- WP/HOLD 悬空→可能误触发→接上拉到 3.3V

## 相关笔记
- [[Flash 读写与参数存储]]
- [[通信接口选型]]
