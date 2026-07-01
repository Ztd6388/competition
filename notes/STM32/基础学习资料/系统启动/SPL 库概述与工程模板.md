---
level: 入门
tags: [STM32, SPL, 系统, 基础]
---

# SPL 库概述与工程模板

## 核心要点

SPL（Standard Peripheral Library）是 ST 官方在 HAL 之前的固件库，直接操作寄存器但封装了结构体初始化范式。现已停止更新但竞赛中大量现有代码和教程仍基于 SPL。相比 HAL，SPL 更轻量、代码更直观，但移植性略差。

## SPL vs HAL 对比

| 维度 | SPL | HAL |
|------|-----|-----|
| 函数命名 | `外设_操作()`，如 `GPIO_SetBits()` | `HAL_外设_操作()`，如 `HAL_GPIO_WritePin()` |
| 时钟使能 | 手动：`RCC_APB2PeriphClockCmd(...)` | `HAL_RCC_xxx_CLK_ENABLE()` 宏 |
| 外设使能 | `xxx_Cmd(xxx, ENABLE)` | Init 中自动处理 |
| 句柄类型 | 直接操作 `USART_TypeDef*` | `UART_HandleTypeDef` 句柄封装 |
| 中断回调 | 直接写在 `xxx_IRQHandler` 中 | 统一回调 `HAL_xxx_Callback` |
| 代码体积 | 较小 | 较大 |
| 官方状态 | 已停止更新 | 当前主流 |

## SPL 库目录结构

```
STM32F10x_StdPeriph_Lib_V3.5.0/
├── CMSIS/
│   ├── core_cm3.c/h          # Cortex-M3 内核
│   └── startup/               # 启动文件（.s）
├── StdPeriph_Driver/
│   ├── inc/                   # 头文件（stm32f10x_gpio.h 等）
│   └── src/                   # 源文件（stm32f10x_gpio.c 等）
├── Project/
│   └── Examples/              # 官方示例
└── _htmresc/                  # ST 资源文件
```

**核心头文件** `stm32f10x_conf.h`：按需取消注释，决定编译哪些外设驱动。

## SPL 工程模板搭建步骤

### 1. 准备文件
- 启动文件：`startup_stm32f10x_md.s`（C8T6 中容量）或 `startup_stm32f10x_hd.s`（ZET6 大容量）
- CMSIS：`core_cm3.c`、`system_stm32f10x.c`
- 外设驱动：从 `StdPeriph_Driver/src/` 中选择需要的 `.c` 文件
- 用户文件：`main.c`、`stm32f10x_it.c`（中断服务函数）、`stm32f10x_conf.h`

### 2. 工程配置（Keil/IAR）
- 定义全局宏：`USE_STDPERIPH_DRIVER, STM32F10X_MD`（C8T6）或 `STM32F10X_HD`（ZET6）
- 头文件路径包含 `CMSIS/`、`StdPeriph_Driver/inc/`、用户目录

### 3. main.c 最小模板

```c
#include "stm32f10x.h"

void Delay_ms(uint32_t ms) {
    for (volatile uint32_t i = 0; i < ms * 8000; i++);
}

int main(void) {
    // 1. 使能外设时钟
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOC, ENABLE);

    // 2. 配置 GPIO
    GPIO_InitTypeDef gpio;
    gpio.GPIO_Pin   = GPIO_Pin_13;
    gpio.GPIO_Mode  = GPIO_Mode_Out_PP;
    gpio.GPIO_Speed = GPIO_Speed_50MHz;
    GPIO_Init(GPIOC, &gpio);

    // 3. 主循环
    while (1) {
        GPIO_ResetBits(GPIOC, GPIO_Pin_13);  // LED 亮
        Delay_ms(500);
        GPIO_SetBits(GPIOC, GPIO_Pin_13);    // LED 灭
        Delay_ms(500);
    }
}
```

### 4. 中断服务函数（stm32f10x_it.c）

```c
void SysTick_Handler(void) {
    // 系统节拍
}

void USART1_IRQHandler(void) {
    if (USART_GetITStatus(USART1, USART_IT_RXNE) != RESET) {
        uint8_t data = USART_ReceiveData(USART1);
        // 读 DR 自动清 RXNE，无需显式 ClearITPendingBit
    }
}
```

## 必需文件清单（最小工程）

| 文件 | 作用 |
|------|------|
| `startup_stm32f10x_md.s` | 中断向量表 + 复位处理 |
| `system_stm32f10x.c` | SystemInit() 时钟初始化 |
| `core_cm3.c` | 内核访问函数 |
| `stm32f10x_conf.h` | 外设头文件开关 |
| `stm32f10x_it.c` | 中断服务函数集中定义 |
| `main.c` | 用户代码 |

## SPL 外设操作范式

所有外设遵循统一操作流程：

```
1. RCC_xxxPeriphClockCmd(外设时钟, ENABLE)   // 开时钟
2. xxx_InitTypeDef 结构体填充                  // 配置参数
3. xxx_Init(外设, &结构体)                     // 写入寄存器
4. xxx_Cmd(外设, ENABLE)                       // 使能外设
5. 使用操作函数                                 // 读写数据
6. xxx_Cmd(外设, DISABLE)                      // 关闭（可选）
```

## 常见坑点

- **宏定义忘写**：`USE_STDPERIPH_DRIVER` 未定义→编译报 `undefined reference` 等大量错误
- **容量宏选错**：C8T6 用 `STM32F10X_MD` 而非 `STM32F10X_HD`→RAM/Flash 参数不对
- **stm32f10x_conf.h 忘开外设**：没有取消对应 `#include` 的注释→外设驱动不编译
- **时钟忘开**：配置外设寄存器前忘调 `RCC_xxxPeriphClockCmd`→写寄存器无效

## 相关笔记

- [[启动流程与 HardFault]] — 上电到 main() 的过程
- [[SPL 时钟树配置]] — SPL 手动配置 72MHz
- [[SPL 库常用函数速查]] — 外设函数速查表
