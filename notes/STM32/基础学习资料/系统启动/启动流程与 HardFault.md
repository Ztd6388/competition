---
level: 入门
tags: [STM32, 系统, 基础]
---

## 核心要点
系统上电后，STM32 从 0x0000_0000 取栈顶地址，0x0000_0004 取复位向量入口，然后跳转到复位处理函数（`Reset_Handler`）→ 初始化数据段 → 调用 `main()`。理解启动流程是排查 HardFault 的前提。

## 启动流程

```
上电
  → MSP = [0x0000_0000]           # 取主栈指针
  → PC  = [0x0000_0004]           # 跳转 Reset_Handler
      → SystemInit()              # 配置时钟（HSE/PLL）
      → __main() or __libc_init_array()  # 初始化 .data/.bss
          → 复制 .data 段（Flash → SRAM）
          → 清零 .bss 段
          → 调用 C++ 全局构造（如有）
      → main()                    # 用户程序入口
```

## BOOT 引脚选择启动源

| BOOT1 | BOOT0 | 启动区域 |
|-------|-------|----------|
| X | 0 | Flash（0x0800_0000） |
| 0 | 1 | 系统存储器（0x1FFF_F000，内置 Bootloader） |
| 1 | 1 | SRAM（0x2000_0000） |

正常跑程序：BOOT0=0。串口下载：BOOT0=1, BOOT1=0。

## 中断向量表

```c
// 在 startup_stm32f103xb.s 中定义
__Vectors:
    .word  _estack          // 0x0000: 初始栈顶
    .word  Reset_Handler    // 0x0004: 复位
    .word  NMI_Handler      // 0x0008: 不可屏蔽中断
    .word  HardFault_Handler // 0x000C: 硬件错误
    .word  MemManage_Handler // 0x0010: 内存管理错误
    .word  BusFault_Handler  // 0x0014: 总线错误
    .word  UsageFault_Handler // 0x0018: 使用错误
    // ... 外设中断向量 ...
```

向量表可重映射到 SRAM（`SCB->VTOR = 0x20000000`），用于动态加载固件。

## HardFault 排查

进入 HardFault 时：
```c
// HardFault 处理中打印关键寄存器
void HardFault_Handler(void) {
    uint32_t *sp = (uint32_t*)__get_PSP();  // 或 MSP
    uint32_t pc = sp[6];  // 压栈的 PC
    uint32_t lr = sp[5];  // 压栈的 LR
    // pc 指向出错位置
    while(1);
}
```

常见原因：
- 野指针 / NULL 解引用
- 栈溢出覆盖相邻数据
- Flash 未擦除直接写
- 未开外设时钟就访问寄存器

## 链接脚本要点

```ld
MEMORY {
    FLASH (rx) : ORIGIN = 0x08000000, LENGTH = 64K
    SRAM (rwx) : ORIGIN = 0x20000000, LENGTH = 20K
}
```
- FLASH 存 `.text`（代码）、`.rodata`（只读数据）、`.data` 初始值
- SRAM 存 `.data`（已初始化全局变量）、`.bss`（零初始化）、堆栈

## 常见坑点
- 忘设 BOOT0=0 → 上电不进程序
- 栈太小 + 递归 → HardFault
- 中断向量表偏移忘设 → IAP/OTA 后中断不响应

## 相关笔记
- [[内存布局与优化]]
- [[C语言基础]]
