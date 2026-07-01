---
level: 入门
tags: [MATLAB, 编程, 数学建模]
---

# MATLAB 学习笔记

## 核心要点

MATLAB（Matrix Laboratory）是数学建模竞赛的传统主力——矩阵操作是内置语法、工具箱覆盖回归/优化/微分方程/PDE、画图一行代码。相比 Python，MATLAB 不需要 `import` 就能做矩阵运算，更适合快速原型。国赛和美赛的官方环境都提供 MATLAB。

## 第一节：MATLAB 跟 Python 有什么区别

| 特性 | MATLAB | Python |
|------|--------|--------|
| 索引起点 | **1**（不是 0！） | 0 |
| 数组定义 | `[1, 2, 3]` 默认是行向量 | list/array 不同 |
| 矩阵乘法 | `A * B` | `A @ B` 或 `np.dot(A, B)` |
| 函数定义 | 独立 `.m` 文件 | 可以内联 `def` |
| 工具箱 | 官方付费工具箱（覆盖极全） | pip 安装第三方库 |
| 分号 | 行尾 `;` 抑制输出（不加就打印） | 不需要 |
| 注释 | `%` | `#` |
| 字符串 | `'单引号'`（R2017a+ 也支持 `"双引号"`） | `'` 或 `"` 均可 |

**索引从 1 开始**——这是 MATLAB 最大的思维切换：

```matlab
a = [10, 20, 30, 40];
a(1)   % 10（不是 20！）
a(4)   % 40
a(0)   % 报错！
```

## 第二节：变量和矩阵

MATLAB 一切皆矩阵——标量是 1×1 的矩阵。

```matlab
% 变量
x = 5;
y = 3.14;
name = '模型A';       % 字符串（单引号）

% 向量和矩阵
v = [1, 2, 3, 4];    % 行向量（1×4）
w = [1; 2; 3; 4];    % 列向量（4×1）
A = [1, 2, 3;        % 矩阵：分号换行
     4, 5, 6;
     7, 8, 9];

% 特殊矩阵
zeros(3, 4)           % 3×4 全零矩阵
ones(2, 3)            % 2×3 全一矩阵
eye(3)                % 3×3 单位阵
linspace(0, 1, 100)   % 0 到 1 均匀取 100 个
```

**分号的作用**：行尾 `;` 抑制输出。不加 `;` → 打印到命令行：

```matlab
x = 5         % 输出：x = 5（不加分号会打印）
x = 5;        % 静默（加了分号，不打印）
```

## 第三节：矩阵运算

```matlab
A = [1, 2; 3, 4];     % 2×2
B = [5, 6; 7, 8];

% 四则运算
C = A + B;            % 矩阵加法
C = A * B;            % 矩阵乘法（不是点乘！）
C = A .* B;           % 逐元素乘法（点乘）

% 常用矩阵操作
A'                     % 转置
inv(A)                 % 逆矩阵
det(A)                 % 行列式
rank(A)                % 秩
[V, D] = eig(A);       % 特征值和特征向量
size(A)                % 返回 [行数, 列数]
length(v)              % 向量长度

% 索引
A(1, 2)                % 第 1 行第 2 列
A(:, 1)                % 第一列（冒号=全取）
A(1, :)                % 第一行
A(1:2, :)              % 前两行

% 逻辑索引
idx = A(:, 1) > 2;     % 第一列大于 2 的行
A(idx, :)              % 只取这些行
```

## 第四节：脚本和函数

### 脚本（.m 文件）

和 Python 的 `.py` 一样——从上到下执行。所有变量留在 workspace。

```matlab
% analysis.m
data = readmatrix('../data_raw/数据.csv');
X = data(:, 1:3);      % 前三列为自变量
y = data(:, 4);        % 第四列为因变量
beta = (X' * X) \ (X' * y);  % OLS 闭式解
```

### 函数（独立 .m 文件）

```matlab
% r2_score.m —— 文件命名必须是函数名！
function r2 = r2_score(y_true, y_pred)
    ss_res = sum((y_true - y_pred).^2);
    ss_tot = sum((y_true - mean(y_true)).^2);
    r2 = 1 - ss_res / ss_tot;
end
```

MATLAB 函数必须放在单独的文件中（文件名 = 函数名）。**一个文件可以包含一个主函数 + 多个局部函数**（R2016b+）。

```matlab
% model_fit.m
function [beta, r2] = model_fit(X, y)
    beta = X \ y;                % 主函数
    r2 = compute_r2(X, y, beta);
end

function r2 = compute_r2(X, y, beta)  % 局部函数（只在 model_fit 内可见）
    y_pred = X * beta;
    ss_res = sum((y - y_pred).^2);
    ss_tot = sum((y - mean(y)).^2);
    r2 = 1 - ss_res / ss_tot;
end
```

**匿名函数**（单行，不需要单独文件）：

```matlab
f = @(x) x.^2 + 3*x - 4;
y = f(2);   % 6

% 竞赛中最常用——定义要拟合的非线性模型
model_func = @(beta, x) beta(1) * exp(beta(2) * x);
```

## 第五节：循环和条件

```matlab
% for 循环
for i = 1:10
    fprintf('第 %d 次迭代\n', i);
end

% while 循环
count = 0;
while count < 10
    count = count + 1;
end

% if/elseif/else
score = 0.85;
if score > 0.9
    grade = 'A';
elseif score > 0.8
    grade = 'B';
else
    grade = 'C';
end
```

**MATLAB 的循环慢，尽量向量化**：

```matlab
% ❌ 慢：for 循环
for i = 1:1000
    y(i) = x(i)^2 + 3*x(i);
end

% ✅ 快：向量化（一行搞定）
y = x.^2 + 3*x;
```

## 第六节：数据读写

```matlab
% Excel
data = readmatrix('../data_raw/数据.xlsx');      % 纯数值（推荐）
T = readtable('../data_raw/数据.xlsx');           % 含表头、可混类型
writematrix(result, '../data_out/结果.xlsx');
writetable(T_result, '../data_out/结果表.xlsx');

% CSV
data = readmatrix('../data_raw/数据.csv');

% 检查数据
head(T)            % 前 8 行（table 格式）
size(data)         % [行数, 列数]
summary(T)         % 每列统计摘要
```

> `readmatrix` 比 `xlsread` 快且自动处理表头，R2019a+ 推荐。

## 第七节：画图

```matlab
% 创建 figure
figure('Position', [100, 100, 800, 500]);  % [左, 下, 宽, 高]

% 折线图
plot(x, y, 'o-', 'LineWidth', 1.5);
xlabel('自变量');
ylabel('因变量');
title('模型拟合结果');
legend('数据', '拟合线', 'Location', 'best');
grid on;

% 散点图
scatter(x, y, 20, 'filled');

% 柱状图
bar(x, height);

% 多子图
subplot(2, 2, 1); plot(x1, y1); title('(a)');
subplot(2, 2, 2); scatter(x2, y2); title('(b)');
subplot(2, 2, 3); hist(data, 30); title('(c)');
subplot(2, 2, 4); boxplot(data); title('(d)');

% 保存
saveas(gcf, '../figs/q1_图表名.svg');
print('-dsvg', '-r600', '../figs/q1_图表名');  % 600 dpi SVG

% 中文支持
set(groot, 'DefaultAxesFontName', '宋体');
```

## 第八节：回归分析

### 线性回归（内置）

```matlab
% 方式一：反斜杠运算符（最简单）
beta = X \ y;               % OLS 闭式解
y_pred = X * beta;
r2 = 1 - sum((y - y_pred).^2) / sum((y - mean(y)).^2);

% 方式二：fitlm（含完整统计输出，推荐）
mdl = fitlm(X, y);
disp(mdl)                   % 输出完整统计表
coef = mdl.Coefficients;    % 系数、p 值、置信区间
r2 = mdl.Rsquared.Ordinary;
```

### 正则化（Ridge / Lasso）

```matlab
% Ridge
B_ridge = ridge(y, X, lambda);  % lambda=0=OLS

% Lasso
[B_lasso, FitInfo] = lasso(X, y, 'CV', 5);
% 选最小 MSE 的 λ
idx = FitInfo.IndexMinMSE;
coef = B_lasso(:, idx);

% ElasticNet
[B_en, FitInfo] = lasso(X, y, 'Alpha', 0.5, 'CV', 5);
```

### 非线性回归

```matlab
% 自定义模型函数
model = @(beta, x) beta(1) * exp(beta(2) * x(:, 1)) + beta(3);

% nlinfit 拟合
beta0 = [1, 0.5, 0];       % 初始猜测
[beta, R, J, CovB, MSE] = nlinfit(X, y, model, beta0);

% 或直接用 fitnlm（输出格式类似 fitlm）
mdl_nl = fitnlm(X, y, model, beta0);
```

## 第九节：优化

```matlab
% 线性规划
% min c'x  s.t. Ax <= b, Aeq x = beq, lb <= x <= ub
[x, fval] = linprog(c, A, b, Aeq, beq, lb, ub);

% 非线性最小化
% min f(x)  s.t. ...
[x, fval] = fmincon(@obj_func, x0, A, b, Aeq, beq, lb, ub);

% 全局优化（Global Optimization Toolbox）
[x, fval] = ga(@obj_func, nvars, A, b);                % 遗传算法
[x, fval] = particleswarm(@obj_func, nvars, lb, ub);   % 粒子群
[x, fval] = simulannealbnd(@obj_func, x0, lb, ub);     % 模拟退火

% 最小二乘拟合
beta = lsqcurvefit(@model_func, beta0, xdata, ydata);
```

## 第十节：统计检验

```matlab
% 正态性检验
[h, p] = kstest(residuals);         % Kolmogorov-Smirnov
[h, p] = lillietest(residuals);     % Lilliefors（更常用）

% t 检验
[h, p] = ttest(sample, mu0);        % 单样本
[h, p] = ttest2(group_a, group_b);  % 两独立样本

% F 检验（方差分析）
[p, tbl, stats] = anova1(data, groups);  % 单因素
[p, tbl, stats] = anova2(data);           % 双因素

% 卡方检验
[h, p] = chi2gof(data);

% 自相关 / 异方差
dw = dwtest(mdl);                   % Durbin-Watson（需 fitlm 对象）
```

## 竞赛文件组织

```
xx比赛/
├── data_raw/          ← 原始数据，只读
├── data_out/          ← 输出 xlsx
├── code/
│   ├── q1.m           ← 每个问题一个脚本
│   ├── q2.m
│   ├── utils.m        ← 共用函数
│   └── main.m         ← 运行入口（运行全部问题）
├── figs/              ← 图表
└── thinking/          ← 解题思路
```

MATLAB 项目中，脚本文件 `.m` 直接运行即可，不需要 iPython 环境。

## 常见坑点

| 坑 | 原因 | 解决 |
|----|------|------|
| 索引 0 报错 | MATLAB 索引从 1 开始 | 永远用 1 开始索引 |
| `A * B` 维度不匹配 | 忘了是矩阵乘法 | 逐元素用 `.*` |
| 循环太慢 | MATLAB for 循环开销大 | 向量化：`y = f(x)` 而不是 `for` |
| 函数调用报找不到 | 文件名 ≠ 函数名 | 保持一致，且文件在 path 中 |
| 不加分号输出满屏 | MATLAB 默认打印结果 | 行尾加 `;` |
| `xlsread` 慢且卡 | 旧函数，逐行读 | 用 `readmatrix` / `readtable` |

## 相关笔记

- [[MATLAB 代码速查]] — MATLAB 代码模板，与 Python 对照
- [[Python 学习笔记]] — Python 版本对照
- [[数学建模常用库速查]] — Python 代码速查
