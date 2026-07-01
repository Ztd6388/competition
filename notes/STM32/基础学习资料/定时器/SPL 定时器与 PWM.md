---
level: 核心
tags: [STM32, SPL, 定时器, 基础]
---

## 核心要点

SPL 定时器操作思路和 HAL 一致但更直接：`TIM_TimeBaseInit` 配基础参数 → `TIM_OCxInit` 配 PWM 通道 → `TIM_Cmd` 使能。无句柄封装，直接操作 `TIM_TypeDef*` 指针。

## 核心公式

$$f_{out} = \frac{TimerClock}{(PSC + 1) \times (ARR + 1)}$$

> APB1 定时器（TIM2~7）时钟 = APB1×2 = 72MHz（当 APB1 分频 > 1 时）

## 定时中断

```c
// 1. 时钟
RCC_APB1PeriphClockCmd(RCC_APB1Periph_TIM2, ENABLE);

// 2. 基础配置
TIM_TimeBaseInitTypeDef tim;
tim.TIM_Prescaler         = 71;     // 72MHz / 72 = 1MHz
tim.TIM_Period            = 999;    // 1MHz / 1000 = 1kHz
tim.TIM_ClockDivision     = TIM_CKD_DIV1;
tim.TIM_CounterMode       = TIM_CounterMode_Up;
TIM_TimeBaseInit(TIM2, &tim);

// 3. 开中断
TIM_ITConfig(TIM2, TIM_IT_Update, ENABLE);

// 4. NVIC
NVIC_InitTypeDef nvic;
nvic.NVIC_IRQChannel = TIM2_IRQn;
nvic.NVIC_IRQChannelPreemptionPriority = 2;
nvic.NVIC_IRQChannelSubPriority = 0;
nvic.NVIC_IRQChannelCmd = ENABLE;
NVIC_Init(&nvic);

// 5. 启动
TIM_Cmd(TIM2, ENABLE);
```

### 中断服务函数

```c
void TIM2_IRQHandler(void) {
    if (TIM_GetITStatus(TIM2, TIM_IT_Update) != RESET) {
        TIM_ClearITPendingBit(TIM2, TIM_IT_Update);
        ms_count++;  // 每 1ms 递增
    }
}
```

## PWM 输出

```c
// 1. 时钟 + GPIO（复用推挽）
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA, ENABLE);
RCC_APB1PeriphClockCmd(RCC_APB1Periph_TIM2, ENABLE);

// PA0 = TIM2_CH1
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin   = GPIO_Pin_0;
gpio.GPIO_Mode  = GPIO_Mode_AF_PP;
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOA, &gpio);

// 2. 定时器基础配置
TIM_TimeBaseInitTypeDef tim;
tim.TIM_Prescaler     = 71;       // 72M/72 = 1MHz
tim.TIM_Period        = 999;      // 1M/1000 = 1kHz PWM 周期
tim.TIM_ClockDivision = TIM_CKD_DIV1;
tim.TIM_CounterMode   = TIM_CounterMode_Up;
TIM_TimeBaseInit(TIM2, &tim);

// 3. PWM 通道配置
TIM_OCInitTypeDef oc;
oc.TIM_OCMode      = TIM_OCMode_PWM1;
oc.TIM_OutputState = TIM_OutputState_Enable;
oc.TIM_Pulse       = 500;         // 占空比 = 500/1000 = 50%
oc.TIM_OCPolarity  = TIM_OCPolarity_High;
TIM_OC1Init(TIM2, &oc);

// 4. 预装载（避免改占空比时产生毛刺）
TIM_OC1PreloadConfig(TIM2, TIM_OCPreload_Enable);

// 5. 启动
TIM_ARRPreloadConfig(TIM2, ENABLE);
TIM_Cmd(TIM2, ENABLE);
```

### 动态调占空比

```c
TIM_SetCompare1(TIM2, 750);  // 75%
TIM_SetCompare2(TIM2, 250);  // CH2 = 25%
```

## 输入捕获（测频率/脉宽）

```c
// 配置 TIM3_CH1 为输入捕获（上升沿）
TIM_ICInitTypeDef ic;
ic.TIM_Channel     = TIM_Channel_1;
ic.TIM_ICPolarity  = TIM_ICPolarity_Rising;
ic.TIM_ICSelection = TIM_ICSelection_DirectTI;
ic.TIM_ICPrescaler = TIM_ICPSC_DIV1;
ic.TIM_ICFilter    = 0;
TIM_ICInit(TIM3, &ic);

TIM_ITConfig(TIM3, TIM_IT_CC1, ENABLE);
TIM_Cmd(TIM3, ENABLE);

// ISR
void TIM3_IRQHandler(void) {
    if (TIM_GetITStatus(TIM3, TIM_IT_CC1) != RESET) {
        TIM_ClearITPendingBit(TIM3, TIM_IT_CC1);
        uint32_t pulse = TIM_GetCapture1(TIM3);
        // 两次捕获差值 = 脉宽（tick 数）
    }
}
```

## 编码器模式

```c
// TIM4 → 正交编码器（两通道：CH1/CH2）
TIM_EncoderInterfaceConfig(TIM4,
    TIM_EncoderMode_TI12,                    // 两路都计数（4×分辨率）
    TIM_ICPolarity_Rising, TIM_ICPolarity_Rising);

TIM_SetAutoreload(TIM4, 0xFFFF);  // 最大计数
TIM_Cmd(TIM4, ENABLE);

// 读当前位置
int16_t pos = TIM_GetCounter(TIM4);
```

## SysTick——SPL 的系统节拍

```c
// 在 main() 开头配一次
if (SysTick_Config(SystemCoreClock / 1000)) {
    // 返回值非 0 = 配置失败（频率太高超出 24 位）
    while (1);
}

// SysTick 中断（stm32f10x_it.c）
volatile uint32_t systick_ms = 0;
void SysTick_Handler(void) {
    systick_ms++;
}

// 延时函数（SPL 没有 HAL_Delay，需要自己写）
void Delay_ms(uint32_t ms) {
    uint32_t start = systick_ms;
    while ((systick_ms - start) < ms);
}
```

> 手动维护的 `systick_ms` 替代 HAL 的 `uwTick`。必须用 `volatile`。

## 定时器选择速查

| 需求 | 推荐定时器 | 原因 |
|------|-----------|------|
| 1ms 系统时钟 | SysTick | 内核专用 |
| 4 路 PWM | TIM2/3/4 | 各 4 通道 |
| 编码器 | TIM2/3/4 | 支持正交编码 |
| 高级 PWM | TIM1/8 | 死区互补输出 |
| 基本定时 | TIM6/7 | 只有溢出，资源最小 |

## 常见坑点

- **APB1 定时器时钟 = APB1×2**：配置 PSC/ARR 时用 72MHz 而非 36MHz
- **`TIM_Cmd` 忘调**：配好所有参数但定时器不跑
- **PWM 引脚选错通道**：每个 TIM 的 CH1~4 固定映射，查看数据手册 AFIO 表格
- **预装载未使能**：运行中改 ARR/CCR 可能产生不完整周期毛刺→开 `TIM_ARRPreloadConfig`
- **`SystemCoreClock` 值不对**：改时钟后没更新→SysTick 定时不准

## 相关笔记

- [[定时器配置与 PWM]] — HAL 版本对比
- [[SPL 时钟树配置]] — 定时器时钟计算
- [[SPL 外部中断与 NVIC]] — 中断配置
