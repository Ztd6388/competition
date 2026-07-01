---
level: 核心
tags: [STM32, 通信, I2C]
---

## 核心要点
I2C 是竞赛连传感器最常用的总线——两根线挂十几个设备。但 STM32F1 的硬件 I2C 臭名昭著的 buggy（时钟延展卡死）。实战策略：能用硬件 I2C 就用（CubeMX 默认 100kHz 最稳），出问题切软件模拟 I2C 保底。

## 硬件 I2C 标准操作

```c
#define DEV_ADDR (0x68 << 1)  // 7-bit→8-bit HAL 地址

// 写寄存器
uint8_t buf[2] = {REG_ADDR, VALUE};
HAL_I2C_Master_Transmit(&hi2c1, DEV_ADDR, buf, 2, 100);

// 读寄存器
uint8_t reg = REG_ADDR, data;
HAL_I2C_Master_Transmit(&hi2c1, DEV_ADDR, &reg, 1, 100);
HAL_I2C_Master_Receive(&hi2c1, DEV_ADDR, &data, 1, 100);

// 读多个寄存器
HAL_I2C_Mem_Read(&hi2c1, DEV_ADDR, REG_ADDR, I2C_MEMADD_SIZE_8BIT, rx_data, len, 100);
```

## 硬件 I2C 卡死排查

症状：`HAL_I2C_Master_Transmit` 永远不返回或 return HAL_TIMEOUT。

```c
if (HAL_I2C_IsDeviceReady(&hi2c1, DEV_ADDR, 1, 100) != HAL_OK) {
    // 设备无响应→扫描总线
    for (uint8_t addr = 1; addr < 128; addr++) {
        if (HAL_I2C_IsDeviceReady(&hi2c1, addr << 1, 1, 10) == HAL_OK) {
            printf("Found device at 0x%02X\n", addr);
        }
    }
    // 软件复位 I2C
    hi2c1.Instance->CR1 |= I2C_CR1_SWRST;
    hi2c1.Instance->CR1 &= ~I2C_CR1_SWRST;
}
```

## 软件模拟 I2C（Plan B）

当硬件 I2C 不可用时：

```c
#define I2C_SCL_H  GPIOB->BSRR = (1 << 6)
#define I2C_SCL_L  GPIOB->BRR  = (1 << 6)
#define I2C_SDA_H  GPIOB->BSRR = (1 << 7)
#define I2C_SDA_L  GPIOB->BRR  = (1 << 7)
#define I2C_SDA_IN  (GPIOB->IDR & (1 << 7))

void i2c_delay(void) { for (int i=0; i<10; i++) __NOP(); }

static void i2c_start(void) {
    I2C_SDA_H; I2C_SCL_H; i2c_delay();
    I2C_SDA_L; i2c_delay();
    I2C_SCL_L;
}
// ... stop, write_byte, read_byte 同理
```

软件 I2C 优点：不依赖硬件模块，任何引脚都能用。缺点：占 CPU。

## 多设备共享总线

```
3.3V
  ├── 4.7kΩ ┬── SDA
  │          ├── MPU6050 (0x68)
  │          ├── OLED    (0x3C)
  │          └── AT24C02 (0x50)
  ├── 4.7kΩ ┬── SCL
  │          └── ...
```

每设备地址不同→共用一组上拉→错开地址即可。

## 常见坑点
- STM32F1 I2C 在 400kHz 不稳定→降到 100kHz
- SDA/SCL 没接上拉电阻→模块自带则不用再加
- I2C1 默认引脚 PB6/PB7 可重映射到 PB8/PB9（避开冲突）
- 设备返回 NACK→寄存器写错或地址不对

## 相关笔记
- [[通信接口选型]]
- [[MPU6050 姿态传感器]]
- [[OLED 显示屏（SSD1306）]]
