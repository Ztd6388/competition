---
level: 核心
tags: [STM32, SPL, 通信, SPI, 基础]
---

## 核心要点

SPL 的 SPI 操作直接用 `SPI_I2S_SendData`/`SPI_I2S_ReceiveData`，发一个的同时收一个——这是 SPI 的本质。SPL 没有 HAL 的 `TransmitReceive` 封装，需要用标志位轮询完成。多设备共用时通过 GPIO 手动片选切换。

## 基础配置（全双工主机）

```c
// 1. 时钟：SPI1 在 APB2，SPI2 在 APB1
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA | RCC_APB2Periph_SPI1, ENABLE);

// 2. GPIO：SCK/MOSI 复用推挽，MISO 浮空输入，NSS 通用推挽（手动片选）
GPIO_InitTypeDef gpio;
// SCK=PA5, MOSI=PA7
gpio.GPIO_Pin   = GPIO_Pin_5 | GPIO_Pin_7;
gpio.GPIO_Mode  = GPIO_Mode_AF_PP;
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOA, &gpio);
// MISO=PA6
gpio.GPIO_Pin  = GPIO_Pin_6;
gpio.GPIO_Mode = GPIO_Mode_IN_FLOATING;
GPIO_Init(GPIOA, &gpio);
// NSS=PA4（手动片选）
gpio.GPIO_Pin  = GPIO_Pin_4;
gpio.GPIO_Mode = GPIO_Mode_Out_PP;
GPIO_Init(GPIOA, &gpio);
GPIO_SetBits(GPIOA, GPIO_Pin_4);  // 初始拉高

// 3. SPI 参数
SPI_InitTypeDef spi;
spi.SPI_Direction         = SPI_Direction_2Lines_FullDuplex;
spi.SPI_Mode              = SPI_Mode_Master;
spi.SPI_DataSize          = SPI_DataSize_8b;
spi.SPI_CPOL              = SPI_CPOL_Low;        // Mode 0
spi.SPI_CPHA              = SPI_CPHA_1Edge;
spi.SPI_NSS               = SPI_NSS_Soft;        // 软件 NSS
spi.SPI_BaudRatePrescaler = SPI_BaudRatePrescaler_8;  // 72/8=9MHz
spi.SPI_FirstBit          = SPI_FirstBit_MSB;
spi.SPI_CRCPolynomial     = 7;
SPI_Init(SPI1, &spi);

// 4. 使能
SPI_Cmd(SPI1, ENABLE);
```

## 基本收发

### 单字节收发

```c
uint8_t SPI_TransferByte(SPI_TypeDef* SPIx, uint8_t tx_data) {
    // 等待发送缓冲区空
    while (SPI_I2S_GetFlagStatus(SPIx, SPI_I2S_FLAG_TXE) == RESET);
    SPI_I2S_SendData(SPIx, tx_data);
    // 等待接收缓冲区非空
    while (SPI_I2S_GetFlagStatus(SPIx, SPI_I2S_FLAG_RXNE) == RESET);
    return SPI_I2S_ReceiveData(SPIx);
}
```

> 关键点：SPI 全双工——发的同时也在收。即使只读数据，也要发 Dummy Byte（通常是 0xFF）来产生 SCK 时钟。

### 多字节发送

```c
void SPI_WriteBytes(SPI_TypeDef* SPIx, uint8_t* data, uint16_t len) {
    while (len--) {
        while (SPI_I2S_GetFlagStatus(SPIx, SPI_I2S_FLAG_TXE) == RESET);
        SPI_I2S_SendData(SPIx, *data++);
    }
    // 等最后一个字节发完
    while (SPI_I2S_GetFlagStatus(SPIx, SPI_I2S_FLAG_BSY) == SET);
    // 清 RXNE（读一次 DR 丢掉）
    SPI_I2S_ReceiveData(SPIx);
}
```

### 多字节接收

```c
void SPI_ReadBytes(SPI_TypeDef* SPIx, uint8_t cmd, uint8_t* buf, uint16_t len) {
    // 先发命令
    SPI_TransferByte(SPIx, cmd);
    // 发 Dummy 读回数据
    for (uint16_t i = 0; i < len; i++) {
        buf[i] = SPI_TransferByte(SPIx, 0xFF);
    }
}
```

## DMA 高速传输

```c
#define SPI_BUF_SZ 512
uint8_t tx_buf[SPI_BUF_SZ], rx_buf[SPI_BUF_SZ];

// TX DMA = DMA1_Channel3, RX DMA = DMA1_Channel2
DMA_InitTypeDef dma_tx, dma_rx;

DMA_DeInit(DMA1_Channel3);
dma_tx.DMA_PeripheralBaseAddr = (uint32_t)&SPI1->DR;
dma_tx.DMA_MemoryBaseAddr     = (uint32_t)tx_buf;
dma_tx.DMA_DIR                = DMA_DIR_PeripheralDST;  // 内存→外设
dma_tx.DMA_BufferSize         = SPI_BUF_SZ;
dma_tx.DMA_PeripheralInc      = DMA_PeripheralInc_Disable;
dma_tx.DMA_MemoryInc          = DMA_MemoryInc_Enable;
dma_tx.DMA_PeripheralDataSize = DMA_PeripheralDataSize_Byte;
dma_tx.DMA_MemoryDataSize     = DMA_MemoryDataSize_Byte;
dma_tx.DMA_Mode               = DMA_Mode_Normal;
dma_tx.DMA_Priority           = DMA_Priority_High;
dma_tx.DMA_M2M                = DMA_M2M_Disable;
DMA_Init(DMA1_Channel3, &dma_tx);

DMA_DeInit(DMA1_Channel2);
dma_rx.DMA_PeripheralBaseAddr = (uint32_t)&SPI1->DR;
dma_rx.DMA_MemoryBaseAddr     = (uint32_t)rx_buf;
dma_rx.DMA_DIR                = DMA_DIR_PeripheralSRC;  // 外设→内存
// ... 其余同 tx
DMA_Init(DMA1_Channel2, &dma_rx);

// 启动
SPI_I2S_DMACmd(SPI1, SPI_I2S_DMAReq_Tx | SPI_I2S_DMAReq_Rx, ENABLE);
DMA_Cmd(DMA1_Channel3, ENABLE);  // TX
DMA_Cmd(DMA1_Channel2, ENABLE);  // RX

// 等完成
while (DMA_GetFlagStatus(DMA1_FLAG_TC3) == RESET);  // TX 完
while (DMA_GetFlagStatus(DMA1_FLAG_TC2) == RESET);  // RX 完
```

## 多设备共用 SPI（手动片选）

```c
#define CS_LCD_L()   GPIO_ResetBits(GPIOA, GPIO_Pin_4)
#define CS_LCD_H()   GPIO_SetBits(GPIOA, GPIO_Pin_4)
#define CS_FLASH_L() GPIO_ResetBits(GPIOA, GPIO_Pin_3)
#define CS_FLASH_H() GPIO_SetBits(GPIOA, GPIO_Pin_3)

// 操作 LCD
CS_LCD_L();
SPI_WriteBytes(SPI1, lcd_cmd, len);
CS_LCD_H();

// 操作 Flash——共用 SPI1，切换 CS
CS_FLASH_L();
SPI_TransferByte(SPI1, 0x9F);  // JEDEC ID 命令
uint8_t id[3];
id[0] = SPI_TransferByte(SPI1, 0xFF);
id[1] = SPI_TransferByte(SPI1, 0xFF);
id[2] = SPI_TransferByte(SPI1, 0xFF);
CS_FLASH_H();
```

## 跨设备 SPI 模式切换

不同从机可能要求不同 CPOL/CPHA，切换时重新 Init：

```c
void SPI_SetMode(SPI_TypeDef* SPIx, uint16_t cpol, uint16_t cpha) {
    SPI_Cmd(SPIx, DISABLE);
    SPIx->CR1 &= ~(SPI_CR1_CPOL | SPI_CR1_CPHA);
    SPIx->CR1 |= cpol | cpha;
    SPI_Cmd(SPIx, ENABLE);
}

// 设备 A：Mode 0
SPI_SetMode(SPI1, SPI_CPOL_Low, SPI_CPHA_1Edge);
// 设备 B：Mode 3
SPI_SetMode(SPI1, SPI_CPOL_High, SPI_CPHA_2Edge);
```

## 四种工作模式（与 HAL 完全相同）

| 模式 | CPOL | CPHA | SPL 宏 |
|------|------|------|--------|
| Mode 0 | 0 | 0 | `SPI_CPOL_Low, SPI_CPHA_1Edge` |
| Mode 1 | 0 | 1 | `SPI_CPOL_Low, SPI_CPHA_2Edge` |
| Mode 2 | 1 | 0 | `SPI_CPOL_High, SPI_CPHA_1Edge` |
| Mode 3 | 1 | 1 | `SPI_CPOL_High, SPI_CPHA_2Edge` |

## 常见坑点

- **收到全 0xFF/0x00**：CPOL/CPHA 不匹配→对照器件手册再配置
- **忘读 DR 导致溢出**：发完必须读 DR 丢掉垃圾数据，否则 OVR 置位后无法继续收
- **NSS 用硬件模式但接了手动 CS**：SPI 会自动拉 NSS 造成冲突→一律用 `SPI_NSS_Soft`
- **BSY 标志不降**：写配置寄存器时频繁开关 SPI_Cmd 可能卡 BSY→先 Disable 再改配置

## 相关笔记

- [[SPI 实战：多设备与 DMA 高速传输]] — HAL 版本对比
- [[SPL USART 通信]] — USART 对比
- [[SPL I2C 通信]] — I2C 对比
