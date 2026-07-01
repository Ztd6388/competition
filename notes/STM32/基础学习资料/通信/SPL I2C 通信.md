---
level: 核心
tags: [STM32, SPL, 通信, I2C]
---

## 核心要点

SPL 的 I2C 是最能体现"比 HAL 更底层"的外设——用事件驱动而非回调，需要逐个 CheckEvent 确认状态。STM32F1 的硬件 I2C 在 SPL 和 HAL 中都有 buggy 问题，软件模拟 I2C 在 SPL 项目中使用更普遍。

## 硬件 I2C 配置

```c
// 1. 时钟：I2C1 在 APB1，GPIOB 在 APB2
RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOB, ENABLE);
RCC_APB1PeriphClockCmd(RCC_APB1Periph_I2C1, ENABLE);

// 2. GPIO 开漏复用（必须开漏 + 外部上拉）
GPIO_InitTypeDef gpio;
gpio.GPIO_Pin   = GPIO_Pin_6 | GPIO_Pin_7;   // PB6=SCL, PB7=SDA
gpio.GPIO_Mode  = GPIO_Mode_AF_OD;
gpio.GPIO_Speed = GPIO_Speed_50MHz;
GPIO_Init(GPIOB, &gpio);

// 3. I2C 配置
I2C_InitTypeDef i2c;
i2c.I2C_Mode              = I2C_Mode_I2C;
i2c.I2C_ClockSpeed        = 100000;             // 100kHz 标准模式（最稳）
i2c.I2C_DutyCycle         = I2C_DutyCycle_2;
i2c.I2C_Ack               = I2C_Ack_Enable;
i2c.I2C_AcknowledgedAddress = I2C_AcknowledgedAddress_7bit;
i2c.I2C_OwnAddress1       = 0x00;               // 主机模式不设本机地址
I2C_Init(I2C1, &i2c);

// 4. 使能
I2C_Cmd(I2C1, ENABLE);
```

## 主机发送（轮询）

```c
// 发 n 字节到设备
void I2C_WriteBytes(I2C_TypeDef* I2Cx, uint8_t dev_addr, uint8_t* data, uint8_t len) {
    // 1. 发起始位
    I2C_GenerateSTART(I2Cx, ENABLE);
    while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_MODE_SELECT));

    // 2. 发设备地址 + W
    I2C_Send7bitAddress(I2Cx, dev_addr, I2C_Direction_Transmitter);
    while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_TRANSMITTER_MODE_SELECTED));

    // 3. 逐字节发送
    for (uint8_t i = 0; i < len; i++) {
        I2C_SendData(I2Cx, data[i]);
        while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_BYTE_TRANSMITTED));
    }

    // 4. 发停止位
    I2C_GenerateSTOP(I2Cx, ENABLE);
}
```

## 主机接收（轮询）

```c
// 从设备寄存器读 n 字节
void I2C_ReadBytes(I2C_TypeDef* I2Cx, uint8_t dev_addr, uint8_t reg,
                   uint8_t* buf, uint8_t len) {
    // 1. 先发寄存器地址
    I2C_GenerateSTART(I2Cx, ENABLE);
    while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_MODE_SELECT));
    I2C_Send7bitAddress(I2Cx, dev_addr, I2C_Direction_Transmitter);
    while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_TRANSMITTER_MODE_SELECTED));
    I2C_SendData(I2Cx, reg);
    while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_BYTE_TRANSMITTED));

    // 2. 重新发起始位→读
    I2C_GenerateSTART(I2Cx, ENABLE);
    while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_MODE_SELECT));
    I2C_Send7bitAddress(I2Cx, dev_addr, I2C_Direction_Receiver);
    while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_RECEIVER_MODE_SELECTED));

    // 3. 逐字节接收
    while (len) {
        if (len == 1) {
            I2C_AcknowledgeConfig(I2Cx, DISABLE);  // 最后字节 NACK
        }
        while (!I2C_CheckEvent(I2Cx, I2C_EVENT_MASTER_BYTE_RECEIVED));
        *buf++ = I2C_ReceiveData(I2Cx);
        len--;
    }

    // 4. 发停止位
    I2C_GenerateSTOP(I2Cx, ENABLE);
    I2C_AcknowledgeConfig(I2Cx, ENABLE);  // 恢复 ACK
}
```

## 硬件 I2C 卡死与恢复

症状：`I2C_CheckEvent` 永不返回（while 死循环），或返回 Timeout。

```c
// 软件复位 I2C
void I2C_SoftwareReset(I2C_TypeDef* I2Cx) {
    I2Cx->CR1 |= I2C_CR1_SWRST;
    for (volatile int i = 0; i < 100; i++);
    I2Cx->CR1 &= ~I2C_CR1_SWRST;
}

// 先确认总线是否正常
void I2C_BusCheck(void) {
    I2C_Cmd(I2C1, ENABLE);
    I2C_GenerateSTART(I2C1, ENABLE);
    // 如果 SCL/SDA 被从机拉低→START 发不出去→在 CheckEvent 卡住
    // 此时需软件复位
    I2C_SoftwareReset(I2C1);
    I2C_Cmd(I2C1, ENABLE);
}
```

## 软件模拟 I2C（SPL 项目的保底方案）

```c
// 使用任何两个 GPIO 引脚
#define SCL_H()  GPIO_SetBits(GPIOB, GPIO_Pin_6)
#define SCL_L()  GPIO_ResetBits(GPIOB, GPIO_Pin_6)
#define SDA_H()  GPIO_SetBits(GPIOB, GPIO_Pin_7)
#define SDA_L()  GPIO_ResetBits(GPIOB, GPIO_Pin_7)
#define SDA_IN() GPIO_ReadInputDataBit(GPIOB, GPIO_Pin_7)

// SDA 方向切换
#define SDA_OUT() { \
    GPIO_InitTypeDef g; \
    g.GPIO_Pin = GPIO_Pin_7; \
    g.GPIO_Mode = GPIO_Mode_Out_OD; \
    g.GPIO_Speed = GPIO_Speed_50MHz; \
    GPIO_Init(GPIOB, &g); \
}
#define SDA_IN_FLOAT() { \
    GPIO_InitTypeDef g; \
    g.GPIO_Pin = GPIO_Pin_7; \
    g.GPIO_Mode = GPIO_Mode_IN_FLOATING; \
    GPIO_Init(GPIOB, &g); \
}

void i2c_delay(void) {
    for (volatile int i = 0; i < 10; i++) __NOP();
}

void SoftI2C_Start(void) {
    SDA_H(); i2c_delay();
    SCL_H(); i2c_delay();
    SDA_L(); i2c_delay();
    SCL_L();
}

void SoftI2C_Stop(void) {
    SDA_L(); i2c_delay();
    SCL_H(); i2c_delay();
    SDA_H(); i2c_delay();
}

uint8_t SoftI2C_WriteByte(uint8_t data) {
    for (uint8_t i = 0; i < 8; i++) {
        if (data & 0x80) SDA_H(); else SDA_L();
        data <<= 1;
        SCL_H(); i2c_delay();
        SCL_L(); i2c_delay();
    }
    // 读 ACK
    SDA_IN_FLOAT();
    SCL_H(); i2c_delay();
    uint8_t ack = (SDA_IN() == Bit_RESET);
    SCL_L();
    SDA_OUT();
    return ack;
}
```

## 常见坑点

- **I2C 事件检查顺序严格**：START→ADDR→TXE/RXNE→STOP，跳步就卡死
- **STM32F1 I2C 400kHz 模式**：SPL 和 HAL 一样不稳定，建议用 100kHz
- **CheckEvent 不返回**：总线被从机拉死→软件复位 I2C 或切换软件模拟
- **地址不要左移**：`I2C_Send7bitAddress` 内部已处理移位，直接传入 7-bit 地址即可
- **SDA/SCL 必须开漏 + 外部上拉**：忘了接 4.7kΩ 上拉→通信失败

## 相关笔记

- [[I2C 实战：多设备与故障排查]] — HAL 版本对比
- [[SPI 实战：多设备与 DMA 高速传输]] — SPI 对比
- [[SPL GPIO 配置与使用]] — GPIO 开漏配置
