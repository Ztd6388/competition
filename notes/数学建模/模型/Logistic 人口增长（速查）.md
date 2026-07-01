---
level: 核心
tags: [模型, 微分方程, 动力学]
---

# 人口增长模型

## 一句话

种群增长率依赖于当前规模。三模型递进：Malthus（无限指数）→ Logistic（环境容量 K 封顶）→ Leslie（年龄结构矩阵）。


## 适用

- 人口/城市规模/资源消耗预测
- 数据有明显 S 型增长趋势
- 需要上界（环境容量 K）的预测

## Logistic（竞赛最常用）

$$\frac{dN}{dt} = rN\left(1 - \frac{N}{K}\right), \quad N(t) = \frac{K}{1 + (\frac{K}{N_0} - 1)e^{-rt}}$$

- 拐点 $N=K/2$ 增长最快
- 3 个参数，上界有物理意义

## Python

```python
from scipy.optimize import curve_fit

def logistic(t, r, K, N0):
    return K / (1 + (K/N0 - 1) * np.exp(-r*t))

popt, _ = curve_fit(logistic, t, N, p0=[0.3, N.max()*1.2, N[0]])
```

## 坑

- 数据没到拐点拟合 Logistic → K 不可靠
- Malthus 长期外推 → 荒谬

## 详参
[[人口增长模型]]（算法笔记）
