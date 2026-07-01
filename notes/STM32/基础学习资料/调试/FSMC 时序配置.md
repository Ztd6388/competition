---
level: 进阶
tags: [STM32, 调试, FSMC, LCD]
date: 2026-06-26
---

# FSMC 时序配置

## CubeMX 默认值陷阱

CubeMX 生成 `MX_FSMC_Init` 时自动填入：

```c
Timing.AddressHoldTime = 15;   // 应为 0
Timing.CLKDivision     = 16;   // 应为 0
Timing.DataLatency     = 17;   // 应为 0
ExtTiming 同上
```

**这些值在异步模式（AccessMode=A）下是无效的，但非零值仍会导致 FSMC 通信异常。**

## 正确值（NT35510 验证通过）

| 参数 | 读时序 | 写时序 |
|------|--------|--------|
| AddressSetupTime | 0 | 0 |
| AddressHoldTime | 0 | 0 |
| DataSetupTime | 15 | 3 |
| BusTurnAround | 0 | 0 |
| CLKDivision | 0 | 0 |
| DataLatency | 0 | 0 |
| AccessMode | A | A |
| ExtendedMode | Enable | — |

## 注意事项

1. **每次 GENERATE CODE 会覆盖**，必须在 `USER CODE BEGIN FSMC_Init 1` 之后手动修正
2. 最佳实践：前期一次性配好 CubeMX，之后永远不点 GENERATE CODE
3. CLKDivision/DataLatency 只在同步模式（AccessMode=C/D）下有效

## SPL 对照

CubeMX 那一套在 SPL 中不存在。SPL 用 `FSMC_NORSRAMInit()` 初始化，所有时序参数手动填充结构体：

```c
FSMC_NORSRAMInitTypeDef fsmc = {0};
FSMC_NORSRAMTimingInitTypeDef t = {0};

t.FSMC_AddressSetupTime = 0;
t.FSMC_AddressHoldTime  = 0;
t.FSMC_DataSetupTime    = 3;   // 写时序
t.FSMC_BusTurnAroundDuration = 0;
t.FSMC_CLKDivision      = 0;
t.FSMC_DataLatency      = 0;
t.FSMC_AccessMode       = FSMC_AccessMode_A;

fsmc.FSMC_Bank           = FSMC_Bank1_NORSRAM4;
fsmc.FSMC_MemoryType     = FSMC_MemoryType_NOR;
fsmc.FSMC_ReadWriteTimingStruct = &t;        // 读时序
fsmc.FSMC_WriteTimingStruct     = &wt;       // 写时序（ADDSET=0, DATAST=3）
fsmc.FSMC_ExtendedMode   = FSMC_ExtendedMode_Enable;
// ... 其余参数
FSMC_NORSRAMInit(&fsmc);
FSMC_NORSRAMCmd(FSMC_Bank1_NORSRAM4, ENABLE);
```

SPL 不受 GENERATE CODE 覆盖影响，所有值一次写定。

## 相关笔记
- [[TFT LCD 驱动（中景园）]]
- [[NT35510 LCD 驱动]]
- [[STM32 引脚功能速查]]
- [[SPL 标准库使用指南]]
