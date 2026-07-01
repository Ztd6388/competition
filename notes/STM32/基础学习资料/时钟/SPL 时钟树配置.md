---
level: 核心
tags: [STM32, SPL, 时钟, 基础]
---

## 核心要点

SPL 的时钟配置比 HAL 更显式：启动后在 `SystemInit()` 中完成 PLL 锁定，用户只需调用一次 `SystemInit()` 即可获得 72MHz。与 HAL 不同，SPL 每个外设的时钟必须手动使能——`RCC_APB2PeriphClockCmd` 这类函数是 SPL 程序第一行标配。

## 时钟树（STM32F103）

```
HSE 8MHz (外部晶振)
  → PLL ×9 = 72MHz (PLLCLK)
      → SYSCLK = 72MHz
          ├── HCLK = 72MHz (AHB)
          ├── APB1 = 36MHz (外设时钟域1)
          └── APB2 = 72MHz (外设时钟域2)
```

## SystemInit() 做了什么

SPL 的 `system_stm32f10x.c` 中默认实现：

```c
void SystemInit(void) {
    // 1. 复位时钟配置
    RCC->CR |= RCC_CR_HSION;           // 先开 HSI
    RCC->CFGR = 0x00000000;            // 清配置
    RCC->CR &= ~(RCC_CR_HSEON | RCC_CR_PLLON | RCC_CR_CSSON);

    // 2. 配置 HSE + PLL
    RCC->CR |= RCC_CR_HSEON;           // 开外部晶振
    while (!(RCC->CR & RCC_CR_HSERDY)); // 等稳定起振

    RCC->CFGR |= RCC_CFGR_PLLSRC;      // PLL 源 = HSE
    RCC->CFGR |= RCC_CFGR_PLLMULL9;    // PLL ×9
    RCC->CR |= RCC_CR_PLLON;           // 开 PLL
    while (!(RCC->CR & RCC_CR_PLLRDY)); // 等 PLL 锁定

    // 3. 设 Flash 等待周期（72MHz 需要 2 个等待周期）
    FLASH->ACR |= FLASH_ACR_LATENCY_2;

    // 4. 配置总线分频
    RCC->CFGR |= RCC_CFGR_HPRE_DIV1;   // HCLK /1 = 72MHz
    RCC->CFGR |= RCC_CFGR_PPRE1_DIV2;  // APB1 /2 = 36MHz
    RCC->CFGR |= RCC_CFGR_PPRE2_DIV1;  // APB2 /1 = 72MHz

    // 5. 切换到 PLL 作为系统时钟
    RCC->CFGR |= RCC_CFGR_SW_PLL;
    while ((RCC->CFGR & RCC_CFGR_SWS) != RCC_CFGR_SWS_PLL);
}
```

> 启动文件 `Reset_Handler` 自动调用 `SystemInit()`，然后才进 `main()`。用户一般不需要手动再调。

## 外设时钟手动使能——SPL 最大特征

与 HAL 的 `__HAL_RCC_xxx_CLK_ENABLE()` 不同，SPL 需要知道每个外设挂在哪个总线上：

### APB2 外设（72MHz）

```c
RCC_APB2PeriphClockCmd(RCC_APB2Periph_AFIO, ENABLE);    // 复用 IO
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA, ENABLE);   // GPIO A~G
RCC_APB2PeriphClockCmd(RCC_APB2Periph_ADC1, ENABLE);    // ADC1/2
RCC_APB2PeriphClockCmd(RCC_APB2Periph_TIM1, ENABLE);    // 高级定时器
RCC_APB2PeriphClockCmd(RCC_APB2Periph_SPI1, ENABLE);    // SPI1
RCC_APB2PeriphClockCmd(RCC_APB2Periph_USART1, ENABLE);  // USART1
```

### APB1 外设（36MHz）

```c
RCC_APB1PeriphClockCmd(RCC_APB1Periph_TIM2, ENABLE);    // 通用定时器
RCC_APB1PeriphClockCmd(RCC_APB1Periph_TIM3, ENABLE);
RCC_APB1PeriphClockCmd(RCC_APB1Periph_USART2, ENABLE);  // USART2/3
RCC_APB1PeriphClockCmd(RCC_APB1Periph_I2C1, ENABLE);    // I2C1/2
RCC_APB1PeriphClockCmd(RCC_APB1Periph_SPI2, ENABLE);    // SPI2
```

### AHB 外设

```c
RCC_AHBPeriphClockCmd(RCC_AHBPeriph_DMA1, ENABLE);      // DMA
RCC_AHBPeriphClockCmd(RCC_AHBPeriph_SRAM, ENABLE);
```

## 查询当前频率

```c
uint32_t sysclk = SystemCoreClock;  // 全局变量，SystemInit 后自动更新

// 手动计算（SystemCoreClock 可能不准时用）
void RCC_GetClocksFreq(RCC_ClocksTypeDef* RCC_Clocks);
// RCC_Clocks->SYSCLK_Frequency, HCLK_Frequency, PCLK1_Frequency, PCLK2_Frequency
```

## 切换时钟源示例

```c
// 切回 HSI（省电调试，8MHz）
RCC_SYSCLKConfig(RCC_SYSCLKSource_HSI);
while (RCC_GetSYSCLKSource() != 0x00);  // 确认切换

// 切 HSE（外部晶振）
RCC_SYSCLKConfig(RCC_SYSCLKSource_HSE);
while (RCC_GetSYSCLKSource() != 0x04);

// 切 PLL（标准 72MHz）
RCC_SYSCLKConfig(RCC_SYSCLKSource_PLLCLK);
while (RCC_GetSYSCLKSource() != 0x08);
```

## 常见坑点

- **SystemCoreClock 未更新**：手动修改时钟后要手动更新 `SystemCoreClock` 全局变量，否则 `SysTick_Config` 计算的定时不准
- **Flash 等待周期忘设**：>24MHz 需要 FLASH_Latency_1、>48MHz 需要 FLASH_Latency_2——忘设导致程序跑飞
- **外设挂在错误的总线上开时钟**：I2C1 在 APB1 而非 APB2→用了 `RCC_APB2PeriphClockCmd` 无效
- **HSE 不起振自动回退**：外部晶振坏了→芯片静默切回 HSI→程序跑得更慢但不报任何错误

## 相关笔记

- [[SPL 库概述与工程模板]] — SPL 工程搭建
- [[时钟树配置]] — HAL 版本对比
- [[SPL 定时器与 PWM]] — 定时器时钟计算
