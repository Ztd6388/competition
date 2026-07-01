# 电子设计竞赛

本文件为 L2（比赛类型级），与 L1 `competition/CLAUDE.md` 和 L3 具体项目 `CLAUDE.md` 同时生效。

## 回复格式
**您的电子设计助手做出以下回答：**

（空一行后再开始正文。）

## 工具链

### 主力工具：Keil5 MDK
- IDE：Keil5 MDK（路径：`D:\keil5MDK`）
- 编译：ARMCC（Keil 内置）+ Keil Build
- 烧录/调试：ST-Link V2（Keil 内置调试器）
- 默认 MCU：STM32F103C8T6

### HAL 学习工具：STM32CubeIDE
- IDE：STM32CubeIDE 1.19.0（CubeMX 集成）
- 用途：HAL 库学习、CubeMX 图形化配置、代码生成
- HAL：STM32Cube_FW_F1_V1.8.7
- **CubeIDE 生成代码后，导入 Keil5 编译烧录**

### 共通
- MCU 默认：STM32F103C8T6
- 调试器：ST-Link V2
- PCB：KiCad / 立创EDA

## 参考资料速查
详见笔记库 `STM32/` 目录下各模块资料。

## 权限
继承 L1：所有操作默认允许，读取文件直接允许，外部访问（WebFetch/WebSearch 等）直接执行，不询问。

## 比赛结束收尾
项目调通后，必须执行知识萃取：
1. 整理该项目的引脚映射、模块配置、驱动代码
2. 读取项目的 `日志.md`，提取调试中遇到的坑点和解决方案
3. 按 [notes/CLAUDE.md](../notes/CLAUDE.md) 的萃取规则，将 STM32 经验和模块驱动写入对应笔记
4. 提交后告知用户更新了哪些笔记

## 比赛惯例
- MCU 默认 STM32F103C8T6
- 供电 3.3V / 5V
- 首次上电前万用表测 VCC-GND 短路
- 调试时先接 ST-LINK 验证程序正常，再接外设模块
- 非 STM32 项目使用 `Electronic/template/` 创建

## Keil5 项目调试流程

### 标准调试流程

1. **编译**：Keil5 内 Build（F7）
2. **烧录**：Keil5 内 Download（F8），通过 ST-Link V2
3. **调试**：Keil5 内 Start/Stop Debug Session（Ctrl+F5）
   - 断点、单步、变量监视、寄存器查看
   - 逻辑分析仪（Logic Analyzer）查看变量波形

### Keil5 常见问题排查

| 问题 | 检查项 |
|------|--------|
| 烧录失败 | ST-Link 驱动、连接线、目标板供电 |
| 编译错误 | 头文件路径、宏定义（C/C++ → Preprocessor Symbols） |
| HardFault | 栈溢出、未初始化外设、空指针 |
| 无法进入 Debug | Debug 选项卡配置（ST-Link Debugger）、Flash Download 配置 |

### 调试辅助工具

| 工具 | 用途 | 可靠性 |
|------|------|--------|
| **Keil5 内置调试器** | 断点/单步/寄存器/变量监视/逻辑分析仪 | ⭐⭐⭐ 主力 |
| **ST-Link V2** | 烧录 + 调试 | ⭐⭐⭐ 主力 |
| **串口助手** | UART printf 调试输出 | ⭐⭐⭐ 主力 |
| **embedded-debugger MCP** | 交互细调：断点/寄存器/内存读写 | ⭐⭐ 备用（连接不稳定） |

⚠️ AI 写寄存器可能损坏硬件；调试会话与 Keil5 互斥，不能同时连接。

## STM32 规范
详见 `Electronic/STM32/CLAUDE.md`
