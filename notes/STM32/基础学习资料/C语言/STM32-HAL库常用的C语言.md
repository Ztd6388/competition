---
level: 入门
tags: [STM32, C语言, HAL]
---

## 上篇回顾

[[C语言基础]] 讲了变量、函数、if、循环、数组、位运算。没看过的话先看那篇。本篇接着讲 STM32 HAL 库中特有的 C 语言用法。

---

## 第一节：一个东西的各种信息打包——结构体（struct）

描述"一个定时器的配置"，需记录：分频值、周期值、工作模式。有三个独立变量：

```c
uint16_t prescaler = 71;
uint16_t period = 999;
uint32_t mode = 0;
```

但这样变量满天飞。**结构体**把它们打包成一个整体，取一个名字：

```c
typedef struct {
    uint32_t Prescaler;   // 分频系数
    uint32_t Period;      // 自动重载值
    uint32_t ClockDivision;
    uint32_t CounterMode;
} TIM_Base_InitTypeDef;   // 这个结构体的名字
```

用的时候：

```c
TIM_Base_InitTypeDef tim_config;     // 声明一个叫 tim_config 的结构体
tim_config.Prescaler = 71;          // 设置里面的 Prescaler 字段
tim_config.Period = 999;            // 设置 Period 字段
tim_config.CounterMode = 0;
```

HAL 库的核心就是**每个外设都有一个"句柄结构体"**，放着这个外设的全部配置：

```c
I2C_HandleTypeDef  hi2c1;   // I2C1 的句柄，里面有 Init 和状态
UART_HandleTypeDef huart1;  // USART1 的句柄
TIM_HandleTypeDef  htim2;   // TIM2 的句柄
```

初始化就是往句柄里填参数，然后告诉 HAL："去，按这个配置启动外设"：

```c
hi2c1.Instance = I2C1;
hi2c1.Init.ClockSpeed = 100000;   // 100kHz
HAL_I2C_Init(&hi2c1);             // 按 hi2c1 的配置初始化硬件
```

---

## 第二节：有限种选择——枚举（enum）

有些东西只有固定的几种可能。比如"今天是星期几"，只有 7 种答案，不会有第 8 种。

```c
typedef enum {
    MONDAY,      // 编译器自动给 0
    TUESDAY,     // 1
    WEDNESDAY,   // 2
    THURSDAY,    // 3
    FRIDAY,      // 4
    SATURDAY,    // 5
    SUNDAY       // 6
} Weekday_t;

Weekday_t today = MONDAY;

if (today == FRIDAY) {
    celebrate();
}
```

STM32 中最典型的枚举——状态机：

```c
typedef enum {
    STATE_IDLE,       // 空闲
    STATE_SENDING,    // 正在发送
    STATE_WAITING,    // 等待完成
    STATE_DONE        // 完成
} State_t;

State_t state = STATE_IDLE;
```

---

## 第三节：盒子的地址——指针

每个变量在芯片的内存里都有一个**住址**（门牌号）。指针就是存这个地址的东西。

```c
uint8_t x = 42;      // x 这个盒子存着 42
uint8_t *p = &x;     // p 存着 x 的门牌号。& 是"取地址"

*p = 10;             // 按 p 里的地址找到那个盒子，改成 10
                     // 现在 x 也变成 10 了
```

为什么要用指针？因为 HAL 函数需要**将配置传入**，让函数能直接改你的数据：

```c
HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);  // & 取地址，把配置结构体的位置告诉 HAL
HAL_I2C_Master_Receive(&hi2c1, addr, &data, 1, 100); // 收到的数据直接写进 data
```

`&` 的意思就是"这个变量的门牌号"，让函数找到它并往里写东西。

---

## 第四节：寄存器直接操控——地址转指针

STM32 的外设寄存器有固定的地址：

```
GPIOB 的 ODR 寄存器地址 = 0x40010C0C
```

把地址变为可读写变量：

```c
// 把地址 0x40010C0C 转换成指针，然后读写它
*(volatile uint32_t *)0x40010C0C = 0x00000020;   // PB5 输出高
```

拆解这行吓人的代码：
- `0x40010C0C` — 这是 GPIOB ODR 寄存器的门牌号
- `(volatile uint32_t *)` — 告诉编译器"把它当 32 位寄存器看待"
- `*` — 按那个地址找到寄存器
- `= 0x00000020` — 往里面写值

通常用 `#define` 给它起个名字，免去每次都写：

```c
#define GPIOB_ODR  (*(volatile uint32_t *)0x40010C0C)
GPIOB_ODR |= (1 << 5);   // PB5 输出高
```

不过 HAL 库已经替你定义好了 `GPIOB->ODR`，直接使用即可。理解原理是为了领会 HAL 的底层操作。

---

## 第五节：编译器别乱删——volatile

```c
volatile uint32_t tick = 0;   // tick 可能随时被"看不见的手"改变
```

变量什么时候会被"看不见的手"改变？**中断**里。

```c
// 主循环
while (flag == 0) {
    // 等 flag 变成 1
}

// 中断里
void EXTI_IRQHandler(void) {
    flag = 1;   // 按键触发，flag 变了
}
```

如果不加 `volatile`，编译器可能会想"flag 在整个 while 循环里没被写过，那它就是永远不变的"——然后优化成死循环。`volatile` 就是在说"别自作聪明，每次用到它都老老实实去内存读一遍"。

**规则**：中断和主循环**共享**的变量，加 `volatile`。

---

## 第六节：重写覆盖默认实现——__weak 虚函数

HAL 库提供了一堆空壳回调函数，标记为 `__weak`：

```c
// HAL 库原始定义（无需修改）
__weak void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin) {
    // 空的，什么也不做
}
```

`__weak` 的意思是"这个函数可以被覆盖"。在同名函数中**不加** `__weak` 重写，子类版本即替换 HAL 的默认空实现：

```c
// 在 main.c 中重写（注意：不加 __weak）
void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin) {
    if (GPIO_Pin == GPIO_PIN_0) {
        led_toggle();   // PA0 中断时翻转 LED
    }
}
```

按键按下 → 触发中断 → HAL 调用 `HAL_GPIO_EXTI_Callback` → 执行自定义的 `led_toggle()`。

---

## 第七节：永不冻结的编程——状态机（非阻塞）

`HAL_Delay(1000)` 会让芯片冻结 1 秒——在这 1 秒内什么都不能做。

**非阻塞**就是用状态机 + 时间戳代替：

```c
uint32_t last_time = 0;   // 上次执行的时间戳

while (1) {
    uint32_t now = HAL_GetTick();   // 开机到现在的毫秒数

    if (now - last_time >= 100) {   // 距离上次执行已经过了 100 毫秒
        last_time = now;            // 更新"上次时间"
        blink_led();                // 执行周期性任务
    }

    check_button();   // 其他逻辑照常跑，不被冻结
    read_sensor();
}
```

状态机进阶——把一件事拆成几个步骤：

```c
typedef enum { SEND_START, SEND_WAIT, SEND_DONE } SendState_t;
SendState_t send_state = SEND_START;

void process_send(void) {
    switch (send_state) {
    case SEND_START:
        HAL_UART_Transmit_IT(&huart1, data, len);   // 启动发送（中断模式）
        send_state = SEND_WAIT;                      // 进入等待
        break;
    case SEND_WAIT:
        // 当中断回调里把 send_state 改成 DONE 才会到下一步
        break;
    case SEND_DONE:
        // 发送完成，处理下一件事
        send_state = SEND_START;
        break;
    }
}
```

---

## 第八节：每次生成代码别把我的覆盖了——USER CODE 块

CubeMX 每次点 Generate Code 都会重写一遍文件。但 `/* USER CODE BEGIN */` 和 `/* USER CODE END */` 之间的代码会保留。

```c
int main(void) {
    HAL_Init();
    SystemClock_Config();
    MX_GPIO_Init();

    /* USER CODE BEGIN 2 */
    // 此处写外设初始化代码——安全区
    HAL_TIM_Base_Start_IT(&htim2);
    /* USER CODE END 2 */

    while (1) {
        /* USER CODE BEGIN 3 */
        // 主循环代码写在这里——安全
        if (flag) { do_something(); }
        /* USER CODE END 3 */
    }
}

/* USER CODE BEGIN 4 */
// 回调函数写在这里——安全
void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin) { ... }
/* USER CODE END 4 */
```

**铁律**：代码只写在 BEGIN 和 END 之间。写在别处下次生成就没了。

---

## 第九节：借用别人的代码——#include

```c
#include <stdint.h>            // 引入标准整数类型定义
#include "stm32f1xx_hal.h"    // 引入 HAL 库
#include "my_functions.h"     // 引入自己写的头文件
```

`<>` 找系统目录，`""` 找当前目录。代码用到的所有函数和类型，都要通过 `#include` 告诉编译器在哪里。

---

## 常见坑点总结

| 坑 | 原因 | 对策 |
|----|------|------|
| CubeMX 重新生成后代码丢失 | 写在 USER CODE 块外 | 写在 BEGIN/END 之间 |
| HAL_Delay 卡死主循环 | 阻塞延时 | 用状态机 + 时间戳 |
| 中断变量不更新 | 没加 volatile | 共享变量加 volatile |
| 外设 Init 失败不报错 | 没检查 HAL 返回值 | `if (HAL_xxx_Init() != HAL_OK) Error_Handler()` |
| 操作硬件前忘开时钟 | `__HAL_RCC_xxx_CLK_ENABLE` 没调 | CubeMX 生成的 MX_xxx_Init 里会调，别删 |

## 相关笔记
- [[C语言基础]]
- [[HAL 库常见问题与调试]]
- [[GPIO 配置与使用]]
