---
level: 核心
tags: [STM32, SPL, 中断, 基础]
---

## 核心要点

SPL 的中断管理比 HAL 更手动：NVIC 需要 `NVIC_InitTypeDef` 结构体配置，外设中断用 `xxx_ITConfig` 使能，中断服务函数写在 `stm32f10x_it.c` 中。优先级分组、抢占/响应优先级、以及 ISR 中标志位的处理都需显式管理。

## 中断优先级配置

### NVIC 优先级分组

```c
// 必须在 main() 最开始调一次
NVIC_PriorityGroupConfig(NVIC_PriorityGroup_2);
// 2 位抢占 + 2 位响应 = 每组 0~3
```

| 分组 | 抢占位数 | 响应位数 | 抢占级数 |
|------|---------|---------|---------|
| NVIC_PriorityGroup_0 | 0 | 4 | 0（不抢占） |
| NVIC_PriorityGroup_1 | 1 | 3 | 0~1 |
| NVIC_PriorityGroup_2 | 2 | 2 | 0~3 |
| NVIC_PriorityGroup_3 | 3 | 1 | 0~7 |
| NVIC_PriorityGroup_4 | 4 | 0 | 0~15 |

### 配置具体中断

```c
NVIC_InitTypeDef nvic;
nvic.NVIC_IRQChannel = USART1_IRQn;        // 中断源
nvic.NVIC_IRQChannelPreemptionPriority = 1; // 抢占优先级
nvic.NVIC_IRQChannelSubPriority = 0;        // 响应优先级
nvic.NVIC_IRQChannelCmd = ENABLE;           // 使能
NVIC_Init(&nvic);
```

## GPIO 外部中断

### 配置步骤

```c
// 1. 时钟
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA | RCC_APB2Periph_AFIO, ENABLE);

// 2. GPIO 配置为浮空输入（EXTI 输入）
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin  = GPIO_Pin_0;
gpio.GPIO_Mode = GPIO_Mode_IPU;  // 上拉输入
GPIO_Init(GPIOA, &gpio);

// 3. 连接 EXTI 线到 GPIO 端口
GPIO_EXTILineConfig(GPIO_PortSourceGPIOA, GPIO_PinSource0);

// 4. 配置 EXTI
EXTI_InitTypeDef exti;
exti.EXTI_Line    = EXTI_Line0;
exti.EXTI_Mode    = EXTI_Mode_Interrupt;
exti.EXTI_Trigger = EXTI_Trigger_Falling;  // 下降沿触发
exti.EXTI_LineCmd = ENABLE;
EXTI_Init(&exti);

// 5. NVIC 配置
NVIC_InitTypeDef nvic;
nvic.NVIC_IRQChannel = EXTI0_IRQn;
nvic.NVIC_IRQChannelPreemptionPriority = 2;
nvic.NVIC_IRQChannelSubPriority = 0;
nvic.NVIC_IRQChannelCmd = ENABLE;
NVIC_Init(&nvic);
```

### 中断服务函数（stm32f10x_it.c）

```c
void EXTI0_IRQHandler(void) {
    if (EXTI_GetITStatus(EXTI_Line0) != RESET) {
        // 极短的处理——只设标志位
        flag_button_pressed = 1;

        EXTI_ClearITPendingBit(EXTI_Line0);  // 清标志
    }
}
```

## 外设中断配置模式

SPL 外设中断遵循统一模式：

```c
// 1. NVIC 配置（同上）
// 2. 外设中断使能
USART_ITConfig(USART1, USART_IT_RXNE, ENABLE);
// 3. ISR 中查标志→处理→清标志
```

### USART 接收中断示例

```c
void USART1_IRQHandler(void) {
    if (USART_GetITStatus(USART1, USART_IT_RXNE) != RESET) {
        uint8_t data = USART_ReceiveData(USART1);  // 读 DR 自动清 RXNE
        // 处理 data
    }
    if (USART_GetITStatus(USART1, USART_IT_IDLE) != RESET) {
        // 帧结束
        uint8_t dummy = USART1->SR;  // 读 SR
        dummy = USART1->DR;          // 读 DR 清 IDLE
        flag_frame_done = 1;
    }
}
```

## ISR 中直接写寄存器（绕过 SPL）

和 HAL 一样，SPL 的 ISR 也可以直接操作寄存器以降低延迟：

```c
void I2C1_EV_IRQHandler(void) {
    if (I2C1->SR1 & I2C_SR1_RXNE) {
        rx_data = (uint8_t)(I2C1->DR);  // 直接读 DR 清标志
    }
}
```

## 中断设计原则

- **ISR 极短**：只读数据 + 设标志位，主循环处理
- **volatile 变量**：ISR 和主循环共享的变量必须加 `volatile`
- **不使用阻塞延时**：ISR 中不做 `Delay_ms` 或循环等待
- **先清标志再处理**：避免退出时标志位未清→反复进 ISR

## 常用中断向量名速查

| 中断源 | IRQn 名称 | ISR 函数名 |
|--------|----------|-----------|
| EXTI0 | EXTI0_IRQn | EXTI0_IRQHandler |
| EXTI1 | EXTI1_IRQn | EXTI1_IRQHandler |
| EXTI9_5 | EXTI9_5_IRQn | EXTI9_5_IRQHandler |
| USART1 | USART1_IRQn | USART1_IRQHandler |
| TIM2 | TIM2_IRQn | TIM2_IRQHandler |
| I2C1_EV | I2C1_EV_IRQn | I2C1_EV_IRQHandler |
| DMA1_Channel1 | DMA1_Channel1_IRQn | DMA1_Channel1_IRQHandler |

## 常见坑点

- **NVIC_PriorityGroupConfig 要最先调**：在 main 开头任何中断配置之前
- **同一个 EXTI line 只能用一个引脚**：PA0 和 PB0 不能同时用 EXTI0
- **忘清中断标志**：退出 ISR 后立马再次进入→用 `GetITStatus` 确认后再清
- **EXTI 忘开 AFIO 时钟**：没有 `RCC_APB2Periph_AFIO`→EXTI 配置无效

## 相关笔记

- [[外部中断与 NVIC]] — HAL 版本对比
- [[SPL GPIO 配置与使用]] — GPIO 输入配置
- [[SPL USART 通信]] — 串口中断实战
