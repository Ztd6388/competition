---
level: 核心
tags: [模型, 概率统计]
---

# 中心极限定理

## 一句话

不论原始分布是什么，样本量≥30 时样本均值的分布趋近正态——这是 t 检验和置信区间的理论基石。


## 适用

- 源分布可以是任意形状
- n ≥ 30 近似效果较好
- 假设检验和置信区间的理论前提

## 核心

$$\frac{\bar{X}_n - \mu}{\sigma/\sqrt{n}} \xrightarrow{d} N(0,1)$$

## 三大近似

| 原始分布 | 近似分布 | 条件 |
|----------|----------|------|
| 二项 $B(n,p)$ | 泊松 $P(np)$ | $np<10$ |
| 二项 $B(n,p)$ | 正态 | $np \ge 5,\ nq\ge 5$ |
| 泊松 $P(\lambda)$ | 正态 | $\lambda \ge 10$ |

## Python

```python
means = np.random.exponential(scale=2, size=(10000, 30)).mean(axis=1)
stats.probplot(means, dist='norm', plot=plt)  # 对角线 = 正态
```

## 坑

- 原分布是 Cauchy（无期望值）→ CLT 不适用
- n=5 就用正态近似 → 至少 30

## 详参
[[中心极限定理与近似]]（算法笔记）
