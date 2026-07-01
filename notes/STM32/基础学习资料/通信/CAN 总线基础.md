---
level: 进阶
tags: [STM32, 通信, CAN, 基础]
---

## 核心要点

CAN 总线是汽车和工业控制的标准通信协议——多主架构、差分信号（CANH/CANL）、内置优先级仲裁和错误检测。STM32F103 内置 bxCAN 控制器，外接 CAN 收发器（如 TJA1050）即可通信。最高 1Mbps，帧 ID 越小优先级越高。

## 物理层

| 信号 | 说明 |
|------|------|
| CANH | 差分高 |
| CANL | 差分低 |
| 终端电阻 | 总线两端各 120Ω |

显性（0）：CANH-CANL ≈ 2V；隐性（1）：CANH-CANL ≈ 0V。显性优先——任意节点发显性位，总线即为显性（线与逻辑）。

## 帧格式

### 标准数据帧（11 位 ID）

```
SOF | ID(11) | RTR | IDE | r0 | DLC(4) | Data(0~8字节) | CRC | ACK | EOF
```

- ID：11 位（标准帧）或 29 位（扩展帧）——同时发时 ID 小者胜
- DLC：数据长度（0~8 字节）
- 一帧最多 8 字节数据——大数据需分包

## CubeMX 配置

1. Pinout → CAN1 → Activate
2. 参数：Prescaler、TimeSeg1/TimeSeg2 → 波特率
3. NVIC → CAN1 RX0 interrupt 开启

```c
// 波特率公式（1Mbps 示例）
// APB1=36MHz, Prescaler=9 → CAN时钟=4MHz
// 1Mbps = 4MHz / (1+3+0) → BS1=3, BS2=0, SJW=1
```

## HAL 操作

### 发送

```c
CAN_TxHeaderTypeDef tx_header;
uint32_t tx_mailbox;

tx_header.StdId = 0x123;          // 11位 ID
tx_header.IDE = CAN_ID_STD;       // 标准帧
tx_header.RTR = CAN_RTR_DATA;    // 数据帧
tx_header.DLC = 8;               // 8 字节

uint8_t tx_data[8] = {0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08};

HAL_CAN_AddTxMessage(&hcan, &tx_header, tx_data, &tx_mailbox);
```

### 接收（中断模式）

```c
CAN_RxHeaderTypeDef rx_header;
uint8_t rx_data[8];

void HAL_CAN_RxFifo0MsgPendingCallback(CAN_HandleTypeDef *hcan) {
    HAL_CAN_GetRxMessage(hcan, CAN_RX_FIFO0, &rx_header, rx_data);

    uint16_t id = rx_header.StdId;
    uint8_t  len = rx_header.DLC;
    // 处理 rx_data[0..len-1]
}

// 启动接收
HAL_CAN_ActivateNotification(&hcan, CAN_IT_RX_FIFO0_MSG_PENDING);
```

### 过滤器配置（只接收感兴趣的 ID）

```c
CAN_FilterTypeDef filter;
filter.FilterIdHigh = 0x123 << 5;     // 目标 ID
filter.FilterMaskIdHigh = 0x7FF << 5; // 掩码（全匹配）
filter.FilterFIFOAssignment = CAN_FILTER_FIFO0;
filter.FilterBank = 0;
filter.FilterMode = CAN_FILTERMODE_IDMASK;
filter.FilterScale = CAN_FILTERSCALE_32BIT;
HAL_CAN_ConfigFilter(&hcan, &filter);
```

## 接线

| STM32 | TJA1050 | CAN 总线 |
|-------|---------|----------|
| PA11 (CAN1_RX) | TXD | |
| PA12 (CAN1_TX) | RXD | |
| | CANH | ↔ 总线 CANH |
| | CANL | ↔ 总线 CANL |
| GND | GND | |

**两端必须各一个 120Ω 终端电阻**。

## 常见坑点

| 坑 | 解决 |
|----|------|
| CAN 发送失败一直返回 HAL_ERROR | 检查总线是否接了另一个节点（CAN ACK 需要至少 2 个节点） |
| 终端电阻没接 | 波形反射→通信不稳定→两端各 120Ω |
| 波特率不匹配 | 双方用同一公式算：CANCLK/(Prescaler × (1+BS1+BS2)) |
| 发送邮箱满 | 等待 `HAL_CAN_GetTxMailboxesFreeLevel` 或增大重试 |

## 相关笔记
- [[通信接口选型]]
- [[时钟树配置]]
