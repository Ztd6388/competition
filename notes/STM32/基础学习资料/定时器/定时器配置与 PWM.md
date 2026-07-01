---
level: 核心
tags: [STM32, 定时器, 基础]
---

## 核心要点
STM32F103 定时器分三类：基本（TIM6/7，只有溢出）、通用（TIM2~5，PWM/输入捕获/编码器）、高级（TIM1/8，死区互补输出）。预分频器（Prescaler）+ 自动重载值（ARR）决定定时周期。

## 核心公式

$$f_{out} = \frac{TimerClock}{(PSC + 1) \times (ARR + 1)}$$

> 例：72MHz → 1kHz → PSC=71, ARR=999（72M / 72 / 1000 = 1kHz）

## 定时中断

```c
TIM_HandleTypeDef htim2;

// CubeMX 生成 Init：
htim2.Init.Prescaler = 71;     // 72MHz / 72 = 1MHz
htim2.Init.Period = 999;       // 1MHz / 1000 = 1kHz
HAL_TIM_Base_Init(&htim2);
HAL_TIM_Base_Start_IT(&htim2); // 启动 + 中断

void HAL_TIM_PeriodElapsedCallback(TIM_HandleTypeDef *htim) {
    if (htim->Instance == TIM2) {
        ms_count++;  // 每 1ms 递增
    }
}
```

## PWM 输出

```c
TIM_OC_InitTypeDef sConfigOC = {0};
sConfigOC.OCMode = TIM_OCMODE_PWM1;
sConfigOC.Pulse = 500;         // 占空比 = Pulse/ARR × 100%
sConfigOC.OCPolarity = TIM_OCPOLARITY_HIGH;
HAL_TIM_PWM_ConfigChannel(&htim2, &sConfigOC, TIM_CHANNEL_1);
HAL_TIM_PWM_Start(&htim2, TIM_CHANNEL_1);

// 动态调整占空比
__HAL_TIM_SET_COMPARE(&htim2, TIM_CHANNEL_1, 750); // 75%
```

## 输入捕获（测频率/脉宽）

```c
void HAL_TIM_IC_CaptureCallback(TIM_HandleTypeDef *htim) {
    uint32_t pulse_width = HAL_TIM_ReadCapturedValue(htim, TIM_CHANNEL_1);
    // 两次捕获的差值 = 脉宽（单位：timer tick）
}
```

## 定时器选择速查

| 需求 | 推荐定时器 | 原因 |
|------|-----------|------|
| 1ms 系统时钟 | SysTick | 专用，不占用外设定时器 |
| PWM 输出 | TIM2/3/4 | 4 通道，灵活 |
| 编码器接口 | TIM2/3/4 | 支持正交编码 |
| 死区互补 PWM | TIM1/8 | 高级定时器才有 |

## SysTick 系统滴答——HAL 的时间基石

SysTick 是 Cortex-M3 内核内置的 24 位向下递减计数器，独立于外设定时器。HAL 库用它生成 1ms 节拍——`HAL_Delay()` 和 `HAL_GetTick()` 都基于它。

### 工作原理

```
SysTick 计数流程（1ms 中断）：
HCLK(72MHz) →  /8 = 9MHz → Reload = 9M/1000 = 9000
  每 9000 个周期触发一次中断 → SysTick_Handler → uwTick++
  HAL_GetTick() 返回 uwTick——从开机到现在的毫秒数
```

**CubeMX 自动生成** SysTick 配置（HAL_Init 内部），通常无需手动干预。重写 `HAL_SYSTICK_Callback` 可获取每毫秒回调：

```c
void HAL_SYSTICK_Callback(void) {
    // 每个 1ms 中断都会进这里——保持极短
}
```

### HAL_Delay 为什么是阻塞的

```c
// HAL_Delay 源码逻辑（简化）：
void HAL_Delay(uint32_t Delay) {
    uint32_t tickstart = HAL_GetTick();
    while ((HAL_GetTick() - tickstart) < Delay) {
        // 死等——CPU 空转不做正事
    }
}
```

所以在 `while(1)` 中调用 `HAL_Delay(1000)` = CPU 空转 1 秒。替代方案：用状态机 + 时间戳（见 [[STM32-HAL库常用的C语言#第七节：永不冻结的编程——状态机（非阻塞）]]）。

### SysTick 中断优先级

SysTick 的抢占默认设得很低（15），意味着**任何外设中断都能打断 SysTick_Handler**。如果在高抢占 ISR 中调用 HAL_Delay（依赖 SysTick 递增），SysTick 无法进入 → uwTick 永不递增 → 死锁：

```c
// ❌ 这会死锁：
void EXTI0_IRQHandler(void) {  // 抢占 0
    HAL_Delay(10);  // 需要 SysTick 递增，但 SysTick 抢占更低→进不来
}

// ✅ 正确：ISR 中只设标志位
void EXTI0_IRQHandler(void) {
    flag = 1;  // 主循环检查 flag 再 Delay
}
```

### 微秒延时

HAL 没有内置微秒延时，但可以利用 SysTick 的计数寄存器实现：

```c
void delay_us(uint32_t us) {
    uint32_t reload = SysTick->LOAD;               // 9000
    uint32_t start  = SysTick->VAL;
    uint32_t ticks  = us * (72 / 8);               // us × 9 个 tick
    while ((start - SysTick->VAL) < ticks) { }
}
// 注意：这只适用于 < 1ms 的延时，且不能被中断打断
```

## 常见坑点

- APB1 定时器时钟是 APB1×2（72MHz 而非 36MHz）
- PWM 引脚选错 Timer Channel→CubeMX 检查 AF 复用映射
- `HAL_TIM_Base_Start` 不带 `_IT` 后缀→不触发中断

## 相关笔记
- [[时钟树配置]]
- [[外部中断与 NVIC]]
