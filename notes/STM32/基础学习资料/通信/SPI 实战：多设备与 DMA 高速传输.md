---
level: 核心
tags: [STM32, SPI, 通信, 基础]
---

## 核心要点

SPI（串行外设接口）是全双工四线同步通信——MOSI/MISO 同时收发，SCK 同步时钟，NSS 片选。STM32F103 的 SPI1/SPI2 最高 18Mbps，远超 I2C 的 400kbps。复杂设备的寄存器读写逻辑为"先发命令，再读回数据"。

## 四根信号线

| 信号 | 全称 | 方向 |
|------|------|------|
| SCK | 串行时钟 | 主机→从机 |
| MOSI | 主机发从机收 | 主机→从机 |
| MISO | 主机收从机发 | 从机→主机 |
| NSS | 片选 | 主机→从机，低有效 |

**关键点**：MOSI 和 MISO 同时工作——主机发一个字节的同时也会收一个字节。即使只读数据，主机也要发"Dummy Byte"来产生时钟。

## 四种工作模式（CPOL + CPHA）

| 模式 | CPOL | CPHA | 空闲时钟 | 采样沿 |
|------|------|------|----------|--------|
| Mode 0 | 0 | 0 | 低 | 第一个沿（上升） |
| Mode 1 | 0 | 1 | 低 | 第二个沿（下降） |
| Mode 2 | 1 | 0 | 高 | 第一个沿（下降） |
| Mode 3 | 1 | 1 | 高 | 第二个沿（上升） |

最常用 Mode 0（CPOL=0, CPHA=0）和 Mode 3（CPOL=1, CPHA=1）。不同芯片要求的模式不同，查数据手册时搜索 "SPI Timing Diagram"。

## CubeMX 配置

1. Pinout → 选 SPI1/SPI2 → Mode: Full-Duplex Master
2. 参数设置：
   - Frame Format: Motorola（标准）
   - Data Size: 8 Bit（大部分设备）
   - Prescaler: 根据目标速度算（72MHz / Prescaler = SCK 频率）
   - CPOL/CPHA 按设备手册选
3. NSS 引脚设为 GPIO_Output（手动片选，不用硬件 NSS）
4. DMA Settings → Add → SPIx_TX / SPIx_RX（如需 DMA）

```c
// SPI 初始化（CubeMX 自动生成 MX_SPIx_Init）
hspi1.Instance = SPI1;
hspi1.Init.BaudRatePrescaler = SPI_BAUDRATEPRESCALER_8;  // 72/8=9MHz
hspi1.Init.CLKPolarity = SPI_POLARITY_LOW;   // CPOL=0
hspi1.Init.CLKPhase = SPI_PHASE_1EDGE;       // CPHA=0
```

## HAL 三种传输模式

### 轮询（简单，短数据）

```c
uint8_t cmd = 0x9F;  // 读 JEDEC ID 命令
uint8_t rx[3];

HAL_GPIO_WritePin(CS_GPIO_Port, CS_Pin, GPIO_PIN_RESET);   // 拉低 CS
HAL_SPI_Transmit(&hspi1, &cmd, 1, 100);                    // 发命令
HAL_SPI_Receive(&hspi1, rx, 3, 100);                       // 收 3 字节
HAL_GPIO_WritePin(CS_GPIO_Port, CS_Pin, GPIO_PIN_SET);     // 拉高 CS
```

### 全双工（发一个收一个，SPI 的本质用法）

```c
uint8_t tx = 0x9F;  // 命令
uint8_t rx;
HAL_SPI_TransmitReceive(&hspi1, &tx, &rx, 1, 100);
// 发 tx 的同时把收到的数据存到 rx——SPI 的本色
```

### DMA 高速传输

```c
#define SPI_BUF_SIZE 512
uint8_t tx_buf[SPI_BUF_SIZE];
uint8_t rx_buf[SPI_BUF_SIZE];

// 双缓冲 + DMA 全双工
HAL_SPI_TransmitReceive_DMA(&hspi1, tx_buf, rx_buf, SPI_BUF_SIZE);

// 传输完成回调
void HAL_SPI_TxRxCpltCallback(SPI_HandleTypeDef *hspi) {
    if (hspi->Instance == SPI1) {
        process_data(rx_buf, SPI_BUF_SIZE);
    }
}
```

## 多设备共用 SPI（片选管理）

SPI 可以一主多从——SCK/MOSI/MISO 共用，每个从机独占一个 NSS（CS）引脚：

```c
// 四个 SPI 设备，各一根 CS 线
#define CS_LCD()   HAL_GPIO_WritePin(GPIOA, GPIO_PIN_4, GPIO_PIN_RESET)
#define CS_LCD_END HAL_GPIO_WritePin(GPIOA, GPIO_PIN_4, GPIO_PIN_SET)
#define CS_FLASH() HAL_GPIO_WritePin(GPIOA, GPIO_PIN_3, GPIO_PIN_RESET)
// ...

// 操作 LCD
CS_LCD();
HAL_SPI_Transmit(&hspi1, lcd_cmd, len, 100);
CS_LCD_END();

// 操作 Flash（共用 SPI1，切换 CS）
CS_FLASH();
HAL_SPI_TransmitReceive(&hspi1, cmd, rx, 4, 100);
CS_FLASH_END();
```

**重要**：不同设备的 SPI 模式（CPOL/CPHA）可能不同。发完一个设备后，拉高 CS → 修改 `hspi1.Init` → `HAL_SPI_Init()` → 切到下一个设备。

```c
// 切换 SPI 模式（设备 A=Mode0，设备 B=Mode3）
void spi_set_mode(uint8_t mode) {
    if (mode == 0) {
        hspi1.Init.CLKPolarity = SPI_POLARITY_LOW;
        hspi1.Init.CLKPhase   = SPI_PHASE_1EDGE;
    } else {
        hspi1.Init.CLKPolarity = SPI_POLARITY_HIGH;
        hspi1.Init.CLKPhase   = SPI_PHASE_2EDGE;
    }
    HAL_SPI_Init(&hspi1);  // 重新初始化
}
```

## 典型设备通信时序

### 读 Flash JEDEC ID（W25Q64）

```c
uint8_t cmd = 0x9F;  // JEDEC ID 命令
uint8_t id[3];

CS_LOW();
HAL_SPI_Transmit(&hspi1, &cmd, 1, 100);   // 送命令
HAL_SPI_Receive(&hspi1, id, 3, 100);      // 收 ID（EF 40 18）
CS_HIGH();

printf("JEDEC ID: %02X %02X %02X\n", id[0], id[1], id[2]);
```

### 写 ILI9341 LCD 寄存器

```c
// 写命令
void lcd_write_cmd(uint8_t cmd) {
    HAL_GPIO_WritePin(LCD_DC_Port, LCD_DC_Pin, GPIO_PIN_RESET);  // DC=0→命令
    HAL_SPI_Transmit(&hspi1, &cmd, 1, 100);
}

// 写数据
void lcd_write_data(uint8_t data) {
    HAL_GPIO_WritePin(LCD_DC_Port, LCD_DC_Pin, GPIO_PIN_SET);    // DC=1→数据
    HAL_SPI_Transmit(&hspi1, &data, 1, 100);
}

// 写寄存器：先命令→后数据
void lcd_write_reg(uint8_t reg, uint8_t val) {
    lcd_write_cmd(reg);
    lcd_write_data(val);
}
```

## 选型速查

| 场景 | SPI 配置 | DMA | 理由 |
|------|----------|-----|------|
| 屏刷整帧 | 18Mbps | DMA | 数据量大，速度优先 |
| Flash 读写 | 9Mbps | DMA | 大块擦写，DMA 省 CPU |
| 读传感器 | 1-2Mbps | 轮询 | 数据短，开销 < 设置 DMA |
| 多设备切换 | 按设备调 | — | 每个设备模式可能不同 |

## 常见坑点

| 坑 | 原因 | 解决 |
|----|------|------|
| 读到全是 0xFF/0x00 | CPOL/CPHA 不匹配 | 对照芯片手册的 SPI 时序图 |
| SCK 无波形 | 没开 SPI 时钟 / AFIO 时钟 | `__HAL_RCC_SPI1_CLK_ENABLE()` |
| 接收数据错位 | 发命令后立刻读，数据还没准备好 | 加短延时或检查忙标志 |
| DMA 传输长度不匹配 | 收发 buffer 长度不同但用了同一 DMA 配置 | 收发两个 channel 各自配置 |
| 多设备操作时有一个不响应 | CS 引脚复用冲突 | 每个设备独立 CS，互斥拉低 |
| SPI 屏花屏 | 频率太高超出设备能力 | 降频试试，一般 9-18Mbps |
| 3.3V 主机接 5V SPI 从机 | 电平不匹配 | 加电平转换芯片，或用 5V-tolerant 引脚 |

## 相关笔记
- [[通信接口选型]] — USART/I2C/SPI/CAN/USB 对比
- [[DMA 原理与配置]] — SPI + DMA 通道映射
- [[TFT LCD 驱动（中景园）]] — SPI 驱动 LCD 实战
- [[W25QXX Flash 存储]] — SPI Flash 实战
