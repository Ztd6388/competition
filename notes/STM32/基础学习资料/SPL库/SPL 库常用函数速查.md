---
level: 速查
tags: [STM32, 速查, SPL]
---

# SPL 库常用函数速查

每个外设最常用的 3-5 个 SPL 函数，对应 HAL 速查表，方便切换。

## GPIO

```c
GPIO_SetBits(GPIOB, GPIO_Pin_0);         // PB0 = 1
GPIO_ResetBits(GPIOB, GPIO_Pin_0);       // PB0 = 0
GPIO_WriteBit(GPIOB, GPIO_Pin_0, Bit_SET);   // 写单个位
GPIO_Write(GPIOB, 0x00FF);               // 整组写低 8 位
uint8_t v = GPIO_ReadInputDataBit(GPIOA, GPIO_Pin_1); // 读引脚
uint16_t w = GPIO_ReadInputData(GPIOA);  // 读整组
```

## USART

```c
USART_SendData(USART1, byte);             // 发一个字节
while (USART_GetFlagStatus(USART1, USART_FLAG_TC) == RESET); // 等发完
uint16_t d = USART_ReceiveData(USART1);   // 收一个字节
USART_ITConfig(USART1, USART_IT_RXNE, ENABLE);  // 开接收中断
USART_ITConfig(USART1, USART_IT_IDLE, ENABLE);  // 开 IDLE 中断
USART_GetITStatus(USART1, USART_IT_RXNE);       // 查中断标志
USART_ClearITPendingBit(USART1, USART_IT_RXNE); // 清中断标志
```

## I2C

```c
I2C_GenerateSTART(I2C1, ENABLE);                // 发起始位
while (!I2C_CheckEvent(I2C1, I2C_EVENT_MASTER_MODE_SELECT)); // 等就绪
I2C_Send7bitAddress(I2C1, addr, I2C_Direction_Transmitter); // 发地址+W
I2C_SendData(I2C1, data);                       // 发一字节
while (!I2C_CheckEvent(I2C1, I2C_EVENT_MASTER_BYTE_TRANSMITTED));
I2C_ReceiveData(I2C1);                          // 收一字节
I2C_GenerateSTOP(I2C1, ENABLE);                 // 发停止位
```

> SPL I2C 事件检查严格，顺序必须是 START→ADDR→TXE/RXNE→STOP。中断模式下在 `I2Cx_EV_IRQHandler` 中逐事件处理。

## SPI

```c
SPI_I2S_SendData(SPI1, byte);                   // 发一字节
while (SPI_I2S_GetFlagStatus(SPI1, SPI_I2S_FLAG_RXNE) == RESET); // 等收完
uint8_t v = SPI_I2S_ReceiveData(SPI1);          // 取收到的字节
SPI_I2S_ITConfig(SPI1, SPI_I2S_IT_RXNE, ENABLE); // 开中断
SPI_I2S_GetITStatus(SPI1, SPI_I2S_IT_RXNE);     // 查中断
```

## ADC

```c
ADC_SoftwareStartConvCmd(ADC1, ENABLE);          // 软件触发单次转换
while (ADC_GetFlagStatus(ADC1, ADC_FLAG_EOC) == RESET); // 等转换完
uint16_t v = ADC_GetConversionValue(ADC1);       // 读结果
ADC_DMACmd(ADC1, ENABLE);                        // 开 DMA
ADC_RegularChannelConfig(ADC1, ADC_Channel_0, 1, ADC_SampleTime_55Cycles5); // 配置通道
ADC_GetCalibrationStatus(ADC1);                  // 校准状态
```

## 定时器

```c
TIM_TimeBaseInit(TIM2, &tim_init);               // 基础初始化
TIM_Cmd(TIM2, ENABLE);                           // 使能定时器
TIM_ITConfig(TIM2, TIM_IT_Update, ENABLE);       // 开溢出中断
TIM_OC1Init(TIM3, &oc_init);                     // PWM 配置
TIM_SetCompare1(TIM3, pulse);                    // 改占空比
TIM_EncoderInterfaceConfig(TIM4, TIM_EncoderMode_TI12, ...); // 编码器模式
```

## DMA

```c
DMA_Init(DMA1_Channel1, &dma_init);              // 初始化通道
DMA_Cmd(DMA1_Channel1, ENABLE);                  // 使能通道
DMA_ITConfig(DMA1_Channel1, DMA_IT_TC, ENABLE);  // 开传输完成中断
uint16_t rem = DMA_GetCurrDataCounter(DMA1_Channel5); // 剩余传输数
DMA_ClearFlag(DMA1_FLAG_TC1);                    // 清完成标志
```

## 系统与中断

```c
// 时钟
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA, ENABLE);  // 使能 APB2 外设
RCC_APB1PeriphClockCmd(RCC_APB1Periph_USART2, ENABLE); // 使能 APB1 外设
RCC_AHBPeriphClockCmd(RCC_AHBPeriph_DMA1, ENABLE);     // 使能 AHB 外设

// 中断
NVIC_PriorityGroupConfig(NVIC_PriorityGroup_2);   // 2+2 优先级分组
NVIC_SetPriority(USART1_IRQn, 1);                  // 设抢占优先级
NVIC_EnableIRQ(USART1_IRQn);                       // 开中断

// SysTick
SysTick_Config(SystemCoreClock / 1000);            // 1ms 中断
```

## GPIO 配置模板（结构体初始化）

```c
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin   = GPIO_Pin_0 | GPIO_Pin_1;   // 多引脚
gpio.GPIO_Mode  = GPIO_Mode_Out_PP;           // 推挽输出
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOA, &gpio);
```

## USART 配置模板

```c
USART_InitTypeDef uart;
uart.USART_BaudRate            = 115200;
uart.USART_WordLength          = USART_WordLength_8b;
uart.USART_StopBits            = USART_StopBits_1;
uart.USART_Parity              = USART_Parity_No;
uart.USART_HardwareFlowControl = USART_HardwareFlowControl_None;
uart.USART_Mode                = USART_Mode_Rx | USART_Mode_Tx;
USART_Init(USART1, &uart);
USART_Cmd(USART1, ENABLE);
```

## 相关笔记

- [[SPL 库概述与工程模板]] — 工程搭建与操作范式
- [[HAL 库常用函数速查]] — HAL 版本函数速查
- [[STM32索引]] — STM32 知识库导航
