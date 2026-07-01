---
level: 核心
tags: [STM32, 通信, USART]
---

## 核心要点
USART 实战三板斧：(1) IDLE 中断 + DMA 收不定长数据；(2) 环形缓冲区（Ring Buffer）；(3) printf 重定向。基础阻塞收发只适合调试，实际项目用中断+DMA。

## IDLE + DMA：收不定长帧

```c
#define RX_BUF_SIZE 256
uint8_t rx_buf[RX_BUF_SIZE];

void USART1_Init(void) {
    __HAL_UART_ENABLE_IT(&huart1, UART_IT_IDLE);     // IDLE 中断
    HAL_UART_Receive_DMA(&huart1, rx_buf, RX_BUF_SIZE);
}

// USART1 中断服务（CubeMX 自动链接）
void USART1_IRQHandler(void) {
    if (__HAL_UART_GET_FLAG(&huart1, UART_FLAG_IDLE)) {
        __HAL_UART_CLEAR_IDLEFLAG(&huart1);  // 先清 flag
        // DMA 暂停→计算帧长→处理后重启 DMA
        HAL_UART_DMAStop(&huart1);
        uint16_t len = RX_BUF_SIZE - __HAL_DMA_GET_COUNTER(huart1.hdmarx);
        process_frame(rx_buf, len);  // 处理这帧
        HAL_UART_Receive_DMA(&huart1, rx_buf, RX_BUF_SIZE); // 重启
    }
}
```

## 环形缓冲区

```c
typedef struct {
    uint8_t  buf[256];
    volatile uint16_t head;  // 中断中写
    volatile uint16_t tail;  // 主循环中读
} RingBuf_t;

RingBuf_t rb = {0};

// 中断回调→入环
void HAL_UART_RxCpltCallback(UART_HandleTypeDef *huart) {
    uint16_t next = (rb.head + 1) % 256;
    if (next != rb.tail) {               // 未满
        rb.buf[rb.head] = rx_byte;
        rb.head = next;
    }
    HAL_UART_Receive_IT(&huart1, &rx_byte, 1); // 收下一个
}

// 主循环→出环
while (rb.tail != rb.head) {
    uint8_t byte = rb.buf[rb.tail];
    rb.tail = (rb.tail + 1) % 256;
    // 处理 byte
}
```

## printf 重定向

```c
int __io_putchar(int ch) {
    HAL_UART_Transmit(&huart1, (uint8_t*)&ch, 1, 100);
    return ch;
}

int _write(int file, char *ptr, int len) {
    HAL_UART_Transmit(&huart1, (uint8_t*)ptr, len, 100);
    return len;
}
// 然后直接 printf("ADC=%d\r\n", val);
```

## 协议解析（状态机）

```c
typedef enum { WAIT_HEAD, GET_LEN, GET_DATA, CHECK_CRC } ParserState_t;
ParserState_t ps = WAIT_HEAD;
uint8_t frame[64], idx = 0, exp_len = 0;

void parse_byte(uint8_t b) {
    switch (ps) {
    case WAIT_HEAD:
        if (b == 0xAA) { frame[0] = b; idx = 1; ps = GET_LEN; }
        break;
    case GET_LEN:
        exp_len = b; frame[idx++] = b; ps = GET_DATA;
        break;
    case GET_DATA:
        frame[idx++] = b;
        if (idx >= exp_len + 2) ps = CHECK_CRC;
        break;
    case CHECK_CRC:
        frame[idx++] = b;
        handle_frame(frame);  ps = WAIT_HEAD; idx = 0;
        break;
    }
}
```

## 常见坑点
- IDLE 中断触发后要**先清 flag 再停 DMA**→顺序反了会再次触发
- DMA 的 NDTR→接收数据量 = `buf_size - NDTR`→ HAL 有封装
- 波特率误差 > 3%→通信不稳定→换 11.0592MHz 晶振或调分频器

## 相关笔记
- [[通信接口选型]]
- [[DMA 原理与配置]]
