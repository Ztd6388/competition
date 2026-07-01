---
level: 核心
tags: [模型, 回归, 正则化]
---

# 岭回归与 Lasso

## 一句话

在线性回归上加惩罚项——Ridge 压缩系数，Lasso 可把系数压到零（自动选特征）。


## 适用

- 多重共线性（VIF > 10）时 OLS 不可用
- 小样本（n < 5000）+ 多变量回归
- 需要所有变量的解释性（选 Ridge）
- 需要自动特征选择（选 Lasso）

## 对比

| | Ridge (L2) | Lasso (L1) |
|------|-----------|-----------|
| 惩罚 | $\lambda\sum\beta_j^2$ | $\lambda\sum\|\beta_j\|$ |
| 系数 | 压缩不归零 | 可精确归零 |
| 适用 | 全部变量都有用 | 需自动特征选择 |
| 共线性 | ✅ 天然抗 | ⚠️ 随机选一个 |

## 竞赛选择

```
共线性严重 + 小样本 → 首选 Ridge
想自动剔除冗余变量 → 试试 Lasso
两者都要 → ElasticNet
```

## Python

```python
from sklearn.linear_model import RidgeCV, LassoCV

ridge = RidgeCV(alphas=np.logspace(-2, 3, 20)).fit(X_scaled, y)
lasso = LassoCV(alphas=np.logspace(-3, 1, 20), max_iter=5000).fit(X_scaled, y)
```

**必须先 StandardScaler。**

## 实战验证

亚太杯 A 题：VIF>21000，样本 3000 行 → Ridge 唯一正 LOMO R²。ElasticNet 自动退化为纯 Lasso 反而不如 Ridge。

## 坑

- 不标准化就正则化 → α 失控
- α 凭感觉设 → 用 CV 自动选

## 详参
[[岭回归与 Lasso 使用经验]]（算法笔记）
