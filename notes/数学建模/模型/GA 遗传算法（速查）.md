---
level: 核心
tags: [模型, 优化, 启发式]
---

# 遗传算法（GA）

## 一句话

模拟自然选择——种群通过选择、交叉、变异逐代进化。离散/组合优化首选，天然支持多目标。

## 四步

```
选择（好的多繁殖）→ 交叉（交换基因）→ 变异（随机扰动）→ 重复
```

## 参数

| 参数 | 推荐 |
|------|------|
| 种群 | 50~200 |
| 交叉率 | 0.7~0.9 |
| 变异率 | 0.01~0.1 |

## 适用

TSP、调度、整数规划、多目标优化。连续优化不如 PSO 快。


## Python

```python
from scipy.optimize import differential_evolution

result = differential_evolution(func, bounds)
print(f"最优解: {result.x}, 目标值: {result.fun}")
```

## 坑

- 早熟收敛 → 加大变异率 / 分岛 GA
- 论文说"最优解"→"近优解"

## 详参
[[遗传优化算法]]（算法笔记）
