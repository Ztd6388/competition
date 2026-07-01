---
level: 进阶
tags: [STM32, 调试, I2C]
---

# I2C 通信故障排查

从各模块笔记"常见坑点"提炼，实战踩坑汇总。

## 症状：通信无响应（HAL_TIMEOUT）

最常见。排查顺序：

### 1. 硬件检查
```
[ ] SDA/SCL 有上拉电阻（4.7kΩ 接到 3.3V）？用万用表量
[ ] 设备地址正确？文档 7-bit → HAL 用 <<1
    例子：MPU6050 文档 0x68 → HAL 用 0x68<<1 = 0xD0
[ ] VCC/GND 都接了吗？
```

### 2. 扫描总线确认设备在线
```c
for (uint8_t addr = 1; addr < 128; addr++) {
    if (HAL_I2C_IsDeviceReady(&hi2c1, addr << 1, 1, 10) == HAL_OK)
        printf("Found at 0x%02X\n", addr);
}
```

### 3. 降速
```c
hi2c1.Init.ClockSpeed = 100000;  // 降到 100kHz（不要 400kHz）
```

### 4. 软件复位 I2C 外设
```c
hi2c1.Instance->CR1 |= I2C_CR1_SWRST;
hi2c1.Instance->CR1 &= ~I2C_CR1_SWRST;
```

## 症状：间歇性失败

- 杜邦线接触不良 → 焊接或用质量好的跳线
- 电源噪声 → I2C 设备旁加 100nF 滤波电容
- 多设备地址冲突 → 扫描总线确认每个设备地址不同

## 症状：时钟延展卡死

STM32F1 硬件 I2C 的经典 bug。设备拉低 SCL 让主机等待，但 STM32 没等到→死等。

**终极方案**：切到软件模拟 I2C（见 [[I2C 实战：多设备与故障排查]] 中的软件 I2C 代码）。

## SPL 对照

```c
// 总线扫描（SPL 方式）
for (uint8_t addr = 1; addr < 128; addr++) {
    I2C_GenerateSTART(I2C1, ENABLE);
    while (!I2C_CheckEvent(I2C1, I2C_EVENT_MASTER_MODE_SELECT));
    I2C_Send7bitAddress(I2C1, addr, I2C_Direction_Transmitter);
    // 有 ACK → 设备在线
    if (I2C_CheckEvent(I2C1, I2C_EVENT_MASTER_TRANSMITTER_MODE_SELECTED)) {
        printf("Found at 0x%02X\n", addr);
    }
    I2C_GenerateSTOP(I2C1, ENABLE);
}

// 降速
I2C_InitStructure.I2C_ClockSpeed = 100000;

// 软件复位 I2C
I2C_SoftwareResetCmd(I2C1, ENABLE);
I2C_SoftwareResetCmd(I2C1, DISABLE);

// 阻塞检测 → 从机拉死总线
// while (!I2C_CheckEvent(I2C1, xxx)) 无限等待 → 加超时计数
uint32_t timeout = 100000;
while (!I2C_CheckEvent(I2C1, I2C_EVENT_xxx) && --timeout);
if (timeout == 0) { /* 超时 → 软件复位 */ }
```

> SPL 中 I2C 地址直接传入 7-bit，无需左移。详见 [[SPL I2C 通信]]。

## 相关笔记
- [[I2C 实战：多设备与故障排查]] — HAL 版本
- [[SPL I2C 通信]] — SPL 版本
- [[SPL 常见问题与调试]]
- [[通信接口选型]]
