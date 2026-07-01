---
level: 核心
tags: [模型, 评价, 排序]
---

# TOPSIS 法

## 一句话

计算每个方案到正理想解（各项最优）和负理想解的欧氏距离——离最优最近且离最差最远的方案是第一。

## 适用

- 多方案排序（如 10 个城市选最优）
- 指标已量化，只需排名
- 常与熵权法/AHP 组合

## 四步

1. **正向化**：所有指标统一为"越大越好"
2. **标准化**：消除量纲 → Min-Max 归一化
3. **算距离**：

$$D_i^+ = \sqrt{\sum w_j (z_{ij} - z_j^+)^2}, \quad D_i^- = \sqrt{\sum w_j (z_{ij} - z_j^-)^2}$$

4. **相对贴近度**：$C_i = D_i^- / (D_i^+ + D_i^-)$ → 降序排列

## 指标正向化

| 原始类型 | 正向化 |
|----------|--------|
| 效益型（越大越好） | $x' = x$ |
| 成本型（越小越好） | $x' = P_{max} - x$ |
| 适中型（越接近 $x_0$ 越好） | $x' = P_{max} - |x - x_0|$ |

## Python

```python
import numpy as np

def topsis(data, weights):
    z = data / np.sqrt((data**2).sum(axis=0))
    z_weighted = z * weights
    z_max, z_min = z_weighted.max(axis=0), z_weighted.min(axis=0)
    d_pos = np.sqrt(((z_weighted - z_max)**2).sum(axis=1))
    d_neg = np.sqrt(((z_weighted - z_min)**2).sum(axis=1))
    c = d_neg / (d_pos + d_neg)
    return c, np.argsort(c)[::-1]
```

## 坑

- 忘做正向化 → 成本指标倒排
- 权重对结果敏感 → 配合灵敏度分析

## 详参
[[TOPSIS 与熵权法]]（算法笔记）
