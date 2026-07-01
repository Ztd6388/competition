---
level: 进阶
tags: [STM32, 模块, 传感器, 压力]
source: "Interlink FSR 400 Series"
---

# 薄膜压力传感器 FSR

## 核心要点
FSR（Force Sensing Resistor）是力敏电阻传感器——施加压力→电阻下降（>10MΩ → <100Ω）。力范围 0.2N~20N，响应时间 <3μs，寿命 1000 万次。用于检测按压力度、握力检测、坐姿监测、电子秤。输出连续模拟量，接 ADC 读取。

## 关键参数

| 参数 | 值 |
|------|-----|
| 触发力 | ≥0.2N |
| 力范围 | 0.2N~20N |
| 无压力电阻 | >10MΩ |
| 响应时间 | <3μs |
| 寿命 | 1000 万次 @1kg |
| 厚度 | 0.30mm~0.46mm |

## 接线（分压电路）

```
VCC(3.3V) → RM(固定电阻) → AO(ADC) → FSR → GND
                            ↑
                  AO 电压随压力增大而升高
```

RM 选择：建议 10kΩ，兼顾灵敏度和量程。

## 代码

```c
// 分压测力
HAL_ADC_Start(&hadc1);
HAL_ADC_PollForConversion(&hadc1, 100);
uint32_t raw = HAL_ADC_GetValue(&hadc1);
float vout = raw * 3.3f / 4096.0f;
// R_FSR = RM * (VCC - Vout) / Vout
float r_fsr = 10000.0f * (3.3f - vout) / vout;
// 电阻 → 力需要标定（非线性的对数关系，逐个传感器标定）
```

## 标定方法
1. 用已知重量的砝码依次测试
2. 记录 FSR 阻值 vs 砝码重量
3. 拟合 $\log F = a \times \log R + b$ 或直接查表

## 常见坑点
- FSR 不是精密传感器→±6% 的批次偏差→每次用新的 FSR 都要重新标定
- 测量区域必须均匀受力→点状按压 vs 面状按压读数差异大
- 低温性能下降→-40°C 后电阻变化 -10%
- 不能直接接 ADC→必须加分压电阻 RM

## 相关笔记
- [[ADC 采样与 DMA]]
- [[ACS712 电流传感器]]
