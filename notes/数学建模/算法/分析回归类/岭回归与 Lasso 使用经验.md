---
level: 核心
tags: [算法, 回归分析, 正则化]
---

## 核心要点

岭回归（L2）和 Lasso（L1）在线性回归上增加正则化项，解决多重共线性和小样本过拟合问题。Ridge 压缩系数但不归零（保留全部变量），Lasso 可将不重要系数精确压缩到 0（内置特征选择）。竞赛实战验证：小样本+高共线性场景下 Ridge 跨月泛化最稳健。

## Ridge vs Lasso 对比

| | Ridge (L2) | Lasso (L1) |
|------|-----------|-----------|
| 惩罚项 | $\lambda\sum\beta_j^2$ | $\lambda\sum\|\beta_j\|$ |
| 系数行为 | 压缩但不归零 | 可精确归零（稀疏解） |
| 适用场景 | 所有变量都有用但共线 | 需要自动特征选择 |
| 共线性 | ✅ 天然抗共线 | ⚠️ 从共线变量中随机选一个 |
| 计算速度 | 有闭式解 | 需迭代（坐标下降） |
| 竞赛推荐 | **首选** | 想降维时试 |

目标函数：

$$
\hat{\beta}_{Ridge} = \arg\min_\beta \left\{ \sum_{i=1}^n (y_i - X_i\beta)^2 + \lambda\sum_{j=1}^p \beta_j^2 \right\}
$$

$$
\hat{\beta}_{Lasso} = \arg\min_\beta \left\{ \sum_{i=1}^n (y_i - X_i\beta)^2 + \lambda\sum_{j=1}^p |\beta_j| \right\}
$$

## 竞赛选择决策

```
你是要保留全部特征的解释性，还是想自动剔除不重要变量？
  ├── 保留全部 → Ridge（最稳）
  │     └── 共线性严重？→ 必须 Ridge，VIF>10 时 OLS 彻底失效
  ├── 自动剔除 → Lasso
  └── 两者都要 → ElasticNet（α 混合 L1/L2 比例）
```

## Python 实现

```python
import numpy as np
from sklearn.linear_model import Ridge, Lasso, ElasticNet, RidgeCV, LassoCV
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import cross_val_score, GroupKFold

# —— 必须先标准化！正则化对尺度敏感 ——
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

# —— RidgeCV：自动选最优 α ——
ridge = RidgeCV(alphas=np.logspace(-2, 3, 20), cv=5)
ridge.fit(X_scaled, y)
print(f"最优 α = {ridge.alpha_:.4f}")
print(f"R² = {ridge.score(X_scaled, y):.4f}")

# —— LassoCV ——
lasso = LassoCV(alphas=np.logspace(-3, 1, 20), cv=5, max_iter=5000)
lasso.fit(X_scaled, y)
n_nonzero = (lasso.coef_ != 0).sum()
print(f"最优 α = {lasso.alpha_:.4f}, 非零系数 {n_nonzero}/{len(lasso.coef_)}")

# —— ElasticNetCV ——
from sklearn.linear_model import ElasticNetCV
en = ElasticNetCV(l1_ratio=[0.1, 0.3, 0.5, 0.7, 0.9, 0.95, 1.0],
                   alphas=np.logspace(-2, 2, 10), cv=5)
en.fit(X_scaled, y)
print(f"α={en.alpha_:.4f}, l1_ratio={en.l1_ratio_:.3f}")

# —— 关键：交叉验证务必按分组 ——
groups = df['month'].values  # 时序数据
cv = GroupKFold(n_splits=5)
scores = cross_val_score(ridge, X_scaled, y, cv=cv, groups=groups, scoring='r2')
print(f"GroupKFold CV R² = {scores.mean():.4f} ± {scores.std():.4f}")
```

## 正则化路径图（论文必备）

```python
import matplotlib.pyplot as plt

alphas = np.logspace(-2, 3, 50)
coefs_ridge, coefs_lasso = [], []

for a in alphas:
    ridge = Ridge(alpha=a).fit(X_scaled, y)
    lasso = Lasso(alpha=a, max_iter=5000).fit(X_scaled, y)
    coefs_ridge.append(ridge.coef_)
    coefs_lasso.append(lasso.coef_)

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12, 5))
ax1.plot(alphas, coefs_ridge)
ax1.set(xscale='log', xlabel='α', ylabel='系数值', title='Ridge 正则化路径')
ax2.plot(alphas, coefs_lasso)
ax2.set(xscale='log', xlabel='α', ylabel='系数值', title='Lasso 正则化路径')
plt.tight_layout()
```

**论文解读**：Lasso 路径图中先归零的变量最不重要，最后归零的最重要——这是天然的特征重要性排序。

## 亚太杯实战验证

> 来源：[[Ridge 跨月稳健性]]

| 模型 | 随机 CV | LOMO | 跨月泛化 |
|------|---------|------|----------|
| Ridge(α=1) | 0.132 | 0.106 | ✅ 稳定 |
| ElasticNetCV | — | 0.074 | ⚠️ 退化为纯 Lasso |
| OLS | 无法运行 | — | ❌ VIF>21000 不可逆 |

核心结论：数据 ~3000 行、VIF>21000 时，Ridge 是唯一正 R² 的模型。ElasticNetCV 自动选了 `l1_ratio=1.0`（退化为纯 Lasso），效果反而不如 Ridge——说明 L1 的稀疏化剃掉的"互补信息"大于它消除噪声的收益。

## 常见坑点

| 坑 | 正确做法 |
|----|----------|
| 不标准化就正则化 | Ridge/Lasso 对尺度敏感，必须 `StandardScaler` 先 |
| α 凭感觉设 | 用 `RidgeCV` / `LassoCV` 交叉验证自动选 |
| Lasso 在小 n 下选出的变量不稳定 | 用 Bootstrap 统计每个变量被选中的频率 |
| α 搜索范围太小 | `np.logspace(-3, 3, 50)` 覆盖 0.001~1000 |
| ElasticNet 默认 l1_ratio=0.5 | 加 `l1_ratio=[0.1, 0.5, 0.9, 0.99, 1.0]` 扫一遍 |

## 相关笔记
- [[多元线性回归]]
- [[Ridge 跨月稳健性]]
- [[交叉验证策略选择]]
