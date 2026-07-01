---
level: 入门
tags: [STM32, SPL, GPIO, 基础]
---

## 核心要点

SPL 的 GPIO 操作比 HAL 更直接：用 `GPIO_InitTypeDef` 结构体配置模式，用 `GPIO_SetBits`/`GPIO_ResetBits` 控制输出，用 `GPIO_ReadInputDataBit` 读输入。相比 HAL，少了句柄封装，代码更紧凑。

## GPIO 配置流程

```
RCC_APB2PeriphClockCmd → GPIO_InitTypeDef → GPIO_Init → 读写操作
```

### 输出模式示例

```c
// 1. 必须手动开时钟
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOB, ENABLE);

// 2. 配置结构体
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin   = GPIO_Pin_0;            // PB0
gpio.GPIO_Mode  = GPIO_Mode_Out_PP;      // 推挽输出
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOB, &gpio);

// 3. 操作引脚
GPIO_SetBits(GPIOB, GPIO_Pin_0);         // PB0 = 1
GPIO_ResetBits(GPIOB, GPIO_Pin_0);       // PB0 = 0
GPIO_WriteBit(GPIOB, GPIO_Pin_0, Bit_SET);
GPIO_WriteBit(GPIOB, GPIO_Pin_0, Bit_RESET);
```

### 输入模式示例

```c
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA, ENABLE);

GPIO_InitTypeDef gpio;
gpio.GPIO_Pin  = GPIO_Pin_1;
gpio.GPIO_Mode = GPIO_Mode_IPU;          // 上拉输入
GPIO_Init(GPIOA, &gpio);

uint8_t level = GPIO_ReadInputDataBit(GPIOA, GPIO_Pin_1);
if (level == Bit_SET) {
    // PA1 为高
}
```

## 8 种模式（GPIO_Mode 枚举）

| 模式 | SPL 宏 | 用途 |
|------|--------|------|
| 推挽输出 | `GPIO_Mode_Out_PP` | LED、继电器 |
| 开漏输出 | `GPIO_Mode_Out_OD` | I2C、线与 |
| 复用推挽 | `GPIO_Mode_AF_PP` | USART TX、SPI SCK |
| 复用开漏 | `GPIO_Mode_AF_OD` | I2C SDA/SCL |
| 浮空输入 | `GPIO_Mode_IN_FLOATING` | 按键（需外部上拉） |
| 上拉输入 | `GPIO_Mode_IPU` | 按键（默认高） |
| 下拉输入 | `GPIO_Mode_IPD` | 按键（默认低） |
| 模拟输入 | `GPIO_Mode_AIN` | ADC |

> SPL 没有单独的 "Analog" 宏——直接用 `GPIO_Mode_AIN`。

## 寄存器直操作（更快，SPL 可混用）

```c
GPIOB->ODR |=  (1 << 0);   // PB0 = 1
GPIOB->ODR &= ~(1 << 0);   // PB0 = 0
GPIOB->BSRR = (1 << 0);    // PB0 = 1（原子操作）
GPIOB->BRR  = (1 << 0);    // PB0 = 0（原子操作）
// 读
uint16_t in = GPIOA->IDR;  // 整组输入数据
uint16_t out = GPIOB->ODR; // 整组输出数据
```

> ODR 的读-改-写是非原子的，ISR 中多引脚操作优先用 BSRR/BRR。

## 时钟使能速查

SPL 中 **GPIO 都在 APB2 总线上**，所有 GPIO 组统一用：

```c
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA, ENABLE);
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOB, ENABLE);
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOC, ENABLE);
// 可合并
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA | RCC_APB2Periph_GPIOB | RCC_APB2Periph_GPIOC, ENABLE);
```

> 复用功能（AF）还需额外开 AFIO 时钟：`RCC_APB2PeriphClockCmd(RCC_APB2Periph_AFIO, ENABLE);`

## 常见坑点
- **忘开时钟**：SPL 不会自动开时钟——`RCC_APB2PeriphClockCmd` 必须先调
- **开漏不加上拉**：引脚一直低电平→外接 4.7kΩ~10kΩ 上拉电阻
- **PB3/PB4 被 JTAG 占用**：开 AFIO 时钟后调 `GPIO_PinRemapConfig(GPIO_Remap_SWJ_JTAGDisable, ENABLE)` 释放
- **读 ODR 而非 IDR**：ODR 是上次写的值≠实际引脚电平，输入用 IDR

## 相关笔记
- [[GPIO 配置与使用]] — HAL 版本对比
- [[SPL 外部中断与 NVIC]]
- [[C语言基础]]
