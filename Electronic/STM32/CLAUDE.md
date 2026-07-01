# STM32 项目规范

## 项目组织

STM32 项目按开发方式分两类：

| 方式 | 库类型 | 配置工具 | IDE | 适用场景 |
|------|--------|---------|-----|---------|
| **Keil 直接开发** | SPL / 寄存器 | 手写 | Keil5 MDK | 竞赛主力、深度控制 |
| **CubeMX → Keil** | HAL | CubeMX (CubeIDE) | CubeIDE生成代码 → Keil5编译烧录 | 快速原型、学习 HAL |

### Keil 直接开发流程
1. Keil5 新建项目 → 选择芯片 STM32F103C8T6
2. 添加启动文件 + SPL/寄存器代码
3. 配置工程选项（头文件路径、宏定义：`STM32F10X_MD,USE_STDPERIPH_DRIVER`）
4. 编写代码 → Build (F7) → Download (F8) → Debug (Ctrl+F5)

### CubeMX → Keil 流程
1. CubeIDE/CubeMX 图形化配置引脚、时钟、外设
2. 生成代码（MDK-ARM 格式）
3. 在 Keil5 中打开 `.uvprojx` 工程
4. 在 `USER CODE BEGIN/END` 块中编写自定义代码
5. Build → Download → Debug

## 权限
继承 L1：所有操作默认允许。

## 代码约定（通用）
- 排版：K&R 风格，空行不刻意均匀
- 路径：头文件 `#include` 使用相对路径，不依赖绝对路径或 IDE 环境变量
- 整数类型：使用 `stdint.h`（`uint8_t`、`int32_t` 等），不用 `int`、`char` 等平台相关类型
- 变量命名：简短，循环用 `i`
- 引脚：不把所有引脚定义为宏，直接使用 GPIO 端口和引脚数字
- 延时：空循环延时
- 操作：尽量使用寄存器操作
- 非阻塞延时：时间戳 + 状态机，不冻结主循环
- **文件名禁用中文**：项目目录名、源文件名只用英文小写+连字符。Keil 不兼容中文路径

### Keil 项目配置规范
- **Device**：STM32F103C8T6（默认）
- **C/C++ 选项卡**：
  - Define：`STM32F10X_MD`（必选）、`USE_STDPERIPH_DRIVER`（SPL项目）
  - Include Paths：添加所有需要的头文件目录
  - Optimization：调试阶段 `-O0`，正式比赛 `-O2`
- **Debug 选项卡**：ST-Link Debugger → SW 模式
- **Flash Download 选项卡**：Programming Algorithm → STM32F10x Med-density Flash
- **Target 选项卡**：晶振 8.0MHz（外部HSE）

### HAL 项目专用
- 所有自定义代码写在 `USER CODE BEGIN/END` 块内
- I2C 地址：文档使用 7-bit 地址，代码中注明 HAL 地址（<<1）
- ISR 中直接读 DR 寄存器，绕过 HAL 保证低延迟
- 初始化阶段检查返回值，失败进入 `Error_Handler`
- 主循环中可不检查返回值，避免阻塞

### SPL 项目专用
- 手写外设初始化结构体 + `RCC_xxxClockCmd`
- ISR 手写，在 `stm32f10x_it.c` 或各模块 `.c` 中实现
- I2C 地址：SPL 的 `I2C_Send7bitAddress` 内部已左移，传入 7-bit 地址即可
- 系统时钟：`SystemInit()`（`system_stm32f10x.c` 中）自动配置 HSE→PLL→72MHz
- SysTick：`SysTick_Config(SystemCoreClock/1000)` 配置 1ms 中断
- 新建 `.c` 后需手动加入 Keil 工程（Project → Add Existing Files）

## 项目 CLAUDE.md（L3）
每个 STM32 项目必须有 L3 `CLAUDE.md`，与 L1 `competition/CLAUDE.md` + L2 `Electronic/CLAUDE.md` + 本文件同时生效。

从 `Electronic/template/CLAUDE.md` 复制骨架后填写。

必须包含：
- 引脚映射表
- 时钟配置（如有修改）
- 特有模块说明
- 历史决策记录

## 日志规范
每个 STM32 项目根目录下必须创建 `日志.md`，方便助手和选手追踪项目演进。

格式：每一条记录包含时间戳 + 修改类型 + 内容摘要。

```markdown
# [项目名] 日志

| 时间 | 类型 | 内容 |
|------|------|------|
| 2026-07-01 14:30 | 引脚分配 | PB0→LED, PA0→按键 |
| 2026-07-01 15:00 | 时钟配置 | HSI→HSE 8MHz, PLL×9=72MHz |
| 2026-07-01 16:00 | Bug修复 | I2C 超时：SCL 频率从 400kHz 降到 100kHz 解决 |
| 2026-07-01 17:00 | 模块接入 | 新增 OLED 0.96寸, I2C 地址 0x3C |
```

修改类型可选：`引脚分配` `时钟配置` `外设配置` `Bug修复` `模块接入` `代码重构` `调试经验` `性能优化` `其他`

记录时机：
- 每次修改代码/配置后立即追加一条
- 每次调试解决一个 Bug 后追加一条（含原因和解决方案）
- 每天收工前回顾当天改动，补漏
- 项目结束后，助手从 `日志.md` 提取调试经验写入 `notes/STM32/调试经验/`
