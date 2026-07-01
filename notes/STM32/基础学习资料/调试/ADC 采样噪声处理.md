---
level: 进阶
tags: [STM32, 调试, ADC]
---

# ADC 采样噪声处理

## 症状：ADC 值乱跳

```
噪声来源排查：
[ ] VDDA 供电不稳 → 示波器看 VDDA 纹波
[ ] 输入信号本身抖动 → 先测 DC 电压确认
[ ] ADC 采样时间太短 → 高阻抗源需要更长采样时间
```

### 硬件对策
- VDDA 加 100nF + 10μF 电容到地（紧靠 MCU）
- 输入信号加 RC 低通（1kΩ + 100nF）
- 运放射随隔离高阻源

### 软件对策
```c
// 1. 延长采样周期
sConfig.SamplingTime = ADC_SAMPLETIME_71CYCLES_5;  // 高阻源用

// 2. 多次采样取平均（最简单）
#define N 16
uint32_t sum = 0;
for (int i = 0; i < N; i++) {
    HAL_ADC_Start(&hadc1);
    HAL_ADC_PollForConversion(&hadc1, 10);
    sum += HAL_ADC_GetValue(&hadc1);
}
uint32_t value = sum / N;
```

## 症状：多通道数据串位

扫描模式下，上一通道的电荷没放完 → 交叉干扰。

```c
// 对策：增大采样时间，或通道间加空周期
sConfig.SamplingTime = ADC_SAMPLETIME_71CYCLES_5;
```

## 症状：忘校准

```c
// ST 手册要求上电后至少校准一次
HAL_ADCEx_Calibration_Start(&hadc1);  // Init 之后、Start 之前
```

## 症状：电压绝对不准

没有精准的参考源。内置 VREFINT 做修正：

```c
// CubeMX 开启 Vrefint Channel（ADC1_IN17）
uint16_t vref = adc_buf[VREF_IDX];
float vdda = 1.20f * 4096.0f / vref;      // 反算实际 VDDA
float real_voltage = raw * vdda / 4096.0f; // 修正
```

## SPL 对照

```c
// 1. 延长采样周期
ADC_RegularChannelConfig(ADC1, ADC_Channel_0, 1, ADC_SampleTime_71Cycles5);

// 2. 多次采样取平均（SPL 方式）
#define N 16
uint32_t sum = 0;
for (int i = 0; i < N; i++) {
    ADC_SoftwareStartConvCmd(ADC1, ENABLE);
    while (!ADC_GetFlagStatus(ADC1, ADC_FLAG_EOC));
    sum += ADC_GetConversionValue(ADC1);
}
uint32_t value = sum / N;

// 3. 校准
ADC_ResetCalibration(ADC1);
while (ADC_GetResetCalibrationStatus(ADC1));
ADC_StartCalibration(ADC1);
while (ADC_GetCalibrationStatus(ADC1));

// 4. VREFINT 修正（ADC1_IN17）
uint16_t vref = adc_buf[VREF_IDX];
float vdda = 1.20f * 4096.0f / vref;
float real_voltage = raw * vdda / 4096.0f;
```

## 相关笔记
- [[ADC 采样与 DMA]] — HAL 版本
- [[SPL ADC 与 DMA]] — SPL 版本
- [[DMA 原理与配置]]
