---
level: 进阶
tags: [STM32, SPL, 调试]
---

## 核心要点

SPL 项目的调试和 HAL 共用同一套硬件工具链（ST-Link + OpenOCD + RTT），但在代码层面有几处关键差异：SPL 没有句柄状态查询、没有 Error_Handler 回调、外设时钟忘记使能是最常见 bug。

## SPL 调试三板斧

| 工具 | 用途 |
|------|------|
| ST-Link + OpenOCD | 断点调试、寄存器查看 |
| GPIO 翻转 + 示波器 | 测 ISR 执行时间、逻辑分析 |
| RTT (Real-Time Transfer) | printf 替代，比串口快 100 倍 |

## SPL 特有常见问题

### 1. 外设不工作——时钟没开

SPL **不会**像 HAL Init 那样自动开时钟。这是 SPL 第一坑：

```c
// ❌ 错误：GPIO 配置了但不亮
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin  = GPIO_Pin_13;
gpio.GPIO_Mode = GPIO_Mode_Out_PP;
GPIO_Init(GPIOC, &gpio);
GPIO_SetBits(GPIOC, GPIO_Pin_13);  // 不起作用

// ✅ 正确：先开时钟
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOC, ENABLE);  // ← 必须有
GPIO_Init(GPIOC, &gpio);
GPIO_SetBits(GPIOC, GPIO_Pin_13);  // 正常工作
```

**快速诊断**：用调试器读外设寄存器——如果所有位都是默认值（未被写入），99% 是时钟没开。

### 2. 外设挂在错误的总线上

```c
// APB1 外设：TIM2~7, USART2/3, I2C1/2, SPI2/3
// APB2 外设：GPIOx, AFIO, ADC1/2, TIM1/8, USART1, SPI1

// ❌ 错误：USART1 用了 APB1
RCC_APB1PeriphClockCmd(RCC_APB1Periph_USART1, ENABLE);  // 编译不报错但不工作

// ✅ 正确：USART1 在 APB2
RCC_APB2PeriphClockCmd(RCC_APB2Periph_USART1, ENABLE);
```

### 3. 结构体参数未完全初始化

SPL 结构体字段多，遗漏一个字段就是随机值：

```c
// ❌ 错误：GPIO_Speed 忘填 = 随机值
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin  = GPIO_Pin_0;
gpio.GPIO_Mode = GPIO_Mode_Out_PP;
// gpio.GPIO_Speed 未赋值 → 随机！
GPIO_Init(GPIOA, &gpio);

// ✅ 正确：先全部置零再填，或用完整初始化
GPIO_InitTypeDef gpio;
GPIO_StructInit(&gpio);  // 填默认值
gpio.GPIO_Pin  = GPIO_Pin_0;
gpio.GPIO_Mode = GPIO_Mode_Out_PP;
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOA, &gpio);
```

> 每个外设都有 `xxx_StructInit()` 函数——`GPIO_StructInit`、`USART_StructInit`、`TIM_TimeBaseStructInit` 等。

### 4. I2C 卡死——CheckEvent 死循环

SPL I2C 用 `while (!I2C_CheckEvent(...))` 等待事件，一旦总线异常就卡死：

```c
// 带超时的 I2C 操作（替代裸 CheckEvent）
uint8_t I2C_CheckEventTimeout(I2C_TypeDef* I2Cx, uint32_t event, uint32_t timeout_ms) {
    uint32_t start = systick_ms;
    while (!I2C_CheckEvent(I2Cx, event)) {
        if ((systick_ms - start) > timeout_ms) return 0;  // 超时
    }
    return 1;
}
```

### 5. 中断标志忘清

SPL 的中断标志清除比 HAL 更手动：

```c
// 标准模式
void USART1_IRQHandler(void) {
    if (USART_GetITStatus(USART1, USART_IT_RXNE) != RESET) {
        // ❌ HAL 思维：清 flag 函数
        // USART_ClearITPendingBit(USART1, USART_IT_RXNE);

        // ✅ SPL 正确做法：读 DR 自动清 RXNE
        uint8_t data = USART_ReceiveData(USART1);
    }
    // IDLE 需要特殊处理——读 SR 再读 DR
    if (USART_GetITStatus(USART1, USART_IT_IDLE) != RESET) {
        uint8_t d1 = USART1->SR;  // 必须先读 SR
        uint8_t d2 = USART1->DR;  // 再读 DR 才能清 IDLE
        (void)d1; (void)d2;
    }
}
```

## 调试时检查清单

- [ ] 万用表测 VCC-GND 是否短路
- [ ] ST-Link 接线：SWDIO(PA13)、SWCLK(PA14)、GND、3.3V
- [ ] 确认 BOOT0=0, BOOT1=0（Flash 启动）
- [ ] `stm32f10x_conf.h` 中外设头文件已取消注释
- [ ] 工程宏定义：`USE_STDPERIPH_DRIVER` + 容量宏（`STM32F10X_MD`/`STM32F10X_HD`）
- [ ] 每个外设配前先 `RCC_xxxPeriphClockCmd`

## 非阻塞延时（替代 HAL_Delay）

SPL 没有 `HAL_Delay`，也不能用 `HAL_GetTick`，用 SysTick 自己实现：

```c
volatile uint32_t systick_ms = 0;

void SysTick_Handler(void) {
    systick_ms++;
}

void Delay_ms(uint32_t ms) {
    uint32_t start = systick_ms;
    while ((systick_ms - start) < ms);
}

// 非阻塞版本——主循环中用
uint32_t last_tick = 0;
while (1) {
    if (systick_ms - last_tick >= 100) {  // 每 100ms
        last_tick = systick_ms;
        // 执行周期性任务
    }
    // 其他逻辑继续运行，不冻结
}
```

## 调试安全注意事项

- ⚠️ 写寄存器前确认时钟已开——调试器读到全 0 先检查 RCC
- ⚠️ 首次上电前万用表测 VCC-GND 短路
- ⚠️ 调试会话与 CubeIDE 互斥——不能同时连接 ST-Link
- ⚠️ AI 写寄存器操作前确认地址正确

## 相关笔记

- [[HAL 库常见问题与调试]] — HAL 版本对比
- [[SPL 库概述与工程模板]] — SPL 工程配置
- [[SPL 时钟树配置]] — 外设时钟使能速查

## 实测修正（I 题 SPL 项目 2026-06-27）

基于 I 题完整开发过程中的调试经验，补充以下实战问题。

### 6. LCD 白屏——多路供电混用致电压异常

**验证过程**：USB + ST-Link + 12V + 降压模块多路供电混用，ST-Link 测得目标电压从正常 3.3V 飙升到 3.8V，STM32F103 额定 3.6V 上限被突破，LCD 白屏无任何显示。

**修改内容**：统一 5V 单路供电（战舰 V3 USB_232 口），拔掉其他所有外接电源。

**修正方案**：供电只用一路——USB_232 或 ST-Link 3.3V，不要混用。外接模块（L298N VM）必须独立供电且与 MCU 共地。

### 7. 光电开关极性不一致

**验证过程**：4 路同型号光电开关，S1(PE0)/S4(PE3) 低电平=遮挡，S2(PE1)/S3(PE2) 高电平=遮挡。不同批次或型号的输出极性可能不同。

**修改内容**：代码中 S2/S3 单独取反 `lv ^= 1`，不要假设所有传感器极性一致。

### 8. 手势 FSM 第二传感器离开丢失

**验证过程**：手快速划过时，第一传感器离开→第二传感器进入→离开的 4 步骤中，EXIT 中断可能因为 CPU 忙而丢失进入或离开事件。原 FSM 需要完整 4 步，速率超过一定速度就识别失败。

**修改内容**：改为"第一传感器进入→第二传感器进入（500ms 内）"即触发，不等离开事件。超时 500ms 才复位。

### 9. 栈溢出 HardFault——局部变量 + 子函数嵌套

**验证过程**：`display.c` 中的 `draw_sensor_bar` 被 `Display_Update` 调用，两者均有大量局部变量（char[40]、uint16_t 等），嵌套调用导致栈耗尽（栈仅 0x400=1KB）。现象：白屏（LCD 初始化后立刻 HardFault），MCU 仍在运行但显示卡死。

**修改内容**：去除子函数，将传感器状态绘制代码内联到各页面的 switch case 中，减少嵌套层级。

### 10. PC2LCD2002 字库格式

**验证过程**：正点原子参考例程 `实验13/font.h` 使用 PC2LCD2002 取模工具，格式为列行式 + C51。每 2 字节拼成一列（16 像素高），不同于常见的行优先格式。

**修改内容**：
- `lcdfont.h` 完整替换为参考例程的 font.h 数据
- `LCD_ShowChar` 使用参考算法：`csize = (size/8+((size%8)?1:0))*(size/2)`
- 新增 `LCD_Fast_DrawPoint`——NT35510 专用快速画点（每像素设一次窗口太慢）

### 11. L298N 电机不转

**验证过程**：L298N VM 接 5V，手势后屏幕显示 RUNNING + countdown，但电机不转。万用表测 IN1/IN2 电压正确（3.3V/0V），PWM 信号也有。

**修改内容**：L298N 内部有 ~2V 压降，5V-2V=3V 驱不动大多数直流电机。VM 必须接 7~12V 外接电源。ENA 跳线帽必须拔掉，否则 PWM 被旁路。
