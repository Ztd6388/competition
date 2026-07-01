---
level: 核心
tags: [STM32, SPL, 通信, USART]
---

## 核心要点

SPL 的 USART 操作比 HAL 简练：`USART_SendData` 发一个字节，`USART_ReceiveData` 收一个字节，中断用 `USART_ITConfig` 使能。IDLE 中断在 SPL 中处理也比 HAL 更直接——手动读 SR/DR 清标志即可。

## 基础配置

```c
// 1. 时钟：USART1 在 APB2，USART2/3 在 APB1
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA | RCC_APB2Periph_USART1, ENABLE);

// 2. GPIO：TX→复用推挽，RX→浮空输入
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin   = GPIO_Pin_9;           // TX
gpio.GPIO_Mode  = GPIO_Mode_AF_PP;
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOA, &gpio);

gpio.GPIO_Pin  = GPIO_Pin_10;           // RX
gpio.GPIO_Mode = GPIO_Mode_IN_FLOATING;
GPIO_Init(GPIOA, &gpio);

// 3. USART 参数
USART_InitTypeDef uart;
uart.USART_BaudRate            = 115200;
uart.USART_WordLength          = USART_WordLength_8b;
uart.USART_StopBits            = USART_StopBits_1;
uart.USART_Parity              = USART_Parity_No;
uart.USART_HardwareFlowControl = USART_HardwareFlowControl_None;
uart.USART_Mode                = USART_Mode_Rx | USART_Mode_Tx;
USART_Init(USART1, &uart);

// 4. 使能
USART_Cmd(USART1, ENABLE);
```

## 阻塞收发

```c
// 发送单字节
USART_SendData(USART1, byte);
while (USART_GetFlagStatus(USART1, USART_FLAG_TC) == RESET); // 等发完

// 接收单字节
while (USART_GetFlagStatus(USART1, USART_FLAG_RXNE) == RESET); // 等收完
uint8_t data = USART_ReceiveData(USART1);
```

## 中断接收

### 配置

```c
// NVIC
NVIC_InitTypeDef nvic;
nvic.NVIC_IRQChannel = USART1_IRQn;
nvic.NVIC_IRQChannelPreemptionPriority = 1;
nvic.NVIC_IRQChannelSubPriority = 0;
nvic.NVIC_IRQChannelCmd = ENABLE;
NVIC_Init(&nvic);

// 开中断
USART_ITConfig(USART1, USART_IT_RXNE, ENABLE);
USART_ITConfig(USART1, USART_IT_IDLE, ENABLE);
```

### ISR 实现

```c
void USART1_IRQHandler(void) {
    // 接收中断
    if (USART_GetITStatus(USART1, USART_IT_RXNE) != RESET) {
        rx_buf[rx_idx++] = USART_ReceiveData(USART1);  // 读自动清 RXNE
        if (rx_idx >= BUF_SIZE) rx_idx = 0;  // 环形
    }
    // IDLE 中断：帧结束
    if (USART_GetITStatus(USART1, USART_IT_IDLE) != RESET) {
        uint8_t dummy = USART1->SR;   // 必须读 SR
        dummy = USART1->DR;           // 再读 DR 才能清 IDLE
        frame_ready = 1;
    }
}
```

> **清 IDLE 标志的关键**：先读 `USART1->SR`，再读 `USART1->DR`。这是芯片硬件要求的时序，很多 SPL 新手栽在这里。

## DMA 接收（IDLE + DMA）

```c
#define DMA_BUF_SIZE 256
uint8_t dma_buf[DMA_BUF_SIZE];

// DMA 配置
DMA_InitTypeDef dma;
DMA_DeInit(DMA1_Channel5);  // USART1_RX = DMA1_Channel5
dma.DMA_PeripheralBaseAddr = (uint32_t)&USART1->DR;
dma.DMA_MemoryBaseAddr     = (uint32_t)dma_buf;
dma.DMA_DIR                = DMA_DIR_PeripheralSRC;
dma.DMA_BufferSize         = DMA_BUF_SIZE;
dma.DMA_PeripheralInc      = DMA_PeripheralInc_Disable;
dma.DMA_MemoryInc          = DMA_MemoryInc_Enable;
dma.DMA_PeripheralDataSize = DMA_PeripheralDataSize_Byte;
dma.DMA_MemoryDataSize     = DMA_MemoryDataSize_Byte;
dma.DMA_Mode               = DMA_Mode_Circular;
dma.DMA_Priority           = DMA_Priority_High;
dma.DMA_M2M                = DMA_M2M_Disable;
DMA_Init(DMA1_Channel5, &dma);

// 启动
USART_DMACmd(USART1, USART_DMAReq_Rx, ENABLE);  // USART→DMA 链路
DMA_Cmd(DMA1_Channel5, ENABLE);

// IDLE 中断中计算帧长
void USART1_IRQHandler(void) {
    if (USART_GetITStatus(USART1, USART_IT_IDLE) != RESET) {
        uint8_t dummy = USART1->SR; dummy = USART1->DR;  // 清 IDLE
        uint16_t len = DMA_BUF_SIZE - DMA_GetCurrDataCounter(DMA1_Channel5);
        process_frame(dma_buf, len);
        // Circular 模式：DMA 自动循环，无需重启
    }
}
```

## printf 重定向

```c
// 方式一：重定向 fputc（Keil 环境）
int fputc(int ch, FILE *f) {
    USART_SendData(USART1, (uint8_t)ch);
    while (USART_GetFlagStatus(USART1, USART_FLAG_TC) == RESET);
    return ch;
}

// 方式二：重定向 _write（GCC 环境）
int _write(int file, char *ptr, int len) {
    for (int i = 0; i < len; i++) {
        USART_SendData(USART1, ptr[i]);
        while (USART_GetFlagStatus(USART1, USART_FLAG_TC) == RESET);
    }
    return len;
}
```

## 协议解析（状态机）

和 HAL 一样，SPL 中收数据后同样用状态机解析帧格式：

```c
typedef enum { WAIT_HEAD, GET_LEN, GET_DATA, CHECK_SUM } State;
State ps = WAIT_HEAD;
uint8_t frame[64], idx = 0, data_len;

void parse_byte(uint8_t b) {
    switch (ps) {
    case WAIT_HEAD:
        if (b == 0xAA) { frame[0] = b; idx = 1; ps = GET_LEN; }
        break;
    case GET_LEN:
        data_len = b; frame[idx++] = b; ps = GET_DATA;
        break;
    case GET_DATA:
        frame[idx++] = b;
        if (idx >= data_len + 2) ps = CHECK_SUM;
        break;
    case CHECK_SUM:
        frame[idx++] = b;
        process_frame(frame); ps = WAIT_HEAD; idx = 0;
        break;
    }
}
```

## 常见坑点

- **清 IDLE 必须读 SR 再读 DR**：只读 DR 清不掉→反复进 ISR
- **波特率误差**：SPL 标准库 72MHz 下 115200 误差约 0.8%——可接受；9600 完全没问题
- **USART1 在 APB2，USART2/3 在 APB1**：开时钟时别搞混
- **忘使能 `USART_Mode_Rx`**：只设了 Tx→收不到数据

## 相关笔记

- [[USART 实战：IDLE+DMA+环形缓冲]] — HAL 版本对比
- [[SPL 库概述与工程模板]] — SPL 工程搭建
- [[SPL 外部中断与 NVIC]] — 中断配置详解
