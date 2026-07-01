---
level: 进阶
tags: [STM32, 模块, 传感器, 超声]
---

## 核心要点
HC-SR04 超声波测距模块通过发射 40kHz 超声波并检测回波时间计算距离。TRIG 给 10μs 高脉冲触发→ECHO 输出与距离成正比的高电平脉宽。非接触、不受光线颜色影响。测距 2cm~4m，精度 ±3mm。

## 核心公式

$$Distance = \frac{PulseWidth \times 340}{2}$$

脉宽单位秒，声速 340m/s，除 2 是因为声波往返。

## 接线

| HC-SR04 | STM32 | 说明 |
|---------|-------|------|
| VCC | 5V | 供电 |
| GND | GND | |
| TRIG | GPIO 输出 | 触发脉冲 |
| ECHO | 定时器输入捕获 | 测高电平时间 |

## 代码

```c
// 触发
HAL_GPIO_WritePin(TRIG_GPIO_Port, TRIG_Pin, GPIO_PIN_SET);
delay_us(10);  // 10μs 触发脉冲
HAL_GPIO_WritePin(TRIG_GPIO_Port, TRIG_Pin, GPIO_PIN_RESET);

// 输入捕获测 ECHO 高电平时间
// 在 HAL_TIM_IC_CaptureCallback 中计算：
uint32_t pulse_us = // 两次捕获差值 / 定时器频率
float distance_cm = pulse_us * 0.034f / 2.0f;
```

## 常见坑点
- TRIG 脉冲 < 10μs 不触发 → 用定时器微秒延时
- 测量面太小或倾斜→回声弱→测不到→加平滑表面
- 间隔 < 60ms 连续触发→前一次回波干扰后一次
- 供电 3.3V 可能工作不稳定→推荐 5V 供电

## SPL 对照

```c
// 触发
GPIO_SetBits(TRIG_GPIO, TRIG_Pin);
delay_us(10);
GPIO_ResetBits(TRIG_GPIO, TRIG_Pin);

// 输入捕获 ISR
void TIM2_IRQHandler(void) {
    if (TIM_GetITStatus(TIM2, TIM_IT_CC1)) {
        TIM_ClearITPendingBit(TIM2, TIM_IT_CC1);
        if (ic_val1 == 0) {
            ic_val1 = TIM_GetCapture1(TIM2);
            TIM_OC1PolarityConfig(TIM2, TIM_ICPolarity_Falling);
        } else {
            ic_val2 = TIM_GetCapture1(TIM2);
            TIM_OC1PolarityConfig(TIM2, TIM_ICPolarity_Rising);
            ic_done = 1;
        }
    }
}

// 距离
uint32_t pulse_us = (ic_val2 - ic_val1) / 1;  // 1MHz 定时器 = 1μs
float distance_cm = pulse_us * 0.034f / 2.0f;
```

## 相关笔记
- [[编码器模式与输入捕获]]
- [[定时器配置与 PWM]] — HAL 版本
- [[SPL 定时器与 PWM]] — SPL 版本
