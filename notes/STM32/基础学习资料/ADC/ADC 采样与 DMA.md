---
level: 核心
tags: [STM32, ADC, 基础]
---

## 核心要点
STM32F103 内置 12 位逐次逼近 ADC，2 个独立单元（ADC1/2），最多 16 个外部通道 + 2 个内部通道（温度传感器 / 参考电压），最大采样率 1Msps。

$$
V_{in} = \frac{ADC\_Value}{4096} \times V_{ref}
$$

$V_{ref}$ 由 VDDA 引脚供给，通常 3.3V。12 位分辨率意味着 4096 级阶梯，每级约 0.8mV。

## 四种采样模式

| 模式 | 怎么工作 | 什么时候用 |
|------|----------|-----------|
| 单次 | 触发一次→采集一次→停 | 偶尔读一次传感器 |
| 连续 | 一直自动采集，采完立刻开始下一次 | 持续监测一个信号 |
| 扫描 | 按顺序把多个通道轮一遍 | 多路传感器 |
| 注入 | 高优先级通道插队（可打断扫描） | 紧急信号监测 |
| 扫描+连续 | 多通道轮流，采完一轮立刻下一轮 | 多路持续监测（配合DMA） |

## 单通道轮询

最简单的方式。求稳不求快时用：

```c
ADC_HandleTypeDef hadc1;

hadc1.Instance = ADC1;
hadc1.Init.ScanConvMode = ADC_SCAN_DISABLE;
hadc1.Init.ContinuousConvMode = ENABLE;
hadc1.Init.DataAlign = ADC_DATAALIGN_RIGHT;
HAL_ADC_Init(&hadc1);

// 校准（Init 之后、Start 之前）
HAL_ADCEx_Calibration_Start(&hadc1);

HAL_ADC_Start(&hadc1);
if (HAL_ADC_PollForConversion(&hadc1, 100) == HAL_OK) {
    uint32_t raw = HAL_ADC_GetValue(&hadc1);
    float voltage = raw * 3.3f / 4096.0f;
}
```

## 多通道扫描 + DMA（实战核心）

这是竞赛最常用的模式——4 路传感器同时采集，DMA 自动搬运数据到数组，CPU 不参与。

### CubeMX 配置三步

1. **ADC 侧**：Pinout → 选择 PA0~PA3 为 ADC_IN0~IN3；ADC1 → Scan Conversion Mode = Enable，Number of Conversion = 4，分别设每个通道的 Rank 和采样时间。Continuous Conversion = Enable。
2. **DMA 侧**：ADC1 → DMA Settings → Add → Direction = Peripheral to Memory，Mode = Circular，Width = Half Word。
3. **主程序**：

```c
#define ADC_CHANNELS 4
uint16_t adc_buf[ADC_CHANNELS];
// adc_buf[0]=IN0, [1]=IN1, [2]=IN2, [3]=IN3

// 启动（校准之后）
HAL_ADC_Start_DMA(&hadc1, (uint32_t*)adc_buf, ADC_CHANNELS);

// 主循环中随时读取——buf 里的值由 DMA 自动刷新
while (1) {
    float temp   = adc_buf[0] * 3.3f / 4096.0f;
    float humid  = adc_buf[1] * 3.3f / 4096.0f;
    float light  = adc_buf[2] * 3.3f / 4096.0f;
    float volt   = adc_buf[3] * 3.3f / 4096.0f * 11.0f;  // 电阻分压 11:1
    HAL_Delay(100);
}
```

DMA 的工作原理参见 [[DMA 原理与配置]]（通道映射、Normal vs Circular、数据宽度对齐）。

## 采样时间选择

采样周期越长越准，但速度越慢。STM32 ADC 的采样周期 = (SamplingTime + 12.5) 个 ADC 时钟周期。

| 采样周期 | 适用 |
|----------|------|
| 1.5 cycles | 低阻抗信号源（运放输出） |
| 7.5 cycles | 适中，大部分场景的首选 |
| 71.5 cycles | 高阻抗源（分压电阻 >10kΩ） |
| 239.5 cycles | 极高阻抗源 / 精度最优先 |

```c
// CubeMX 配置或代码中设
sConfig.SamplingTime = ADC_SAMPLETIME_71CYCLES_5;  // 高阻抗分压电阻用
```

## 内部传感器

STM32F103 内置温度传感器（接 ADC1_IN16）和内部参考电压 VREFINT（ADC1_IN17）。常用于校准：

```c
// CubeMX 开启 Temperature Sensor Channel + Vrefint Channel
uint16_t vref = adc_buf[VREF_IDX];      // VREFINT 实际值
float vdda = 1.20f * 4096.0f / vref;    // 反算实际的 VDDA 电压

// 用实际 VDDA 修正其他通道的电压计算
float real_voltage = raw * vdda / 4096.0f;
```

## 常见坑点

| 坑 | 原因 | 解决 |
|----|------|------|
| ADC 值乱跳 | VDDA 噪声大 | VDDA 加 100nF + 10μF 电容到地 |
| 多通道数据串位 | SamplingTime 不够，上一通道没放完电 | 调大采样时间或在通道间加空周期 |
| 忘了校准 | ST 手册要求每次上电校准一次 | `HAL_ADCEx_Calibration_Start(&hadc1)` |
| DMA buffer 类型不对 | ADC 12 位结果存 16 位 → 必须 `uint16_t[]` | 用 `uint16_t`，DMA Width = Half Word |
| 参考电压不准 | LDO 实际输出 ≠ 3.300V | 用内部 VREFINT 反算，或外接 TL431 |

## 相关笔记
- [[DMA 原理与配置]] — DMA 通道映射与模式详解
- [[GPIO 配置与使用]] — 模拟输入引脚配置
- [[MPU6050 姿态传感器]] — I2C 传感器对比
