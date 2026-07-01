---
tags: [STM32, SPL, 工具链]
date: 2026-06-26
---

## 核心要点
SPL（STM32F10x_StdPeriph_Lib_V3.5.0）是 ST 官方推出的标准外设库，直接操作寄存器，比 HAL 轻量、透明。搭配 `arm-none-eabi-gcc` + Makefile，完全脱离 CubeIDE/Keil，适合竞赛深度控制场景。

## 库文件位置

源码：`参考资料/【正点原子】.../战舰V3 资料盘(A盘)/.../4，程序源码/2，标准例程-库函数版本/.../实验0-1 Template工程模板-新建工程章节使用/`

### 共享库（已提取，可直接用）

```
SPL/lib/
├── CMSIS/
│   ├── core_cm3.h              ← Cortex-M3 寄存器定义
│   └── startup_stm32f10x_hd.S  ← GCC GAS 启动文件（手写，替代 MDK .s）
├── FWLib/
│   ├── inc/  (23 个 .h)
│   └── src/  (misc.c + 24 个外设 .c)
├── SYSTEM/
│   ├── delay/delay.{c,h}       ← SysTick 延时（已修 GCC 兼容）
│   ├── sys/sys.{c,h}           ← 位带操作 + 内联汇编（已修 GCC 兼容）
│   └── usart/usart.{c,h}       ← 串口 printf（已修 GCC 兼容）
├── USER/
│   ├── stm32f10x.h             ← 寄存器定义（600KB）
│   ├── stm32f10x_conf.h        ← 外设头文件总开关
│   ├── stm32f10x_it.{c,h}      ← 中断服务函数模板
│   └── system_stm32f10x.{c,h}  ← SystemInit + SystemCoreClock
├── STM32F103ZET6_FLASH.ld      ← GCC 链接脚本（512K Flash + 64K SRAM）
└── Makefile.template           ← 项目 Makefile 模板

## 实际使用方案

所有 SPL 项目从 `SPL/lib/` 共享库中引用头文件和源文件，不按项目复制库代码。新建项目只需：
1. 创建项目目录 + `build/`
2. 从 `Makefile.template` 复制 Makefile 并调整 `PROJ_SRC`
3. 写 `main.c` + 项目自己的 `.c/.h`
4. `make` 编译，`make flash` 烧录

## SPL 最小项目所需文件

| 文件 | 位置 | 必需 | 说明 |
|------|------|------|------|
| `startup_stm32f10x_hd.S` | `SPL/lib/CMSIS/` | ✅ | GCC GAS 语法启动文件 |
| `core_cm3.h` | `SPL/lib/CMSIS/` | ✅ | Cortex-M3 寄存器定义 |
| `system_stm32f10x.c/.h` | `SPL/lib/USER/` | ✅ | SystemInit + SystemCoreClock |
| `stm32f10x.h` | `SPL/lib/USER/` | ✅ | 芯片寄存器定义 |
| `stm32f10x_conf.h` | `SPL/lib/USER/` | ✅ | 外设头文件总开关 |
| `stm32f10x_it.c/.h` | `SPL/lib/USER/` | ✅ | 中断服务函数模板 |
| `sys.c/.h` | `SPL/lib/SYSTEM/sys/` | ✅ | 位带操作 + 内联汇编（GCC 化） |
| `delay.c/.h` | `SPL/lib/SYSTEM/delay/` | ✅ | SysTick 延时 |
| `usart.c/.h` | `SPL/lib/SYSTEM/usart/` | 按需 | 串口 + printf（GCC 化） |
| `misc.c/.h` | `SPL/lib/FWLib/` | ✅ | NVIC + SysTick 配置 |
| `stm32f10x_rcc.c/.h` | `SPL/lib/FWLib/` | ✅ | 时钟配置 |
| `stm32f10x_gpio.c/.h` | `SPL/lib/FWLib/` | ✅ | GPIO |
| 其他外设 `.c/.h` | `SPL/lib/FWLib/` | 按需 | 在 Makefile 中取消注释即可 |
| `STM32F103ZET6_FLASH.ld` | `SPL/lib/` | ✅ | GCC 链接脚本（512K Flash + 64K SRAM） |
| `Makefile.template` | `SPL/lib/` | ✅ | 项目 Makefile 模板 |

## SPL vs HAL 关键差异

| | SPL | HAL |
|------|-----|-----|
| 初始化 | 直接写寄存器或调 `XXX_Init(&struct)` | `HAL_XXX_Init(&handle)` |
| 外设句柄 | 无全局 handle，配置在结构体 | 每个外设有全局 `hxxx` handle |
| 中断 | 手动 NVIC 配置 + `stm32f10x_it.c` | HAL 自动生成 + 回调函数 |
| 时钟 | `RCC_xxxCmd(ENABLE)` + 手动配置 | `HAL_RCC_xxx` + CubeMX 生成 |
| 代码量 | 少，只包含用到的 | 多，HAL 框架代码占空间 |

## GPIO 操作对比

```c
// SPL 方式
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOB, ENABLE);
GPIO_InitTypeDef g = {.GPIO_Pin = GPIO_Pin_5, .GPIO_Mode = GPIO_Mode_Out_PP, .GPIO_Speed = GPIO_Speed_50MHz};
GPIO_Init(GPIOB, &g);
GPIO_SetBits(GPIOB, GPIO_Pin_5);

// HAL 方式
__HAL_RCC_GPIOB_CLK_ENABLE();
GPIO_InitTypeDef g = {.Pin = GPIO_PIN_5, .Mode = GPIO_MODE_OUTPUT_PP, .Speed = GPIO_SPEED_FREQ_HIGH};
HAL_GPIO_Init(GPIOB, &g);
HAL_GPIO_WritePin(GPIOB, GPIO_PIN_5, GPIO_PIN_SET);
```

## 相关笔记
- [[STM32F103ZET6]]
- [[战舰V3 开发板综合]]
- [[战舰V3 板载外设冲突]]
- [[FSMC 时序配置]]
- [[STM32索引]]

## 实测修正（2026-06-26）

### GCC 兼容性修复

正点原子模板的 MDK 代码在 GCC 下无法编译，需要以下修复：

1. **启动文件**：`CORE/startup_stm32f10x_hd.s` 为 MDK/ARMCC 语法，已重写为 `SPL/lib/CMSIS/startup_stm32f10x_hd.S`（GCC GAS 语法）。中断向量表完全相同，只是汇编语法从 ARMCC → GAS。
2. **`core_cm3.c`**：使用 ARMCC 专有内联汇编 `strexb r0, r0, [r1]`，GCC 报 "registers may not be the same"。**解决方案**：不编译 `core_cm3.c`，只用 `core_cm3.h`（头文件中无 ARMCC 专有语法）。
3. **`sys.c`**：`__asm void MSR_MSP(u32 addr)` 是 MDK 语法，改为 `__attribute__((naked)) void MSR_MSP(u32 addr) { __asm__ volatile("msr msp, r0\nbx lr"); }`
4. **`usart.c`**：`#pragma import(__use_no_semihosting)` 是 MDK 专有，已删除。`_sys_exit` 空函数用 `specs=nosys.specs` 替代。`fputc` 重定向改为标准写法，加上 `(void)f` 消除 unused 警告。

### 错误 vs NAT

编译产物 `firmware.elf` 中包含的 bare-metal 警告（`_close/_lseek/_read/_write is not implemented`）是正常的——裸机程序不使用文件系统，这些函数永远不会被调用。`LOAD segment with RWX permissions` 也是正常的（Cortex-M3 SRAM 同时可读可写可执行）。
