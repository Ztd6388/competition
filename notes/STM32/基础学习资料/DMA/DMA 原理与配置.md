---
level: 核心
tags: [STM32, DMA, 基础]
---

## 核心要点
DMA（直接存储器访问）让数据在**内存和外设之间**自动搬运，全程不需要 CPU。STM32F103 有 2 个 DMA 控制器（DMA1 7 通道 + DMA2 7 通道），每个通道绑定特定外设。ADC/USART/SPI/I2C 的高速数据搬运全靠它。

## 为什么需要 DMA

没有 DMA 时：CPU 收到一个字节 → 暂停手头工作 → 存到内存 → 回去继续。1000 字节就打断 1000 次，CPU 累死。

有 DMA 时：CPU 说一句"DMA 帮我收 1000 字节到 buffer" → DMA 在后台自动搬 → 搬完通知 CPU。CPU 全程空闲，可以做计算。

## 通道映射速查

| 外设 | DMA 通道 | 数据宽度 | 常用模式 |
|------|----------|----------|----------|
| ADC1 | DMA1_Channel1 | Half Word (16-bit) | Circular |
| USART1_TX | DMA1_Channel4 | Byte | Normal |
| USART1_RX | DMA1_Channel5 | Byte | Circular |
| SPI1_TX | DMA1_Channel3 | Byte | Normal |
| SPI1_RX | DMA1_Channel2 | Byte | Normal |
| I2C1_TX | DMA1_Channel6 | Byte | Normal |
| I2C1_RX | DMA1_Channel7 | Byte | Normal |

> CubeMX 中配置：Pinout → 外设 → DMA Settings → Add → 选 Channel 和 Direction。

## 两种工作模式

| 模式 | 行为 | 用完怎么办 | 适用 |
|------|------|-----------|------|
| **Normal** | 搬完指定数量后自动停 | 手动重调 `HAL_xxx_Start_DMA()` | 一次性发送 |
| **Circular** | 搬完一轮从头再搬，永远不停 | 不需要重启 | 连续采集（ADC） |

## 三个配置要点

### 1. 数据宽度要对齐
```c
// ADC 输出 16 位 → 用 uint16_t 数组
uint16_t adc_buf[8];
// DMA 设置：Peripheral Data Width = Half Word，Memory Data Width = Half Word

// USART 数据 8 位 → 用 uint8_t 数组
uint8_t  uart_buf[256];
// DMA 设置：Peripheral Data Width = Byte，Memory Data Width = Byte
```

### 2. 地址增长方向
- **内存地址**：要递增（`&buf[0]` → `&buf[1]` → `&buf[2]`...），才能填满整个数组
- **外设地址**：不递增（永远是同一个数据寄存器 `&USART1->DR`）

### 3. 传输方向
| 方向 | 含义 |
|------|------|
| Peripheral to Memory | 读外设→存内存（收数据：ADC/USART_RX） |
| Memory to Peripheral | 读内存→发外设（发数据：USART_TX/SPI_TX） |

## USART 收 + DMA（Circular + IDLE 中断）

DMA 独立应用的完整范例。不用 ADC，纯 USART 场景：

```c
#define RX_BUF_SIZE 256
uint8_t rx_buf[RX_BUF_SIZE];

// 初始化（CubeMX 自动生成 DMA Init 后手动启动）
HAL_UART_Receive_DMA(&huart1, rx_buf, RX_BUF_SIZE);
// DMA 自动循环：USART 每收到 1 字节 → DMA 塞进 rx_buf → 指针后移
// CPU 完全不知情，做自己的事

// IDLE 中断：总线空闲 = 一帧结束
void USART1_IRQHandler(void) {
    if (__HAL_UART_GET_FLAG(&huart1, UART_FLAG_IDLE)) {
        __HAL_UART_CLEAR_IDLEFLAG(&huart1);
        HAL_UART_DMAStop(&huart1);
        uint16_t len = RX_BUF_SIZE - __HAL_DMA_GET_COUNTER(huart1.hdmarx);
        // rx_buf[0] ~ rx_buf[len-1] 就是一帧数据
        process_data(rx_buf, len);
        HAL_UART_Receive_DMA(&huart1, rx_buf, RX_BUF_SIZE);  // 重启
    }
}
```

## 如何确认 DMA 搬了多少

```c
uint16_t remaining = __HAL_DMA_GET_COUNTER(huart1.hdmarx);  // 还剩多少没搬
uint16_t received  = BUFFER_SIZE - remaining;                // 已搬的 = 收了多少
// 这个操作在 Normal 模式搬完后 counter 归零
// Circular 模式下 counter 到零后自动重装 → 要用双缓冲
```

## 常见坑点

| 坑 | 原因 | 解决 |
|----|------|------|
| 数据错位 | buffer 类型和数据宽度不匹配 | Half Word 用 `uint16_t[]`，Byte 用 `uint8_t[]` |
| Circular 时数据被覆盖 | 处理太慢，DMA 已写了一圈回来 | 用双缓冲：处理 buf_A 时 DMA 写 buf_B |
| DMA 不触发 | 外设的 DMA 使能位没开 | 确认 DMA Init 中对应通道已使能 |
| 不同通道争抢总线 | DMA1 和 DMA2 同时访问同一总线 | 高优通道先跑 → 错开关键通道 |

## SPL 对照

```c
// SPL DMA 初始化
DMA_InitTypeDef dma = {
    .DMA_PeripheralBaseAddr = (uint32_t)&USART1->DR,
    .DMA_MemoryBaseAddr     = (uint32_t)rx_buf,
    .DMA_DIR                = DMA_DIR_PeripheralSRC,
    .DMA_BufferSize         = RX_BUF_SIZE,
    .DMA_PeripheralInc      = DMA_PeripheralInc_Disable,
    .DMA_MemoryInc          = DMA_MemoryInc_Enable,
    .DMA_PeripheralDataSize = DMA_PeripheralDataSize_Byte,
    .DMA_MemoryDataSize     = DMA_MemoryDataSize_Byte,
    .DMA_Mode               = DMA_Mode_Circular,
    .DMA_Priority           = DMA_Priority_High,
    .DMA_M2M                = DMA_M2M_Disable,
};
DMA_Init(DMA1_Channel5, &dma);
DMA_Cmd(DMA1_Channel5, ENABLE);

// 查看已搬多少
uint16_t remaining = DMA_GetCurrDataCounter(DMA1_Channel5);
uint16_t received  = RX_BUF_SIZE - remaining;

// 手动重装 Circular 计数器
DMA_Cmd(DMA1_Channel5, DISABLE);
DMA_SetCurrDataCounter(DMA1_Channel5, RX_BUF_SIZE);
DMA_Cmd(DMA1_Channel5, ENABLE);
```

> SPL 无 `__HAL_DMA_GET_COUNTER` 宏，用 `DMA_GetCurrDataCounter()` 代替。详见 [[SPL ADC 与 DMA]]。

## 相关笔记
- [[ADC 采样与 DMA]] — HAL 版本 ADC+DMA
- [[SPL ADC 与 DMA]] — SPL 版本 ADC+DMA
- [[USART 实战：IDLE+DMA+环形缓冲]] — USART + DMA 收不定长帧
- [[通信接口选型]] — 各通信外设对比
