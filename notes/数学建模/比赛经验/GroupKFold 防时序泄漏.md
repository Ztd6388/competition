---
level: 核心
tags: [比赛经验, 交叉验证, 时序]
source: "2026_06_12亚太杯 APMCM-A"
---

# GroupKFold 防时序泄漏

## 教训来源
亚太杯 A 题水质预测。原始代码用 `KFold(shuffle=True)` 做交叉验证，Ridge CV R²=0.132。改用 `GroupKFold(groups=source_month)` 后，CV R² 降到 0.026——**同一月的数据被随机分到了训练和验证，造成数据泄漏**。

## 什么时候必须用 GroupKFold
数据中有隐式分组结构（月/站点/批次/患者ID），随机 K-Fold 会把同一组的数据拆分到训练和验证中→数据泄漏→CV 分数虚假偏高。

```python
from sklearn.model_selection import GroupKFold, cross_val_score

# ❌ 错误：时序数据用普通 KFold
cv = KFold(n_splits=5, shuffle=True)
scores = cross_val_score(model, X, y, cv=cv)

# ✅ 正确：按月份分组
cv = GroupKFold(n_splits=5)
scores = cross_val_score(model, X, y, cv=cv, groups=df['month'])
```

## 验证策略选择

| 验证方法 | 适用场景 | 本质 |
|----------|----------|------|
| KFold(shuffle=True) | 独立同分布数据 | 随机评估 |
| GroupKFold(按月) | 有时序/分组结构 | **跨月泛化** |
| LOMO（留一月出） | 时间序列严格验证 | 逐月外推 |

## 双重验证策略
GroupKFold CV 和 LOMO 目标一致（都评估跨月泛化），但机制不同。两者数值接近且方向一致→高度可信。

> 亚太杯中 Ridge CV(GroupKFold)=0.132，LOMO=0.106，差距仅 0.026——两个独立方法给出了一致结论。

## 核心教训
**时序数据的 CV 不能 shuffle。** 永远先检查数据有没有分组结构。有分组用 GroupKFold，有时序用 TimeSeriesSplit。

## 相关笔记
- [[交叉验证策略选择]]
- [[时间序列模型]]
