---
level: 核心
tags: [STM32, SPL, ADC, DMA, 基础]
---

## 核心要点

SPL 的 ADC 配置用 `ADC_InitTypeDef`，通道用 `ADC_RegularChannelConfig`，单次转换触发用 `ADC_SoftwareStartConvCmd`，多通道连续采集必须配合 DMA。与 HAL 不同，SPL 的 ADC 校准用 `ADC_ResetCalibration` + `ADC_StartCalibration` 两步。

## 单通道轮询

```c
// 1. 时钟：ADC1 在 APB2
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOA | RCC_APB2Periph_ADC1, ENABLE);

// 2. GPIO 模拟输入
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin  = GPIO_Pin_0;          // PA0 = ADC1_IN0
gpio.GPIO_Mode = GPIO_Mode_AIN;
GPIO_Init(GPIOA, &gpio);

// 3. 配置 ADC（独立模式，单通道，连续转换）
ADC_InitTypeDef adc;
adc.ADC_Mode               = ADC_Mode_Independent;
adc.ADC_ScanConvMode       = DISABLE;   // 非扫描：单通道
adc.ADC_ContinuousConvMode = ENABLE;    // 连续转换
adc.ADC_ExternalTrigConv   = ADC_ExternalTrigConv_None;  // 软件触发
adc.ADC_DataAlign          = ADC_DataAlign_Right;
adc.ADC_NbrOfChannel       = 1;
ADC_Init(ADC1, &adc);

// 4. 配置通道（通道号、采样顺序、采样时间）
ADC_RegularChannelConfig(ADC1, ADC_Channel_0, 1, ADC_SampleTime_55Cycles5);

// 5. 校准（上电必做，Init 之后）
ADC_ResetCalibration(ADC1);
while (ADC_GetResetCalibrationStatus(ADC1));
ADC_StartCalibration(ADC1);
while (ADC_GetCalibrationStatus(ADC1));

// 6. 使能 + 触发
ADC_Cmd(ADC1, ENABLE);

// 7. 读取
ADC_SoftwareStartConvCmd(ADC1, ENABLE);
while (ADC_GetFlagStatus(ADC1, ADC_FLAG_EOC) == RESET);
uint16_t raw = ADC_GetConversionValue(ADC1);
float voltage = raw * 3.3f / 4096.0f;
```

> 连续模式 `ENABLE` 时，启动一次后 ADC 会自动循环——只需要启动一次。

## 多通道扫描 + DMA

此为竞赛最常用的模式——采集多路传感器而无需 CPU 参与。

```c
#define ADC_CH_NUM 4
uint16_t adc_buf[ADC_CH_NUM];  // ↓ 必须用 uint16_t，因为 ADC 12 位对齐到 16 位

// 1. ADC 配置
ADC_InitTypeDef adc;
adc.ADC_Mode               = ADC_Mode_Independent;
adc.ADC_ScanConvMode       = ENABLE;    // 扫描模式：多通道轮流
adc.ADC_ContinuousConvMode = ENABLE;    // 连续：采完一轮再来一轮
adc.ADC_ExternalTrigConv   = ADC_ExternalTrigConv_None;
adc.ADC_DataAlign          = ADC_DataAlign_Right;
adc.ADC_NbrOfChannel       = ADC_CH_NUM;
ADC_Init(ADC1, &adc);

// 2. 配置 4 个通道（顺序 = Rank 1~4）
ADC_RegularChannelConfig(ADC1, ADC_Channel_0, 1, ADC_SampleTime_55Cycles5);
ADC_RegularChannelConfig(ADC1, ADC_Channel_1, 2, ADC_SampleTime_55Cycles5);
ADC_RegularChannelConfig(ADC1, ADC_Channel_2, 3, ADC_SampleTime_55Cycles5);
ADC_RegularChannelConfig(ADC1, ADC_Channel_3, 4, ADC_SampleTime_55Cycles5);

// 3. 校准（同上，略）

// 4. DMA 配置：ADC1 → DMA1_Channel1
RCC_AHBPeriphClockCmd(RCC_AHBPeriph_DMA1, ENABLE);

DMA_InitTypeDef dma;
DMA_DeInit(DMA1_Channel1);
dma.DMA_PeripheralBaseAddr = (uint32_t)&ADC1->DR;
dma.DMA_MemoryBaseAddr     = (uint32_t)adc_buf;
dma.DMA_DIR                = DMA_DIR_PeripheralSRC;
dma.DMA_BufferSize         = ADC_CH_NUM;
dma.DMA_PeripheralInc      = DMA_PeripheralInc_Disable;  // 外设地址不变
dma.DMA_MemoryInc          = DMA_MemoryInc_Enable;        // 内存地址递增
dma.DMA_PeripheralDataSize = DMA_PeripheralDataSize_HalfWord;  // 关键！
dma.DMA_MemoryDataSize     = DMA_MemoryDataSize_HalfWord;
dma.DMA_Mode               = DMA_Mode_Circular;           // 循环模式
dma.DMA_Priority           = DMA_Priority_High;
dma.DMA_M2M                = DMA_M2M_Disable;
DMA_Init(DMA1_Channel1, &dma);

// 5. 启动
ADC_DMACmd(ADC1, ENABLE);   // ADC→DMA 链路
DMA_Cmd(DMA1_Channel1, ENABLE);
ADC_Cmd(ADC1, ENABLE);

ADC_SoftwareStartConvCmd(ADC1, ENABLE);

// 6. 主循环直接读 buf——DMA 自动刷新
while (1) {
    float temp  = adc_buf[0] * 3.3f / 4096.0f;
    float humid = adc_buf[1] * 3.3f / 4096.0f;
    float light = adc_buf[2] * 3.3f / 4096.0f;
    float volt  = adc_buf[3] * 3.3f / 4096.0f * 11.0f;  // 分压系数
    Delay_ms(100);
}
```

## 采样时间选择

| 采样周期（cycles） | 适用场景 |
|-------------------|---------|
| `ADC_SampleTime_1Cycles5` | 低阻抗源（运放输出） |
| `ADC_SampleTime_7Cycles5` | 适中，大部分场景首选 |
| `ADC_SampleTime_55Cycles5` | 中高阻抗源 |
| `ADC_SampleTime_71Cycles5` | 高阻抗源（分压电阻 >10kΩ） |
| `ADC_SampleTime_239Cycles5` | 极高阻抗 / 精度优先 |

总转换时间 = 采样时间 + 12.5 cycles。例：`ADC_SampleTime_55Cycles5` → 55.5+12.5 = 68 cycles，在 12MHz ADC 时钟下约 5.7μs。

## 内部传感器（温度 + VREFINT）

```c
// STM32F103 内部温度传感器接 ADC1_IN16，VREFINT 接 ADC1_IN17
ADC_RegularChannelConfig(ADC1, ADC_Channel_16, 5, ADC_SampleTime_239Cycles5);
ADC_RegularChannelConfig(ADC1, ADC_Channel_17, 6, ADC_SampleTime_239Cycles5);

// 也需使能（SPL 专用函数）
ADC_TempSensorVrefintCmd(ENABLE);

// 读 VREFINT 反算实际 VDDA
uint16_t vref = adc_buf[5];  // VREFINT 的 index
float vdda = 1.20f * 4096.0f / vref;

// 用实际 VDDA 修正其他通道
float real_v = raw * vdda / 4096.0f;
```

## 常见坑点

| 坑 | 原因 | 解决 |
|----|------|------|
| ADC 值乱跳 | VDDA 噪声大 | VDDA 引脚加 100nF + 10μF 去耦 |
| 多通道数据串位 | 采样时间不够→内部采样电容未放完电 | 调大采样时间 |
| 校准后第一次值不准 | 校准需要稳定周期 | 校准后丢一次再读 |
| DMA buffer 类型错 | 用了 `uint8_t[]` 而非 `uint16_t[]` | ADC 12 位 → 必须 16 位数组 |
| 忘了 `ADC_DMACmd` | ADC 没通知 DMA→DMA 不触发 | ADC_Cmd 之前调 `ADC_DMACmd(ADC1, ENABLE)` |
| `ADC_GetFlagStatus` 死循环 | 连续模式关掉了，没重新启动 | 确认 `ADC_ContinuousConvMode = ENABLE` |

## 相关笔记

- [[ADC 采样与 DMA]] — HAL 版本对比
- [[DMA 原理与配置]] — DMA 通道与模式详解
- [[SPL 时钟树配置]] — ADC 时钟预分频
