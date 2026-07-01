---
level: 速查
tags: [Python, 建模, 代码库]
---

# Python 建模代码库

竞赛中最常用的 12 个模型的完整 Python 实现。每个都可直接复制使用。导入约定：

```python
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import cross_val_score, KFold, GroupKFold
from sklearn.linear_model import LinearRegression, Ridge, Lasso
from sklearn.preprocessing import StandardScaler, MinMaxScaler
from sklearn.metrics import r2_score, mean_squared_error
import statsmodels.api as sm
from scipy import stats, optimize
```

## 1. TOPSIS + 熵权法

```python
def topsis(matrix, weights):
    """TOPSIS 逼近理想解排序 matrix: m方案 × n指标"""
    norm = matrix / np.sqrt((matrix**2).sum(axis=0))
    weighted = norm * weights
    ideal_pos = weighted.max(axis=0)
    ideal_neg = weighted.min(axis=0)
    d_pos = np.sqrt(((weighted - ideal_pos)**2).sum(axis=1))
    d_neg = np.sqrt(((weighted - ideal_neg)**2).sum(axis=1))
    return d_neg / (d_pos + d_neg)

def entropy_weight(matrix):
    """熵权法——指标差异越大权重越大"""
    norm = (matrix - matrix.min(0)) / (matrix.max(0) - matrix.min(0))
    p = norm / norm.sum(0)
    e = -np.sum(p * np.log(p + 1e-10), axis=0) / np.log(len(p))
    d = 1 - e
    return d / d.sum()

# 使用
weights = entropy_weight(data_matrix)
scores = topsis(data_matrix, weights)
rank = np.argsort(scores)[::-1] + 1
```

## 2. AHP 层次分析法

```python
def ahp(judge_matrix):
    """输入 n×n 判断矩阵，返回 权重, CI, CR"""
    n = judge_matrix.shape[0]
    eigvals, eigvecs = np.linalg.eig(judge_matrix)
    max_idx = np.argmax(eigvals.real)
    lambda_max = eigvals[max_idx].real
    weights = eigvecs[:, max_idx].real
    weights = weights / weights.sum()

    RI = {1:0, 2:0, 3:0.58, 4:0.90, 5:1.12, 6:1.24, 7:1.32, 8:1.41, 9:1.45, 10:1.49}
    CI = (lambda_max - n) / (n - 1)
    CR = CI / RI.get(n, 1.49) if n > 2 else 0.0
    return weights, CI, CR

# 组合赋权
W_comb = 0.5 * W_ahp + 0.5 * W_entropy
```

## 3. 灰色关联分析 GRA

```python
def grey_relational(data, weights=None, rho=0.5, indicator_type=None):
    """
    data: (n方案, m指标) indicator_type: ['benefit'/'cost'/'target', ...]
    """
    n, m = data.shape
    if weights is None: weights = np.ones(m) / m
    if indicator_type is None: indicator_type = ['benefit'] * m

    X = np.zeros_like(data, dtype=float)
    for j in range(m):
        col = data[:, j]
        mn, mx = col.min(), col.max()
        if indicator_type[j] == 'cost':
            X[:, j] = (mx - col) / (mx - mn)
        else:
            X[:, j] = (col - mn) / (mx - mn)

    ref = np.ones(m)
    delta = np.abs(ref - X)
    d_min, d_max = delta.min(), delta.max()
    xi = (d_min + rho * d_max) / (delta + rho * d_max)
    r = xi @ weights
    return r, xi
```

## 4. GM(1,1) 灰色预测

```python
def gm11(x0):
    """灰色预测 GM(1,1)——只需 4 个数据点"""
    x1 = np.cumsum(x0)
    z1 = 0.5 * (x1[1:] + x1[:-1])
    B = np.column_stack([-z1, np.ones_like(z1)])
    Y = x0[1:]
    u = np.linalg.lstsq(B, Y, rcond=None)[0]
    a, b = u[0], u[1]
    x1_hat = (x0[0] - b/a) * np.exp(-a * np.arange(len(x0))) + b/a
    x0_hat = np.diff(x1_hat, prepend=x1_hat[0])
    return x0_hat, a, b

# 精度检验
def gm11_precision(x0, x0_hat):
    e = x0 - x0_hat            # 残差
    C = np.std(e) / np.std(x0) # 后验差比（<0.35 优, <0.5 合格）
    p = (np.abs(e - e.mean()) < 0.6745 * np.std(x0)).mean() # 小误差概率
    return C, p
```

## 5. ARIMA 时间序列

```python
from statsmodels.tsa.arima.model import ARIMA
from statsmodels.tsa.stattools import adfuller

# 1. 平稳性检验
p_adf = adfuller(data)[1]           # p<0.05→平稳

# 2. 差分
data_diff = np.diff(data, n=d)       # d 阶差分

# 3. 拟合
model = ARIMA(data, order=(p, d, q))
fitted = model.fit()
print(fitted.summary())

# 4. 预测
forecast = fitted.forecast(steps=10)

# 5. 自动定阶
from pmdarima import auto_arima
auto = auto_arima(data, seasonal=False, trace=False)
print(auto.order)  # (p, d, q)
```

## 6. 蒙特卡洛模拟

```python
# 参数不确定性传播
a = np.random.normal(2, 0.3, 10000)
b = np.random.uniform(0.8, 1.2, 10000)
Y = a * np.exp(b * X)
ci = np.percentile(Y, [2.5, 97.5])  # 95% 置信区间

# Bootstrap 置信区间
def bootstrap_ci(data, func=np.mean, n_boot=10000, alpha=0.05):
    boots = [func(np.random.choice(data, len(data), replace=True))
             for _ in range(n_boot)]
    return np.percentile(boots, [100*alpha/2, 100*(1-alpha/2)])
```

## 7. PCA 主成分分析

```python
from sklearn.decomposition import PCA

X_scaled = StandardScaler().fit_transform(X)

pca = PCA()
Z = pca.fit_transform(X_scaled)

# 方差解释率
exp = pca.explained_variance_ratio_
cum = np.cumsum(exp)

# 选 k
k = np.argmax(cum >= 0.85) + 1   # 累积 85%
k_kaiser = (pca.explained_variance_ >= 1).sum()  # Kaiser λ≥1

# 主成分回归
Z_k = PCA(n_components=k).fit_transform(X_scaled)
model = LinearRegression().fit(Z_k, y)
scores = cross_val_score(model, Z_k, y, cv=5, scoring='r2')

# 载荷矩阵
loadings = pd.DataFrame(pca.components_.T, index=feature_names,
                        columns=[f'PC{i+1}' for i in range(k)])
```

## 8. 岭回归 + Lasso

```python
from sklearn.linear_model import RidgeCV, LassoCV, ElasticNetCV

X_scaled = StandardScaler().fit_transform(X)

ridge = RidgeCV(alphas=np.logspace(-2, 3, 20), cv=5).fit(X_scaled, y)
lasso = LassoCV(alphas=np.logspace(-3, 1, 20), cv=5, max_iter=5000).fit(X_scaled, y)
en = ElasticNetCV(l1_ratio=[0.1, 0.5, 0.9, 0.99],
                  alphas=np.logspace(-2, 2, 10), cv=5).fit(X_scaled, y)

# 必须用 GroupKFold 做时序 CV
from sklearn.model_selection import GroupKFold
cv = GroupKFold(n_splits=5)
scores = cross_val_score(ridge, X_scaled, y, groups=months, cv=cv, scoring='r2')
```

## 9. 粒子群算法 PSO

```python
def pso(obj_func, bounds, n_particles=50, max_iter=200, w=0.7, c1=1.5, c2=1.5):
    dim = len(bounds)
    x = np.random.uniform([b[0] for b in bounds], [b[1] for b in bounds],
                          (n_particles, dim))
    v = np.random.uniform(-0.1, 0.1, (n_particles, dim))
    pbest = x.copy()
    pbest_val = np.array([obj_func(xi) for xi in x])
    gbest = pbest[np.argmin(pbest_val)].copy()
    history = [pbest_val.min()]

    for t in range(max_iter):
        r1, r2 = np.random.rand(2, n_particles, dim)
        v = w * v + c1 * r1 * (pbest - x) + c2 * r2 * (gbest - x)
        v = np.clip(v, -1, 1)
        x = np.clip(x + v, [b[0] for b in bounds], [b[1] for b in bounds])

        val = np.array([obj_func(xi) for xi in x])
        improved = val < pbest_val
        pbest[improved], pbest_val[improved] = x[improved], val[improved]

        if val.min() < history[-1]:
            gbest = x[val.argmin()].copy()
        history.append(val.min())

        if t > 30 and abs(history[-1] - history[-10]) < 1e-8:
            break
    return gbest, history[-1], history
```

## 10. 遗传算法 GA

```python
def ga(obj_func, bounds, n_pop=100, max_gen=200, cross_rate=0.8, mut_rate=0.05):
    dim = len(bounds)
    pop = np.random.uniform([b[0] for b in bounds], [b[1] for b in bounds],
                            (n_pop, dim))
    n_elite = max(2, n_pop // 20)
    history = []

    for gen in range(max_gen):
        fitness = np.array([1.0 / (1.0 + obj_func(p)) for p in pop])
        history.append(obj_func(pop[fitness.argmax()]))

        elite_idx = np.argsort(fitness)[-n_elite:]
        new_pop = pop[elite_idx].copy()

        while len(new_pop) < n_pop:
            a, b = np.random.choice(n_pop, 2, p=fitness/fitness.sum())
            p1, p2 = pop[a], pop[b]

            if np.random.rand() < cross_rate:
                eta = 20
                u = np.random.rand(dim)
                beta = np.where(u <= 0.5, (2*u)**(1/(eta+1)),
                                (1/(2*(1-u)))**(1/(eta+1)))
                c1 = 0.5*((1+beta)*p1 + (1-beta)*p2)
                c2 = 0.5*((1-beta)*p1 + (1+beta)*p2)
            else:
                c1, c2 = p1.copy(), p2.copy()

            for c in [c1, c2]:
                mask = np.random.rand(dim) < mut_rate
                c[mask] += np.random.normal(0, 0.1, dim)[mask] * \
                           np.array([b[1]-b[0] for b in bounds])[mask]

            new_pop = np.vstack([new_pop, [c1, c2]])

        pop = np.clip(new_pop[:n_pop], [b[0] for b in bounds], [b[1] for b in bounds])

    best = pop[np.argmin([obj_func(p) for p in pop])]
    return best, obj_func(best), history
```

## 11. 模拟退火 SA

```python
def simulated_annealing(obj_func, bounds, T_start=1000, T_end=0.01,
                        alpha=0.95, max_iter=5000):
    dim = len(bounds)
    x = np.random.uniform([b[0] for b in bounds], [b[1] for b in bounds])
    fx = obj_func(x)
    best_x, best_fx = x.copy(), fx
    T = T_start
    history = [fx]
    step = np.array([(b[1]-b[0])*0.05 for b in bounds])

    for _ in range(max_iter):
        x_new = x + np.random.normal(0, 1, dim) * step
        x_new = np.clip(x_new, [b[0] for b in bounds], [b[1] for b in bounds])
        fx_new = obj_func(x_new)

        if fx_new < fx or np.random.rand() < np.exp(-(fx_new - fx) / T):
            x, fx = x_new, fx_new
            if fx < best_fx:
                best_x, best_fx = x.copy(), fx

        T *= alpha
        history.append(fx)
        if T < T_end: break

    return best_x, best_fx, history

# scipy 内置（更简单）
from scipy.optimize import dual_annealing
result = dual_annealing(obj_func, bounds)
```

## 12. 模型检验四件套

```python
# -- 残差图 --
plt.figure(figsize=(8, 4))
plt.subplot(121); plt.scatter(y_pred, y-y_pred, s=10, alpha=0.5)
plt.axhline(0, color='r', linestyle='--')
plt.xlabel('预测值'); plt.ylabel('残差')
plt.subplot(122); sm.qqplot(y-y_pred, line='s', ax=plt.gca())
plt.tight_layout()

# -- 统计检验 --
from scipy.stats import shapiro
from statsmodels.stats.stattools import durbin_watson
from statsmodels.stats.diagnostic import het_breuschpagan

w_stat, w_p = shapiro(residuals)                           # 正态性
dw = durbin_watson(residuals)                               # 自相关 DW≈2
bp_p = het_breuschpagan(residuals, X_sm)[1]                 # 异方差

print(f"Shapiro-Wilk p={w_p:.3f}, DW={dw:.3f}, Breusch-Pagan p={bp_p:.3f}")

# -- 交叉验证 --
from sklearn.model_selection import cross_val_score, KFold, GroupKFold
cv = KFold(n_splits=5, shuffle=True, random_state=42)
scores = cross_val_score(model, X, y, cv=cv, scoring='r2')
print(f"CV R² = {scores.mean():.4f} ± {scores.std():.4f}")
```

## 13. 画图模板（论文用）

```python
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False

# 折线/散点
fig, ax = plt.subplots(figsize=(8, 5))
ax.plot(x, y, 'o-', label='拟合线')
ax.fill_between(x, y-ci_low, y-ci_high, alpha=0.2, label='95% CI')
ax.set_xlabel('自变量'); ax.set_ylabel('因变量')
ax.set_title('模型拟合结果')
ax.legend(); ax.grid(alpha=0.3)
fig.savefig('../figs/fig.svg', dpi=600)

# 热力图
fig, ax = plt.subplots(figsize=(10, 8))
sns.heatmap(df.corr(), annot=True, fmt='.2f', cmap='RdBu_r',
            center=0, ax=ax)
ax.set_title('相关系数热力图')
```

## 常见坑点速查

| 坑 | 正确做法 |
|----|----------|
| train/test 一起标准化 | `scaler.fit(train); scaler.transform(test)` |
| 时序数据 shuffle CV | 必须 `GroupKFold` 或 `TimeSeriesSplit` |
| pandas 读 excel 报错 | `engine='openpyxl'` |
| 中文乱码 | `plt.rcParams['font.sans-serif'] = ['SimHei']` |
| numpy 伪随机 | `np.random.seed(42)` 或 `rng = np.random.default_rng(42)` |
| 归一化对树模型没用 | 树模型不需要标准化 |

## 相关笔记

- [[Python 学习笔记]] — Python 从零开始
- [[数学建模常用库速查]] — 一行代码模板
- [[MATLAB 建模代码库]] — MATLAB 版本对照
- [[数学建模索引]] — 知识库导航
