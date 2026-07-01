---
level: 进阶
tags: [STM32, Flash, 基础]
---

## 核心要点
STM32F103C8T6 的 64KB Flash 除了存代码，剩余空间可作数据存储（EEPROM 替代）。Flash 写入前必须擦除（擦除后全 1），擦写寿命 ≈ 10000 次。1KB（一页）为擦除最小单位。

## Flash 写入流程

```
1. 解锁 Flash (FLASH_KEY1 → KEYR, FLASH_KEY2 → KEYR)
2. 擦除目标页（页擦除 1KB，或全片擦除）
3. 写入（半字 16-bit 为单位）
4. 加锁
```

## HAL 操作

```c
#include "stm32f1xx_hal_flash.h"

#define DATA_ADDR  0x0800FC00   // 最后 1KB 用作数据区

// 擦除一页
FLASH_EraseInitTypeDef erase = {
    .TypeErase = FLASH_TYPEERASE_PAGES,
    .PageAddress = DATA_ADDR,
    .NbPages = 1
};
uint32_t PageError;
HAL_FLASH_Unlock();
HAL_FLASHEx_Erase(&erase, &PageError);

// 写 32 位数据
uint32_t data = 0xABCD1234;
HAL_FLASH_Program(FLASH_TYPEPROGRAM_WORD, DATA_ADDR, data);
HAL_FLASH_Lock();

// 读（直接指针）
uint32_t read_back = *(__IO uint32_t*)DATA_ADDR;
```

## 存储结构设计

```c
// 一个参数页存多个变量
typedef struct {
    uint32_t magic;       // 0xDEADBEEF 表示有效
    uint16_t version;     // 版本号
    int16_t  calib_temp;  // 温度校准值
    float    kp, ki, kd;  // PID 参数
    uint32_t crc;         // CRC 校验
} ParamPage_t;

ParamPage_t params;
// 写入
HAL_FLASH_Program(FLASH_TYPEPROGRAM_WORD, addr, *(uint32_t*)&params);
// 逐个 word 写入整个结构体
```

## Flash 可用的空间

在链接脚本中查找空闲区域，或直接指定末尾几页：

| MCU | Flash 大小 | 建议数据区 | 可用 |
|-----|-----------|-----------|------|
| C8T6 | 64KB | 0x0800FC00 | 1KB |
| Z8T6 | 128KB | 0x0801FC00 | 1KB |
| VET6 | 512KB | 0x0807FC00 | 1KB |

用 `arm-none-eabi-size firmware.elf` 确认代码不占用数据区。

## Flash 模拟 EEPROM

直接操作的缺点：擦写次数有限、擦除时暂停执行。高级方案：
- ST 官方 EEPROM 模拟库（磨损均衡，双页交替）
- 外挂 W25QXX SPI Flash（16MB，便宜）

```c
// W25Q64 取一页
W25QXX_Read(addr, rx_buf, len);
W25QXX_Write(addr, tx_buf, len);  // 内部自动擦+写
```

## 常见坑点
- 没解锁就写→HardFault
- 写数据时中断触发→中断向量表在 Flash→读 Flash 冲突→用 SRAM 向量表
- 擦除粒度是页→修改 1 字节也要擦整页（先读备份→改→擦→写回）
- 写之前没擦→写入值 = 旧值 & 新值（部分位写不进去）

## SPL 对照

```c
#define DATA_ADDR 0x0800FC00

// 解锁
FLASH_Unlock();

// 擦除一页
FLASH_ErasePage(DATA_ADDR);

// 写 16-bit 半字
FLASH_ProgramHalfWord(DATA_ADDR, 0xABCD);

// 写 32-bit（拆成两个半字）
FLASH_ProgramHalfWord(addr,      (uint16_t)(data & 0xFFFF));
FLASH_ProgramHalfWord(addr + 2,  (uint16_t)(data >> 16));

// 加锁
FLASH_Lock();

// 读（直接指针，SPL 与 HAL 相同）
uint32_t read_back = *(__IO uint32_t*)DATA_ADDR;
```

## 相关笔记
- [[启动流程与 HardFault]]
- [[DMA 原理与配置]]
