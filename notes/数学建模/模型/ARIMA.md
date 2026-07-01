---
level: 核心
tags: [模型, 时间序列, 预测]
---

# ARIMA / SARIMA

## 一句话

差分使时序平稳 + 自回归捕捉依赖 + 移动平均消除噪声 = 最通用的单变量时序预测模型。


## 适用

- 时序数据，单变量预测
- 数据季节性明显（SARIMA）
- 数据量 ≥ 30 个时间点

## 参数含义

$ARIMA(p, d, q)$ ——
- $p$：自回归阶数（用过去几期预测当期）
- $d$：差分次数（不平整需要差分几次才平稳）
- $q$：移动平均阶数（过去几期的预测误差反馈回来）

$SARIMA(p,d,q)(P,D,Q,s)$ —— 加上海季节参数，$s$=季节周期（如月数据 s=12）。

## 建模流程

```
1. ADF 检验 → 不平稳则差分
2. ACF/PACF 图 → 初步定 p, q
3. 网格搜索 AIC/BIC → 最优参数
4. 残差白噪声检验
5. 滚动预测验证
```

## 定阶规则

| ACF | PACF | 推断 |
|-----|------|------|
| 拖尾 | 截尾 | AR(p) |
| 截尾 | 拖尾 | MA(q) |
| 都拖尾 | — | ARMA(p,q) |

## Python

```python
from statsmodels.tsa.arima.model import ARIMA
from pmdarima import auto_arima

model = auto_arima(data, seasonal=True, m=12, trace=True)
# 或手动
model = ARIMA(data, order=(p, d, q)).fit()
forecast = model.forecast(steps=10)
```

## 坑

- 不做平稳性检验直接跑 → 模型无效
- 时序 CV 不能 shuffle → 用 TimeSeriesSplit
- 外推不应超过数据长度的 10%

## 详参
[[时间序列模型]]（算法笔记）
