---
level: 进阶
tags: [STM32, RTC, 基础]
---

## 核心要点
STM32F103 的 RTC（实时时钟）是一个独立的 32 位计数器，由 32.768kHz 外部晶振（LSE）驱动，可保持不间断计时。配套后备寄存器（BKP）断电仍保留数据（VBAT 供电）。用于日历、定时唤醒、掉电计时。

## 关键参数

| 项目 | 值 |
|------|-----|
| 时钟源 | LSE (32.768kHz) / LSI (40kHz) / HSE/128 |
| 预分频 | 异步 7-bit + 同步 15-bit |
| 计数器 | 32-bit，最大 ≈ 136 年 |
| VBAT 供电 | 1.8V~3.6V（纽扣电池） |

## CubeMX 配置

1. Pinout → RCC → LSE: Crystal/Ceramic Resonator
2. Timers → RTC → Activate Clock Source + Activate Calendar
3. 建议同时开启 NVIC → RTC global interrupt（秒中断）

## 日历读写

```c
RTC_TimeTypeDef sTime = {0};
RTC_DateTypeDef sDate = {0};

// 设置
sTime.Hours = 12; sTime.Minutes = 30; sTime.Seconds = 0;
HAL_RTC_SetTime(&hrtc, &sTime, RTC_FORMAT_BIN);
sDate.Year = 25; sDate.Month = 6; sDate.Date = 23;
sDate.WeekDay = RTC_WEEKDAY_MONDAY;
HAL_RTC_SetDate(&hrtc, &sDate, RTC_FORMAT_BIN);

// 读取
HAL_RTC_GetTime(&hrtc, &sTime, RTC_FORMAT_BIN);
HAL_RTC_GetDate(&hrtc, &sDate, RTC_FORMAT_BIN);
printf("%02d:%02d:%02d\n", sTime.Hours, sTime.Minutes, sTime.Seconds);
```

## 后备寄存器（BKP）

```c
HAL_PWR_EnableBkUpAccess();            // 解锁
HAL_RTCEx_BKUPWrite(&hrtc, RTC_BKP_DR1, 0x1234);  // 写
uint32_t val = HAL_RTCEx_BKUPRead(&hrtc, RTC_BKP_DR1); // 读
```

用途：记录系统重启原因、掉电前状态、校准参数。

## 定时唤醒

```c
// 每 5 秒唤醒一次
HAL_RTCEx_SetWakeUpTimer_IT(&hrtc, (5 * 32768) - 1, RTC_WAKEUPCLOCK_RTCCLK_DIV16);

void HAL_RTCEx_WakeUpTimerEventCallback(RTC_HandleTypeDef *hrtc) {
    // 唤醒后执行（如采集一次数据后立即回去睡）
}
```

## 常见坑点
- 上电后等 LSE 稳定→ `RTC_WaitForSynchro()` 卡死→ LSE 没起振
- 读时间顺序要对→先 GetTime 再 GetDate（Date 锁在 Time 读取瞬间）
- 32.768kHz 晶振精度 ±20ppm → 每月偏差 ≈ 1 分钟→ 高精度需求外挂 DS3231
- VBAT 无电→每次上电 RTC 清零
- 后备寄存器写之前必须 `PWR_BackupAccessCmd(ENABLE)`

## SPL 对照

```c
// 后备寄存器（BKP）
PWR_BackupAccessCmd(ENABLE);
BKP_WriteBackupRegister(BKP_DR1, 0x1234);
uint16_t val = BKP_ReadBackupRegister(BKP_DR1);

// RTC 中断
RTC_WaitForSynchro();
RTC_ITConfig(RTC_IT_SEC, ENABLE);

void RTC_IRQHandler(void) {
    if (RTC_GetITStatus(RTC_IT_SEC)) {
        RTC_ClearITPendingBit(RTC_IT_SEC);
        // 每秒触发
    }
}
```

## 相关笔记
- [[时钟树配置]]
- [[低功耗模式]]
