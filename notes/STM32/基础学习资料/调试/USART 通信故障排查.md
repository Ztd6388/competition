---
level: 进阶
tags: [STM32, 调试, USART]
---

# USART 通信故障排查

## 症状：乱码

```c
// 1. 波特率不对 → 两端的波特率、数据位、停止位、校验位必须一致
//    常用：115200, 8N1（8 位数据，无校验，1 位停止）

// 2. 时钟不准 → HSI 精度 ±1%，HSE ±20ppm
//    HSI 配 115200 实际可能是 114000→乱码→换 HSE
```

## 症状：收到 0x00 或 FF

- `RX`/`TX` 接反了 → 交叉接：STM32 TX → 模块 RX，STM32 RX → 模块 TX
- GND 没共地 → 必须共地

## 症状：IDLE 中断不触发

```c
// 先清 flag，再停 DMA！顺序错了会再次触发
__HAL_UART_CLEAR_IDLEFLAG(&huart1);  // 1️⃣ 先清
HAL_UART_DMAStop(&huart1);           // 2️⃣ 再停
```

## 症状：DMA 收到的数据长度不对

```c
// RX_BUF_SIZE = 256
uint16_t len = RX_BUF_SIZE - __HAL_DMA_GET_COUNTER(huart1.hdmarx);
// NDTR = 剩余没装的数据量
// 已经收到的 = 总长度 - 剩余
```

## 症状：printf 不输出

```c
// 必须重定向 _write
int _write(int file, char *ptr, int len) {
    HAL_UART_Transmit(&huart1, (uint8_t*)ptr, len, 100);
    return len;
}
```

## SPL 对照

```c
// IDLE 中断处理（SPL 方式）
void USART1_IRQHandler(void) {
    if (USART_GetITStatus(USART1, USART_IT_IDLE)) {
        USART_ReceiveData(USART1);             // 读 DR 清 IDLE
        DMA_Cmd(DMA1_Channel5, DISABLE);       // 停 DMA
        uint16_t len = RX_BUF_SIZE - DMA_GetCurrDataCounter(DMA1_Channel5);
        process_data(rx_buf, len);
        DMA_SetCurrDataCounter(DMA1_Channel5, RX_BUF_SIZE);  // 重装
        DMA_Cmd(DMA1_Channel5, ENABLE);        // 重启
    }
}

// 数据长度 = 缓冲区总长 - DMA 剩余计数
uint16_t len = RX_BUF_SIZE - DMA_GetCurrDataCounter(DMA1_Channel5);

// printf 重定向（SPL 方式，用 _write + fputc 均可）
int fputc(int ch, FILE *f) {
    while (!(USART1->SR & USART_FLAG_TXE));
    USART1->DR = (uint8_t)ch;
    return ch;
}
```

> SPL 清 IDLE 靠读 DR，而非 `__HAL_UART_CLEAR_IDLEFLAG`。详见 [[SPL USART 通信]]。

## 相关笔记
- [[USART 实战：IDLE+DMA+环形缓冲]] — HAL 版本
- [[SPL USART 通信]] — SPL 版本
- [[SPL 常见问题与调试]]
- [[通信接口选型]]
