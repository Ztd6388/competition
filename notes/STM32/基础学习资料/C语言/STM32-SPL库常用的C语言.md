---
level: 入门
tags: [STM32, C语言, SPL]
---

## 上篇回顾

[[C语言基础]] 讲了变量、函数、if、循环、数组、位运算。[[STM32-HAL库常用的C语言]] 讲了 HAL 库中的结构体、指针、回调等用法。本篇对比 HAL，讲 SPL 库中特有的 C 语言用法和差异。

---

## 第一节：结构体初始化——SPL 没有"句柄"

HAL 用句柄（`xxx_HandleTypeDef`）封装外设的全部配置 + 状态。SPL 没有句柄——**只用 Init 结构体，配完即弃**：

```c
// SPL：结构体只用于初始化，配完就不再需要它
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin   = GPIO_Pin_0;
gpio.GPIO_Mode  = GPIO_Mode_Out_PP;
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOB, &gpio);        // 结构体的配置写入寄存器，完事
// 之后直接操作 GPIOB，不再需要 gpio 这个变量

// 对比 HAL：句柄 htim2 需要持续存在，记录运行时状态
TIM_HandleTypeDef htim2;
htim2.Instance = TIM2;
htim2.Init.Prescaler = 71;
HAL_TIM_Base_Init(&htim2);      // htim2 保持活跃，HAL 内部会读写它的状态
```

**SPL 程序员的心智模型**：结构体只是"配置菜单"，填好递给 Init 函数→寄存器被写好→菜单丢掉。

### SPL 结构体必须全部填齐

HAL 有 `HAL_xxx_Init` 自动补默认值，SPL 没有。遗漏字段 = 随机值：

```c
// ❌ 错误：忘了填 GPIO_Speed
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin  = GPIO_Pin_0;
gpio.GPIO_Mode = GPIO_Mode_Out_PP;
// gpio.GPIO_Speed 未赋值→随机→快慢不定
GPIO_Init(GPIOA, &gpio);

// ✅ 正确：先用 StructInit 填默认值，再改需要改的
GPIO_InitTypeDef gpio;
GPIO_StructInit(&gpio);         // 所有字段填上安全默认值
gpio.GPIO_Pin  = GPIO_Pin_0;
gpio.GPIO_Mode = GPIO_Mode_Out_PP;
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOA, &gpio);
```

每个外设都有对应的 `xxx_StructInit`：`USART_StructInit`、`SPI_StructInit`、`TIM_TimeBaseStructInit` 等。

---

## 第二节：枚举——SPL 的命名风格

枚举用法和 HAL 一样，但常量命名风格不同：

| 概念 | SPL 写法 | HAL 写法 |
|------|---------|---------|
| 引脚电平 | `Bit_SET` / `Bit_RESET` | `GPIO_PIN_SET` / `GPIO_PIN_RESET` |
| 推挽输出 | `GPIO_Mode_Out_PP` | `GPIO_MODE_OUTPUT_PP` |
| 开漏 | `GPIO_Mode_Out_OD` | `GPIO_MODE_OUTPUT_OD` |
| 使能 | `ENABLE` / `DISABLE` | 同左，但 HAL 也提供 `SET`/`RESET` |
| 中断标志 | `ITStatus` 宏返回 `SET`/`RESET` | 返回值 `SET`/`RESET` 或 `uint32_t` |

SPL 状态机——同样的 enum，不同的外设操作：

```c
typedef enum { IDLE, RECV_HEAD, RECV_DATA, RECV_CHECK } RecvState_t;
RecvState_t rs = IDLE;

uint8_t rx_buf[128], idx = 0;
void USART1_IRQHandler(void) {
    if (USART_GetITStatus(USART1, USART_IT_RXNE) != RESET) {
        uint8_t b = USART_ReceiveData(USART1);
        switch (rs) {
        case IDLE: if (b == 0xAA) { rx_buf[0] = b; idx = 1; rs = RECV_DATA; } break;
        case RECV_DATA: rx_buf[idx++] = b;
            if (idx >= 8) rs = RECV_CHECK; break;
        case RECV_CHECK: /* 校验 */ rs = IDLE; break;
        }
    }
}
```

---

## 第三节：指针——SPL 传参同一套语法

SPL 也用 `&` 取地址传给 Init 函数，语法与 HAL 完全相同：

```c
GPIO_Init(GPIOB, &gpio);              // 传 GPIOB + 结构体地址
USART_Init(USART1, &uart);            // 传 USART1 + 结构体地址
NVIC_Init(&nvic);                     // 传 NVIC 结构体地址
DMA_Init(DMA1_Channel1, &dma);        // 传 DMA 通道 + 结构体地址
```

与 HAL 的区别在于：SPL 第一个参数是外设基地址（`USART1`），HAL 是句柄指针（`&huart1`）。

---

## 第四节：寄存器直接操控——SPL 的日常操作

HAL 中寄存器操作是"降级手段"。SPL 中寄存器操作是**家常便饭**——库函数和寄存器混写是常态：

```c
// 库函数方式
GPIO_SetBits(GPIOB, GPIO_Pin_0);

// 寄存器直操作（同一个程序里随处可用）
GPIOB->BSRR = (1 << 0);    // PB0 = 1（原子操作，不会误改其他位）
GPIOB->BRR  = (1 << 0);    // PB0 = 0

// ISR 里直接读寄存器——绕过库函数开销
void I2C1_EV_IRQHandler(void) {
    if (I2C1->SR1 & I2C_SR1_RXNE) {
        rx_data = (uint8_t)(I2C1->DR);   // 读 DR 同时清 RXNE 标志
    }
}

// IDLE 中断清标志——这个操作 HAL 和 SPL 一样"原始"
void USART1_IRQHandler(void) {
    if (USART_GetITStatus(USART1, USART_IT_IDLE) != RESET) {
        uint8_t d1 = USART1->SR;   // 必须先读 SR
        uint8_t d2 = USART1->DR;   // 再读 DR 才能清 IDLE
        (void)d1; (void)d2;        // 消除未使用警告
    }
}
```

SPL 的头文件 `stm32f10x.h` 定义了全部外设寄存器结构体，和 HAL 一样通过 `GPIOB->ODR` 访问。原理见 [[STM32-HAL库常用的C语言#第四节：寄存器直接操控——地址转指针]]。

---

## 第五节：volatile——SPL 更需要

SPL 没有 HAL 的全局 `uwTick`，需要**自己维护系统时钟计数器**：

```c
volatile uint32_t systick_ms = 0;   // ← 必须 volatile

void SysTick_Handler(void) {
    systick_ms++;                   // 中断改写
}

// 主循环读——volatile 确保编译器每次都从内存加载
uint32_t last = 0;
while (1) {
    if (systick_ms - last >= 100) {
        last = systick_ms;
        // 每 100ms 执行一次
    }
}
```

不止 Systick：SPL 中 ISR 和主循环共享的任何变量都必须 `volatile`：

```c
volatile uint8_t  flag_button = 0;      // 按键标志
volatile uint16_t adc_new_val = 0;      // ADC 最新值
volatile uint32_t pulse_width = 0;      // 输入捕获脉宽
```

---

## 第六节：SPL 没有 __weak 回调——中断直接写

这是 SPL 与 HAL 最大的架构区别。

**HAL 方式**：

```c
// HAL 库定义空壳
__weak void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin) { }

// 用户重写
void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin) {
    if (GPIO_Pin == GPIO_PIN_0) { led_toggle(); }
}
```

**SPL 方式**——直接在 `stm32f10x_it.c` 的中断服务函数里写逻辑：

```c
// stm32f10x_it.c
void EXTI0_IRQHandler(void) {
    if (EXTI_GetITStatus(EXTI_Line0) != RESET) {
        // 直接在这写处理逻辑
        GPIO_WriteBit(GPIOB, GPIO_Pin_5, Bit_SET);
        flag_button = 1;

        EXTI_ClearITPendingBit(EXTI_Line0);  // 清标志
    }
}
```

没有中间层，没有回调。好处是透明直接，坏处是业务代码和硬件 ISR 混在一起。大型项目通常把 `flag_button=1` 这样的标志位设在这里，主循环处理，保持 ISR 短路。

---

## 第七节：SPL 没有 HAL_Delay 和 HAL_GetTick

SPL 无 HAL 的系统时间函数。需要自己造：

```c
volatile uint32_t systick_ms = 0;

// 初始化——在 main() 开头调一次
SysTick_Config(SystemCoreClock / 1000);   // 72MHz / 1000 = 72000 → 1ms 中断

void SysTick_Handler(void) {
    systick_ms++;
}

// 阻塞延时（对应 HAL_Delay）
void Delay_ms(uint32_t ms) {
    uint32_t start = systick_ms;
    while ((systick_ms - start) < ms);
}

// 非阻塞时间检查（对应 HAL_GetTick）
uint32_t GetTick_ms(void) {
    return systick_ms;
}
```

非阻塞状态机——与 HAL 相同思路，不同函数名：

```c
uint32_t last = 0;
while (1) {
    uint32_t now = GetTick_ms();

    if (now - last >= 100) {
        last = now;
        blink_led();
    }
    check_button();   // 其他逻辑不冻结
}
```

---

## 第八节：头文件开关——stm32f10x_conf.h

SPL 项目不用 CubeMX，也没有 USER CODE 块。取而代之的是 `stm32f10x_conf.h` 控制哪些外设驱动参与编译：

```c
// stm32f10x_conf.h
#include "stm32f10x_gpio.h"     // ✅ 用 GPIO→取消注释
#include "stm32f10x_usart.h"    // ✅ 用 USART→取消注释
#include "stm32f10x_tim.h"      // ✅ 用定时器→取消注释
// #include "stm32f10x_can.h"   // ❌ 不用 CAN→保持注释，省编译时间
// #include "stm32f10x_usb.h"   // ❌ 不用 USB→同上
```

**新加外设忘记取消注释？** → 编译报"找不到函数"的错误，补上即可。

另外工程需要定义全局宏：

```c
// 编译器预定义符号（不是写在代码文件里的）
USE_STDPERIPH_DRIVER    // 告诉 stm32f10x.h 引入 SPL 驱动头
STM32F10X_HD            // C8T6 用 MD，ZET6 用 HD
```

少了这两个宏 → 大量编译错误。

---

## 第九节：#include——SPL 的头文件链

```c
#include "stm32f10x.h"           // 核心头：寄存器定义 + 数据类型
#include "stm32f10x_conf.h"      // 外设头文件总开关（自己维护）
#include "stm32f10x_it.h"        // 中断服务函数声明
#include "delay.h"               // 正点原子的延时模块
#include "sys.h"                 // 正点原子的系统模块
```

SPL 头文件链：`stm32f10x.h` → `stm32f10x_conf.h` → 各外设 `.h`。`stm32f10x.h` 内包含 `stdint.h` 等标准类型，所以不用再单独 `#include <stdint.h>`。

---

## 常见坑点总结

| 坑 | HAL 的表现 | SPL 的表现 |
|----|-----------|-----------|
| 外设不工作 | `__HAL_RCC_xxx_CLK_ENABLE` 通常由 Init 内部调 | 必须手动 `RCC_APB2PeriphClockCmd(...)` 在 Init 之前 |
| 寄存器写不进 | 时钟没开 + 返回值未检查 | 时钟没开——SPL 无返回值检查，静默失败 |
| 结构体字段未初始化 | HAL 有默认初始化，容错好 | SPL 无默认，不写的字段 = 随机值，用 `xxx_StructInit` |
| 延时时序 | `HAL_Delay` 阻塞但至少不缺 | SPL 没 Delay，忘了配 `SysTick_Config`→死机 |
| 头文件 | CubeMX 自动管理 `#include` | 手动维护 `stm32f10x_conf.h`，忘开外设头→编译报错 |
| ISR 命名 | HAL 用回调，不直接写 IRQHandler | 直接在 `xxx_IRQHandler` 写逻辑，退出前要手动清标志 |
| 宏定义 | CubeMX 自动加 `USE_HAL_DRIVER` 等 | 手动设 `USE_STDPERIPH_DRIVER` + 容量宏 |

## 相关笔记

- [[C语言基础]]
- [[STM32-HAL库常用的C语言]] — HAL 版本对比
- [[SPL 库概述与工程模板]] — SPL 工程搭建
- [[SPL 常见问题与调试]] — SPL 调试经验
