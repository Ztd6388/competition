---
level: 核心
tags: [算法, 评价模型]
---

## 核心要点
评价模型用于对多个方案/对象进行综合评分排序。数学建模中极高频：国赛几乎每年有至少一问需要综合评价。核心挑战是指标权重的确定。

## 方法速查

| 方法 | 权重来源 | 适用 | 主观性 |
|------|----------|------|--------|
| **TOPSIS** | 客观（数据驱动） | 有多个指标的排序 | 低 |
| **熵权法** | 客观（信息熵） | 指标差异越大权重越大 | 低 |
| **AHP（层次分析）** | 主观（专家打分） | 指标间重要性比较 | 高 |
| **模糊综合评价** | 混合 | 定性指标多时 | 中 |

## TOPSIS（逼近理想解）

核心思想：离正理想解最近且离负理想解最远的方案最优。

```python
import numpy as np

def topsis(matrix, weights):
    # matrix: m 方案 × n 指标
    # 1. 归一化
    norm = matrix / np.sqrt((matrix**2).sum(axis=0))
    # 2. 加权
    weighted = norm * weights
    # 3. 正/负理想解
    ideal_pos = weighted.max(axis=0)
    ideal_neg = weighted.min(axis=0)
    # 4. 欧式距离
    d_pos = np.sqrt(((weighted - ideal_pos)**2).sum(axis=1))
    d_neg = np.sqrt(((weighted - ideal_neg)**2).sum(axis=1))
    # 5. 相对贴近度
    return d_neg / (d_pos + d_neg)  # 越接近 1 越好
```

## 熵权法（EWM）

信息熵越小 → 指标变异越大 → 包含越多的信息 → 权重越大：

```python
from scipy.stats import entropy

def entropy_weight(matrix):
    # 1. 归一化（min-max）
    norm = (matrix - matrix.min(0)) / (matrix.max(0) - matrix.min(0))
    # 2. 归一化到概率分布
    p = norm / norm.sum(0)
    # 3. 计算熵值
    e = -np.sum(p * np.log(p + 1e-10), axis=0) / np.log(len(p))
    # 4. 熵权
    d = 1 - e
    return d / d.sum()
```

## AHP（层次分析法）

1. 构建判断矩阵（1~9 标度）
2. 计算特征向量（最大特征值对应的向量）→ 权重
3. 一致性检验：CR = CI/RI < 0.1 通过

```python
from numpy.linalg import eig

def ahp(matrix):
    n = matrix.shape[0]
    vals, vecs = eig(matrix)
    max_eig = max(vals.real)
    weights = vecs[:, vals.argmax()].real
    weights = weights / weights.sum()  # 归一化
    CI = (max_eig - n) / (n - 1)
    RI = [0, 0, 0.58, 0.90, 1.12, 1.24, 1.32, 1.41, 1.45]  # n=1~9
    CR = CI / RI[n-1]
    return weights, CR
```

## 组合权重（竞赛推荐）
熵权法 + AHP 组合，客观数据 + 专家经验 → 说服力更强。

## 常见坑点
- 未正向化指标（成本型→效益型取倒数或 1−min-max 值）
- AHP 一致性通不过→调判断矩阵
- 只用一种赋权方法→建议至少两种方法做对比

## 相关笔记
- [[线性规划与整数规划]]
