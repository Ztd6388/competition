---
level: 核心
tags: [STM32, 中断, 基础]
---

## 核心要点
中断让 CPU 暂停当前任务去处理紧急事件，处理完再回来。STM32F1 有 Cortex-M3 的 NVIC（嵌套向量中断控制器），支持 16 级优先级、中断嵌套。外设中断（GPIO/UART/TIM/I2C）通过 EXTI→NVIC 链路触发。

## 中断优先级
Cortex-M3 优先级：数字越小优先级越高。抢占优先级决定谁能打断谁，响应优先级决定同级抢占时的排队顺序。

```c
// NVIC 配置（CubeMX NVIC 选项卡直接配）
HAL_NVIC_SetPriority(EXTI0_IRQn, 2, 0);  // 抢占=2, 响应=0
HAL_NVIC_EnableIRQ(EXTI0_IRQn);
```

## GPIO 外部中断

### CubeMX 配置
1. 引脚 → GPIO_EXTIx（PA0→EXTI0, PB1→EXTI1...）
2. NVIC → 打开对应 EXTI line 中断
3. 生成代码

### 回调函数
```c
void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin) {
    // 用极短的处理，复杂逻辑设 flag 回到主循环
    if (GPIO_Pin == GPIO_PIN_0) {
        flag_button_pressed = 1;  // 只设标志位
    }
}
```

### ISR 中直接读寄存器（绕过 HAL 延时）
```c
void I2C1_EV_IRQHandler(void) {
    if (I2C1->SR1 & I2C_SR1_RXNE) {
        rx_data = (uint8_t)(I2C1->DR);  // 直接读 DR 清标志
    }
}
```

## 中断设计原则
- **ISR 要短**：< 10μs 理想，最长不超 100μs
- **ISR 中不调用 HAL_Delay**：会死锁
- **变量用 volatile**：ISR 和主循环共享的变量加 volatile
- **不用 printf 调试中断**：极慢，改用 RTT 或 GPIO 翻转 + 示波器

## 常用中断源
| 外设 | 中断 | 用途 |
|------|------|------|
| GPIO | EXTI0~15 | 按键、传感器触发 |
| TIM | Update/Compare | 定时器溢出、PWM |
| USART | RXNE/TXE | 串口收到/发完数据 |
| I2C | EV/ER | 事件/错误 |
| SysTick | SysTick_Handler | 系统时钟（1ms） |

## 常见坑点
- 同一个 EXTI line 只能用一个引脚（PA0/PB0/PC0 选了 EXTI0 只能用一个）
- 忘了清中断标志 → 反复进入 ISR
- ISR 中做了 HAL_Delay → 死锁

## 相关笔记
- [[GPIO 配置与使用]]
- [[定时器配置与 PWM]]
