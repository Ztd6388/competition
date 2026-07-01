---
level: 速查
tags: [STM32, 速查, HAL]
---

# HAL 库常用函数速查

每个外设最常用的 3-5 个函数，不需要翻手册。

## GPIO

```c
HAL_GPIO_WritePin(port, pin, GPIO_PIN_SET);      // 引脚输出高
HAL_GPIO_WritePin(port, pin, GPIO_PIN_RESET);    // 引脚输出低
HAL_GPIO_TogglePin(port, pin);                    // 引脚翻转
GPIO_PinState s = HAL_GPIO_ReadPin(port, pin);   // 读引脚电平
```

## USART

```c
HAL_UART_Transmit(&huart1, buf, len, timeout);    // 阻塞发送
HAL_UART_Receive(&huart1, buf, len, timeout);     // 阻塞接收
HAL_UART_Transmit_IT(&huart1, buf, len);          // 中断发送
HAL_UART_Receive_IT(&huart1, buf, len);           // 中断接收（每次收一个）
HAL_UART_Transmit_DMA(&huart1, buf, len);         // DMA 发送
HAL_UART_Receive_DMA(&huart1, buf, len);          // DMA 接收
```

## I2C

```c
// 写设备：直接发 n 字节
HAL_I2C_Master_Transmit(&hi2c1, addr<<1, buf, n, 100);
// 读设备：发 1 字节命令→收 n 字节
HAL_I2C_Master_Transmit(&hi2c1, addr<<1, &reg, 1, 100);
HAL_I2C_Master_Receive(&hi2c1, addr<<1, buf, n, 100);
// 合并读写（Mem 操作）
HAL_I2C_Mem_Read(&hi2c1, addr<<1, reg, I2C_MEMADD_SIZE_8BIT, buf, n, 100);
// 设备在线？
HAL_I2C_IsDeviceReady(&hi2c1, addr<<1, 1, 10);
```

## SPI

```c
HAL_SPI_Transmit(&hspi1, buf, n, 100);            // 只发
HAL_SPI_Receive(&hspi1, buf, n, 100);             // 只收
HAL_SPI_TransmitReceive(&hspi1, tx, rx, n, 100);  // 全双工
```

## ADC

```c
HAL_ADC_Start(&hadc1);                            // 单次启动
HAL_ADC_Stop(&hadc1);                             // 停止
HAL_ADC_PollForConversion(&hadc1, 100);           // 等转换完
uint32_t v = HAL_ADC_GetValue(&hadc1);            // 读结果
HAL_ADC_Start_DMA(&hadc1, (uint32_t*)buf, n);     // DMA 连续采集
HAL_ADCEx_Calibration_Start(&hadc1);              // 校准（Init 之后调）
```

## 定时器

```c
HAL_TIM_Base_Init(&htim2);                        // 基础初始化
HAL_TIM_Base_Start_IT(&htim2);                    // 启动 + 开中断
HAL_TIM_PWM_Start(&htim2, CHANNEL);               // PWM 启动
__HAL_TIM_SET_COMPARE(&htim2, CH, pulse);         // 改占空比
HAL_TIM_Encoder_Start(&htim2, TIM_CHANNEL_ALL);   // 编码器模式
HAL_TIM_IC_Start_IT(&htim2, CH);                  // 输入捕获
```

## DMA

```c
HAL_UART_Receive_DMA(&huart1, buf, len);          // USART + DMA
HAL_ADC_Start_DMA(&hadc1, (uint32_t*)buf, n);     // ADC + DMA
uint16_t rem = __HAL_DMA_GET_COUNTER(huart1.hdmarx); // 剩余多少没搬
```

## 系统

```c
uint32_t t = HAL_GetTick();                        // 开机毫秒数
HAL_Delay(ms);                                     // 阻塞延时（调试用）
__HAL_RCC_GPIOA_CLK_ENABLE();                     // 使能 GPIOA 时钟
HAL_NVIC_SetPriority(IRQn, pre, sub);              // 设中断优先级
HAL_NVIC_EnableIRQ(IRQn);                          // 开中断
```

## Flash / RTC / 看门狗

```c
HAL_FLASH_Unlock();                               // 解锁 Flash
HAL_FLASHEx_Erase(&erase, &err);                  // 擦除
HAL_FLASH_Program(FLASH_TYPEPROGRAM_WORD, addr, data); // 写 32 位
HAL_FLASH_Lock();                                 // 加锁

HAL_RTC_SetTime(&hrtc, &time, RTC_FORMAT_BIN);    // 设时间
HAL_RTC_GetTime(&hrtc, &time, RTC_FORMAT_BIN);    // 读时间

HAL_IWDG_Refresh(&hiwdg);                         // 喂狗
```

## 回调函数（重写在 main.c）

```c
void HAL_GPIO_EXTI_Callback(uint16_t pin);        // GPIO 中断回调
void HAL_TIM_PeriodElapsedCallback(TIM_HandleTypeDef *htim); // 定时器溢出
void HAL_UART_RxCpltCallback(UART_HandleTypeDef *huart); // 串口收完
void HAL_ADC_ConvCpltCallback(ADC_HandleTypeDef *hadc); // ADC 转换完
```

## 相关笔记
- [[STM32索引]] — STM32 知识库导航
