---
tags: [STM32, HAL, 工具链]
date: 2026-06-27
---

## 核心要点

HAL（Hardware Abstraction Layer）是 ST 当前主推的固件库，提供外设句柄抽象 + 回调函数 + CubeMX 代码生成。比 SPL 层级更高、移植性更好，但代码体积更大。搭配 STM32CubeMX 生成初始化代码 + `arm-none-eabi-gcc` Makefile 编译，是竞赛快速原型开发的首选。

## 库来源

HAL 库来自两个入口：

| 来源 | 路径 | 用途 |
|------|------|------|
| CubeMX 生成 | `Electronic/STM32/项目名/Core/` | 按项目裁剪的 HAL + CMSIS |
| CubeMX 安装目录 | `C:\Users\lizhe\STM32Cube\Repository\` | 全量 HAL 库（FW_F1 等） |

> 实际开发不需要手动下载 HAL 库——CubeMX 配置引脚后 Generate Code，会自动把所需的 HAL 源文件和头文件放入项目 `Core/` 目录。

## HAL 项目目录结构

CubeMX + Makefile 生成的项目典型结构：

```
项目名/
├── Core/
│   ├── Inc/
│   │   ├── main.h
│   │   ├── stm32f1xx_hal_conf.h  ← HAL 模块开关（同 SPL conf.h 作用）
│   │   ├── stm32f1xx_it.h        ← 中断服务函数声明
│   │   └── gpio.h / usart.h ...   ← 外设配置头文件
│   ├── Src/
│   │   ├── main.c                ← 用户代码入口
│   │   ├── stm32f1xx_hal_msp.c   ← 外设底层初始化（时钟/GPIO/DMA/NVIC）
│   │   ├── stm32f1xx_it.c        ← 中断服务函数实现
│   │   ├── system_stm32f1xx.c    ← SystemInit + SystemCoreClock
│   │   └── gpio.c / usart.c ...  ← 外设初始化源文件
│   └── Startup/
│       └── startup_stm32f103zetx.s  ← GCC 启动文件（CubeMX 生成）
├── Drivers/
│   ├── CMSIS/                    ← Cortex-M3 内核头文件
│   └── STM32F1xx_HAL_Driver/     ← HAL 库源文件
│       ├── Inc/
│       └── Src/
├── build/                        ← 编译产物
├── Makefile                      ← 项目编译脚本
├── STM32F103ZETx_FLASH.ld        ← CubeMX 生成的链接脚本
└── 项目名.ioc                    ← CubeMX 工程文件（双击重新配置引脚）
```

## 实际使用流程

1. **CubeMX 配置**：打开 `.ioc` → 配置引脚/时钟/外设 → GENERATE CODE
2. **写用户代码**：只在 `/* USER CODE BEGIN */` ... `/* USER CODE END */` 之间写
3. **编译**：`make -j8`
4. **烧录**：`make flash`（或 `openocd -f interface/stlink.cfg -f target/stm32f1x.cfg -c "program build/firmware.elf verify reset exit"`）

## HAL 外设操作范式

所有外设遵循统一操作流程（与 SPL 最大的不同——有句柄 + 回调）：

```
1. CubeMX 配置外设 → Generate Code 生成 MX_xxx_Init()
2. 句柄 hxxx 自动创建并内部维护
3. 使能外设：HAL_xxx_Start(&hxxx) 或 HAL_xxx_Transmit_IT()
4. 异步操作完成后进入 HAL_xxx_Callback()
5. 用户重写 Callback 处理数据
```

## HAL vs SPL 操作示例

### GPIO

```c
// HAL：Pin 是大写、Speed 分频、句柄 + Instance
__HAL_RCC_GPIOB_CLK_ENABLE();
GPIO_InitTypeDef g = {.Pin = GPIO_PIN_5, .Mode = GPIO_MODE_OUTPUT_PP, .Speed = GPIO_SPEED_FREQ_HIGH};
HAL_GPIO_Init(GPIOB, &g);
HAL_GPIO_WritePin(GPIOB, GPIO_PIN_5, GPIO_PIN_SET);
```

### USART 中断收

```c
// HAL：Start + 回调，不直接写 IRQHandler
HAL_UART_Receive_IT(&huart1, &rx_byte, 1);

void HAL_UART_RxCpltCallback(UART_HandleTypeDef *huart) {
    if (huart->Instance == USART1) {
        process_byte(rx_byte);
        HAL_UART_Receive_IT(&huart1, &rx_byte, 1);  // 重启
    }
}
```

### 定时器

```c
// HAL：Base_Start_IT → PeriodElapsedCallback
HAL_TIM_Base_Start_IT(&htim2);

void HAL_TIM_PeriodElapsedCallback(TIM_HandleTypeDef *htim) {
    if (htim->Instance == TIM2) { ms_count++; }
}
```

## CubeMX 配置要点

| 配置项 | 位置 | 要点 |
|--------|------|------|
| 调试接口 | Pinout → SYS → Debug | 选 Serial Wire 释放 PA15/PB3/PB4 |
| 时钟树 | Clock Configuration | 输入 72 → 回车 → Yes 自动配 |
| 外设初始化 | Project Manager → Advanced | 不知要不要勾的都勾上 |
| 堆栈大小 | Project Manager → Project | 默认 Stack=0x400 / Heap=0x200，够用 |
| 生成代码 | GENERATE CODE | 之后只改 USER CODE 块 |

## HAL 中断优先级

CubeMX → NVIC 选项卡预设了常用外设的优先级。HAL 使用 `NVIC_SetPriorityGrouping` 已内部调用过一次，用户只需在 CubeMX 里配置抢占/响应优先级，Generate Code 后会自动填入 `MX_xxx_Init` 的 NVIC 初始化和 `HAL_NVIC_SetPriority`。

```c
// 代码中手动调优先级（覆盖 CubeMX 默认值）
HAL_NVIC_SetPriority(USART1_IRQn, 1, 0);   // 抢占=1, 响应=0
HAL_NVIC_EnableIRQ(USART1_IRQn);
```

## USER CODE 块——铁律

CubeMX 每次 GENERATE CODE 都会覆盖文件，但 `/* USER CODE BEGIN N */` ... `/* USER CODE END N */` 之间的用户代码保留。

| 块号 | 位置 | 写什么 |
|------|------|--------|
| BEGIN 0 | 文件头 include 之后 | 自定义 `#include` |
| BEGIN 1 | 全局变量区 | 全局变量/状态机 |
| BEGIN 2 | main() → Init 之后 | 手动外设启动、校准 |
| BEGIN 3 | while(1) 内 | 主循环逻辑 |
| BEGIN 4 | 文件末尾 | 回调函数、自定义函数 |
| PV / Init / DMA | stm32f1xx_hal_msp.c | 引脚/时钟/中断配置（通常不改） |

## 调试工具链

| 工具 | 用途 |
|------|------|
| CubeMX | 可视化引脚配置 + 时钟树 |
| arm-none-eabi-gcc | 交叉编译 |
| OpenOCD + ST-Link | 烧录 + 调试 |
| embedded-debugger MCP | AI 直连 ST-Link（断点/寄存器/RTT） |
| RTT | printf 替代，不占串口 |

## 常见坑点

| 坑 | 原因 | 解决 |
|----|------|------|
| GENERATE CODE 后代码消失 | 写在 USER CODE 块外 | 只在 BEGIN/END 之间写 |
| Init 返回值没检查 | 外设初始化失败静默忽略 | 检查 `HAL_OK` 返回值 |
| HAL_Delay 在 ISR 中卡死 | SysTick 优先级低于当前 ISR | ISR 中只设 flag，不调 Delay |
| 外设时钟没开 | CubeMX 生成的 Init 通常在 MSP 里开 | 确认 CubeMX 里外设已勾选 |
| RCC 回调无限循环 | 未实现 `HAL_RCC_OscConfigCallback` | 用 CubeMX 默认配置即可 |

## 相关笔记

- [[HAL 库常用函数速查]] — 全外设函数速查
- [[HAL 库常见问题与调试]] — 调试经验
- [[STM32-HAL库常用的C语言]] — HAL 中的 C 语言用法
- [[SPL 标准库使用指南]] — SPL 版本对比
- [[战舰V3 开发板综合]] — 板载资源速查
- [[STM32索引]]
