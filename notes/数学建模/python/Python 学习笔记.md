---
level: 入门
tags: [Python, 编程, 数学建模]
---

# Python 学习笔记

## 核心要点

Python 是数学建模竞赛的辅助验证语言——numpy 做数值计算、pandas 做数据清洗、matplotlib 画图、sklearn 一条龙建模。主力建模已切换为 MATLAB `.m`，Python 用于数据预处理和算法正确性核对。本篇从零开始，覆盖竞赛中 90% 的 Python 代码需求。有 C 语言基础的话，一小时内能上手写模型。

## 第一节：Python 跟 C 语言有什么区别

| 特性 | C 语言 | Python |
|------|--------|--------|
| 变量 | 先声明类型 `int x;` | 直接赋值 `x = 5`，类型自动推断 |
| 语句结尾 | 必须 `;` | 不需要 `;` |
| 代码块 | `{}` 大括号 | **缩进**（4 空格或 Tab） |
| 数组 | 固定长度、同一类型 | List 可变长、可混类型 |
| 编译 | 编译成 `.exe` 再运行 | 解释执行，写完就跑 |
| 指针 | 核心概念 | 没有指针 |
| 库 | `#include` 头文件 | `import` 模块 |

Python 的缩进是强制的——这决定了哪些代码属于 if/for/函数：

```python
if x > 0:
    print("正数")     # 这行属于 if
    y = x * 2         # 这行也属于 if
print("Done")         # 这行不属于 if——缩进退了
```

## 第二节：变量和基本运算

```python
# 数字
a = 3
b = 3.14
c = 1 + 2j   # 复数

# 字符串
s = "数学建模"

# 布尔
flag = True

# 四则运算
sum_val = a + b
product = a * b
power = 2 ** 10      # 1024（2 的 10 次方）
remainder = 17 % 5    # 2（取余）

# 比较
if a > 0 and b < 5:      # 与
    pass
if a == 0 or flag:       # 或
    pass
```

## 第三节：列表、元组、字典

```python
# 列表——改数据用
data = [1, 2, 3, 4, 5]
data.append(6)           # 加元素
data[0] = 10             # 改元素
first = data[0]          # 10
last = data[-1]          # 倒数第一个 = 6
sliced = data[1:4]       # [2, 3, 4]（索引 1 到 3）

# 列表推导式——循环的精简写法
squares = [x**2 for x in range(10)]  # [0, 1, 4, 9, ..., 81]

# 元组——只读数据
point = (3, 4)
x, y = point             # 拆包：x=3, y=4

# 字典——键值对
params = {'alpha': 1.0, 'l1_ratio': 0.5}
params['alpha'] = 0.5    # 改值
params['max_iter'] = 100 # 加键
```

## 第四节：循环和条件

```python
# for——遍历序列
for i in range(5):       # i = 0, 1, 2, 3, 4
    print(i)

for item in data:        # 直接遍历元素
    print(item)

for i, item in enumerate(data):  # 同时获取索引和元素
    print(f"第 {i} 个 = {item}")

# if/elif/else
score = 0.85
if score > 0.9:
    grade = "A"
elif score > 0.8:
    grade = "B"
else:
    grade = "C"

# while
count = 0
while count < 10:
    count += 1
```

## 第五节：函数

```python
def r_squared(y_true, y_pred):
    """计算 R² 得分"""
    ss_res = ((y_true - y_pred) ** 2).sum()
    ss_tot = ((y_true - y_true.mean()) ** 2).sum()
    return 1 - ss_res / ss_tot

# 调用
r2 = r_squared(y_test, y_pred)

# 默认参数
def fit_model(X, y, alpha=1.0, verbose=False):
    if verbose:
        print(f"用 alpha={alpha} 拟合...")
    # ...
```

## 第六节：numpy——科学计算基石

```python
import numpy as np

# 创建数组
a = np.array([1, 2, 3])
b = np.zeros((3, 4))        # 3×4 全零矩阵
c = np.ones((2, 3))         # 2×3 全一矩阵
d = np.linspace(0, 1, 100)  # 0 到 1 均匀取 100 个点
e = np.arange(10)           # [0, 1, 2, ..., 9]

# 矩阵运算（自动广播）
X = np.array([[1, 2], [3, 4], [5, 6]])  # 3×2
y = np.array([1, 2, 3])                  # (3,)
beta = np.linalg.inv(X.T @ X) @ X.T @ y  # OLS 闭式解

# 索引和切片
row0 = X[0, :]              # 第一行
col1 = X[:, 1]              # 第二列
subset = X[:2, :]           # 前两行

# 常用函数
np.mean(data)               # 均值
np.std(data)                # 标准差
np.median(data)             # 中位数
np.percentile(data, 95)     # 95% 分位数
np.corrcoef(X.T)            # 相关系数矩阵
np.linalg.eig(A)            # 特征值/特征向量
```

**广播机制**：形状不同的数组做运算时，numpy 自动扩展：

```python
# 3×2 矩阵 + 长度为 2 的向量 → 向量自动扩展到每一行
X = np.array([[1, 2], [3, 4], [5, 6]])
X - X.mean(axis=0)   # 每列减自己的均值（标准化）
```

## 第七节：pandas——数据清洗

```python
import pandas as pd

# 读写文件
df = pd.read_excel('../data_raw/数据.xlsx', engine='openpyxl')
df.to_excel('../data_out/结果.xlsx', index=False)

# 看一眼数据
df.head()          # 前 5 行
df.info()          # 列类型 + 缺失统计
df.describe()      # 每列的统计描述

# 选列
df['col_name']                     # 单列（Series）
df[['col1', 'col2']]              # 多列（DataFrame）

# 筛行
df[df['month'] == 6]              # 只留 month=6 的行
df[df['value'] > 10]              # value>10 的行
df[(df['month'] >= 6) & (df['month'] <= 8)]  # 6~8 月的行

# 缺失值
df.isna().sum()                   # 每列缺失数量
df['col'].fillna(df['col'].median(), inplace=True)

# 分组聚合
df.groupby('month')['value'].mean()  # 每月均值

# 排序
df.sort_values('R2', ascending=False)
```

## 第八节：matplotlib——画图

```python
import matplotlib.pyplot as plt

# 中文字体
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False

# 创建画布
fig, ax = plt.subplots(figsize=(8, 5))

# 各种图
ax.plot(x, y, 'o-', label='拟合线')     # 折线/散点连线
ax.scatter(x, y, s=10, alpha=0.5)       # 散点图
ax.bar(x, height)                        # 柱状图
ax.boxplot(data)                         # 箱线图
ax.hist(data, bins=30, alpha=0.7)        # 直方图

# 装饰
ax.set_xlabel('自变量')
ax.set_ylabel('因变量')
ax.set_title('模型拟合结果')
ax.legend()
ax.grid(alpha=0.3)

# 保存
fig.savefig('../figs/q1_图表名.svg', dpi=600, bbox_inches='tight')

# 多子图
fig, axes = plt.subplots(2, 2, figsize=(12, 10))
axes[0, 0].plot(x1, y1)
axes[0, 1].scatter(x2, y2)
axes[1, 0].hist(data)
axes[1, 1].boxplot(groups)
plt.tight_layout()
```

## 第九节：sklearn——建模一条龙

sklearn 所有模型的 API 一致：`fit → predict/transform → score`。

```python
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import train_test_split, cross_val_score
from sklearn.metrics import r2_score, mean_squared_error

# 切分
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2)

# 拟合
model = LinearRegression().fit(X_train, y_train)

# 预测 + 评估
y_pred = model.predict(X_test)
r2 = r2_score(y_test, y_pred)
rmse = np.sqrt(mean_squared_error(y_test, y_pred))

# 交叉验证
scores = cross_val_score(model, X, y, cv=5, scoring='r2')
print(f"CV R² = {scores.mean():.4f} ± {scores.std():.4f}")

# 必须标准化再建模的算法：
from sklearn.preprocessing import StandardScaler
X_scaled = StandardScaler().fit_transform(X)
ridge = Ridge(alpha=1.0).fit(X_scaled, y)
```

## 第十节：代码文件组织

```
xx比赛/
├── data_raw/          ← 原始数据，只读
├── data_out/          ← 输出 xlsx
├── code/
│   ├── q1.ipynb       ← 每个问题一个 Notebook
│   ├── q2.ipynb
│   └── utils.py       ← 共用函数定义
├── figs/              ← 图表
└── thinking/          ← 解题思路
```

使用 Jupyter Notebook（`.ipynb`）而非 `.py` 脚本：可以逐 cell 运行，中间结果可视化。

## 常见坑点

| 坑 | 原因 | 解决 |
|----|------|------|
| 中文字体乱码 | 没设 `font.sans-serif` | 第一步就设 `SimHei` |
| `pd.read_excel` 报错 | 缺 `openpyxl` 引擎 | `pip install openpyxl` |
| train/test 一起标准化 | 数据泄漏 | `scaler.fit(train); scaler.transform(test)` |
| numpy 形状不匹配 | 一维数组 (n,) vs 二维 (n,1) | 用 `.reshape(-1, 1)` 对齐 |
| 修改 df 切片不影响原值 | pandas chain assignment | `df.loc[condition, 'col'] = value` |
| Jupyter kernel 状态脏 | 反复运行 cell，变量残留 | `Kernel → Restart & Clear Output` |

## 安装清单

```bash
pip install numpy pandas matplotlib seaborn scipy
pip install scikit-learn statsmodels openpyxl
pip install jupyter
```

## 相关笔记

- [[数学建模常用库速查]] — 一行代码模板
- [[C语言基础]] — C 语言基础（如果编程零基础，先看这个）
- [[MATLAB 学习笔记]] — MATLAB 版本对照
