---
level: 速查
tags: [MATLAB, 速查, 数学建模]
---

# MATLAB 代码速查

与 [[数学建模常用库速查]] 对应，覆盖竞赛 90% 的 MATLAB 代码需求。

## 数据读写

```matlab
% Excel
data = readmatrix('../data_raw/数据.xlsx');       % 纯数值
T = readtable('../data_raw/数据.xlsx');            % 含表头
writematrix(result, '../data_out/结果.xlsx');
writetable(T, '../data_out/结果.xlsx');

% CSV
data = readmatrix('../data_raw/数据.csv');
```

## 回归

```matlab
% 线性回归（反斜杠——最快）
beta = X \ y;
y_pred = X * beta;
r2 = 1 - sum((y - y_pred).^2) / sum((y - mean(y)).^2);

% 完整统计输出（fitlm）
mdl = fitlm(X, y);
disp(mdl)                          % 系数、p 值、R²、F 检验
coef = mdl.Coefficients.Estimate;
p_vals = mdl.Coefficients.pValue;

% 正则化
B_ridge = ridge(y, X, lambda);    % Ridge
[B_lasso, FitInfo] = lasso(X, y, 'CV', 5);  % Lasso（自动选 λ）

% 非线性拟合
model = @(b, x) b(1) * exp(b(2) * x);
beta = nlinfit(X, y, model, beta0);
mdl_nl = fitnlm(X, y, model, beta0);  % 带统计输出
```

## 交叉验证

```matlab
% K-Fold 交叉验证
cv = cvpartition(n, 'KFold', 5);
r2_vals = zeros(cv.NumTestSets, 1);
for i = 1:cv.NumTestSets
    idx_train = training(cv, i);
    idx_test = test(cv, i);
    beta = X(idx_train, :) \ y(idx_train);
    y_pred = X(idx_test, :) * beta;
    r2_vals(i) = 1 - sum((y(idx_test) - y_pred).^2) ...
                    / sum((y(idx_test) - mean(y(idx_test))).^2);
end
fprintf('CV R² = %.4f ± %.4f\n', mean(r2_vals), std(r2_vals));

% 留一法
cv = cvpartition(n, 'LeaveOut');
```

## 模型检验图表

```matlab
% 残差图
figure;
scatter(y_pred, y_test - y_pred, 20, 'filled');
hold on;
yline(0, 'r--');
xlabel('预测值'); ylabel('残差');
title('残差 vs 预测值');

% QQ 图
figure;
qqplot(residuals);
title('残差 QQ 图');

% 残差直方图
figure;
histogram(residuals, 30, 'Normalization', 'pdf', 'FaceAlpha', 0.7);
hold on;
x_fit = linspace(min(residuals), max(residuals), 100);
plot(x_fit, normpdf(x_fit, mean(residuals), std(residuals)), 'r-', 'LineWidth', 1.5);
title('残差分布直方图');
```

## 统计检验

```matlab
% 正态性
[h, p] = lillietest(residuals);
fprintf('正态性检验 p = %.4f\n', p);

% 自相关
dw = dwtest(mdl);   % Durbin-Watson（模型为 fitlm 对象）

% t 检验
[h, p] = ttest(sample, mu0);
[h, p] = ttest2(group_a, group_b);

% 卡方检验
[chi2, p] = chi2gof(data);

% 平稳性（时序）
[h, p] = adftest(data);
```

## 时间序列

```matlab
% ARIMA 模型
mdl_arima = arima(p, d, q);               % ARIMA(p,d,q)
est_mdl = estimate(mdl_arima, data);
[forecast, ~, ci] = forecast(est_mdl, 10, 'Y0', data);

% 自动 ARIMA（Econometrics Toolbox）
% 需手动在 for 循环里遍历 p,d,q + 比较 AIC/BIC
```

## 优化

```matlab
% 线性规划
[x, fval] = linprog(c, A, b, Aeq, beq, lb, ub);

% 非线性最小二乘
beta = lsqcurvefit(@model_func, beta0, xdata, ydata, lb, ub);

% 启发式算法
[x, fval] = ga(@obj_func, nvars, A, b);                % 遗传算法
[x, fval] = particleswarm(@obj_func, nvars, lb, ub);   % 粒子群
[x, fval] = simulannealbnd(@obj_func, x0, lb, ub);     % 模拟退火
```

## 画图模板

```matlab
% 基础设置
set(groot, 'DefaultAxesFontName', '宋体');
set(groot, 'DefaultTextFontName', '宋体');

% 折线图 / 散点图
figure('Position', [100, 100, 800, 500]);
plot(x, y, 'o-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('X 轴标签'); ylabel('Y 轴标签');
title('图表标题'); legend('数据', 'Location', 'best');
grid on;

% 柱状图
bar(categories, values); xticklabels(cat_names);

% 热力图
heatmap(corr_mat);    % 自动显示数值

% 箱线图
boxplot(data, groups);

% 多子图
subplot(2, 2, 1); plot(x1, y1); title('(a)');
subplot(2, 2, 2); scatter(x2, y2); title('(b)');
subplot(2, 2, 3); histogram(data); title('(c)');
subplot(2, 2, 4); boxplot(data); title('(d)');

% 保存
print('-dsvg', '-r600', '../figs/q1_图表名');
```

## Python ↔ MATLAB 对照

| 操作 | Python | MATLAB |
|------|--------|--------|
| 数据读取 | `pd.read_excel(...)` | `readmatrix(...)` / `readtable(...)` |
| 矩阵乘法 | `A @ B` | `A * B` |
| 逐元素乘 | `A * B` | `A .* B` |
| 解线性方程组 | `np.linalg.solve(A, b)` | `A \ b` |
| 最小二乘 | `np.linalg.lstsq(X, y)` | `X \ y` |
| 线性回归 | `LinearRegression().fit(X, y)` | `fitlm(X, y)` |
| Ridge | `Ridge(alpha=1).fit(X, y)` | `ridge(y, X, 1)` |
| Lasso | `LassoCV().fit(X, y)` | `lasso(X, y, 'CV', 5)` |
| CV R² | `cross_val_score(model, X, y, cv=5)` | `cvpartition` + 手动循环 |
| 正态检验 | `stats.shapiro(resid)` | `lillietest(resid)` |
| QQ 图 | `sm.qqplot(resid)` | `qqplot(resid)` |
| 线性规划 | `linprog(c, A_ub=A, b_ub=b)` | `linprog(c, A, b)` |
| 非线性拟合 | `curve_fit(func, x, y, p0)` | `lsqcurvefit(@func, p0, x, y)` |
| 遗传算法 | `differential_evolution(...)` | `ga(@f, n)` |
| 折线图 | `ax.plot(x, y)` | `plot(x, y)` |
| 散点图 | `ax.scatter(x, y)` | `scatter(x, y)` |
| 保存图 | `fig.savefig('fig.svg')` | `print('-dsvg', 'fig')` |
| 求均值 | `np.mean(data)` | `mean(data)` |
| 求标准差 | `np.std(data)` | `std(data)` |
| 分段函数 | `np.where(cond, a, b)` | `(cond).*a + (~cond).*b` |
| 左除（反斜杠） | `np.linalg.solve(A, b)` | `A \ b` — MATLAB 最标志性操作 |

## 相关笔记

- [[数学建模常用库速查]] — Python 代码速查
- [[MATLAB 学习笔记]] — MATLAB 从零开始
- [[Python 学习笔记]] — Python 从零开始
- [[数学建模索引]] — 数学建模知识库导航
