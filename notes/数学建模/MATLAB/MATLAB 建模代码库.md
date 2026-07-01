---
level: 速查
tags: [MATLAB, 建模, 代码库]
---

# MATLAB 建模代码库

竞赛中最常用的 12 个模型的完整 MATLAB 实现。与 [[Python 建模代码库]] 一一对应，可直接复制使用。

## 1. TOPSIS + 熵权法

```matlab
function scores = topsis(matrix, weights)
    % matrix: m方案 × n指标    weights: 1×n 权重
    norm = matrix ./ sqrt(sum(matrix.^2, 1));
    weighted = norm .* weights;
    ideal_pos = max(weighted, [], 1);
    ideal_neg = min(weighted, [], 1);
    d_pos = sqrt(sum((weighted - ideal_pos).^2, 2));
    d_neg = sqrt(sum((weighted - ideal_neg).^2, 2));
    scores = d_neg ./ (d_pos + d_neg);
end

function w = entropy_weight(matrix)
    % 熵权法——指标差异越大权重越大
    norm = (matrix - min(matrix)) ./ (max(matrix) - min(matrix));
    p = norm ./ sum(norm, 1);
    p(p == 0) = 1e-10;
    e = -sum(p .* log(p), 1) / log(size(p, 1));
    w = (1 - e) / sum(1 - e);
end

% 使用
w = entropy_weight(data);
scores = topsis(data, w);
[~, rank] = sort(scores, 'descend');
```

## 2. AHP 层次分析法

```matlab
function [weights, CI, CR] = ahp(A)
    % A: n×n 判断矩阵   返回权重、CI、CR
    n = size(A, 1);
    [V, D] = eig(A);
    [lambda_max, idx] = max(diag(D));
    lambda_max = real(lambda_max);
    weights = real(V(:, idx));
    weights = weights / sum(weights);

    RI_vals = [0, 0, 0.58, 0.90, 1.12, 1.24, 1.32, 1.41, 1.45, 1.49];
    CI = (lambda_max - n) / (n - 1);
    if n > 2
        CR = CI / RI_vals(n);
    else
        CR = 0;
    end
end

% 组合赋权
W_comb = 0.5 * W_ahp + 0.5 * W_entropy;
```

## 3. 灰色关联分析 GRA

```matlab
function [r, xi] = grey_relational(data, weights, rho, indicator_type)
    % data: n方案×m指标  indicator_type: {'benefit','cost','target'},...
    [n, m] = size(data);
    if nargin < 2 || isempty(weights), weights = ones(1, m) / m; end
    if nargin < 3 || isempty(rho), rho = 0.5; end
    if nargin < 4 || isempty(indicator_type), indicator_type = repmat({'benefit'}, 1, m); end

    X = zeros(n, m);
    for j = 1:m
        col = data(:, j);
        mn = min(col); mx = max(col);
        if strcmp(indicator_type{j}, 'cost')
            X(:, j) = (mx - col) / (mx - mn);
        else
            X(:, j) = (col - mn) / (mx - mn);
        end
    end

    ref = ones(1, m);
    delta = abs(ref - X);
    d_min = min(delta(:)); d_max = max(delta(:));
    xi = (d_min + rho * d_max) ./ (delta + rho * d_max);
    r = xi * weights(:);   % n×1
end
```

## 4. GM(1,1) 灰色预测

```matlab
function [x0_hat, a, b] = gm11(x0)
    % x0: 原始序列（行向量）  返回预测序列
    x0 = x0(:)';                % 确保是行向量
    n = length(x0);
    x1 = cumsum(x0);            % 1-AGO
    z1 = 0.5 * (x1(2:end) + x1(1:end-1));  % 紧邻均值

    B = [-z1', ones(n-1, 1)];
    Y = x0(2:end)';
    u = B \ Y;                  % [a, b] 最小二乘
    a = u(1); b = u(2);

    k = 0:n-1;
    x1_hat = (x0(1) - b/a) * exp(-a * k) + b/a;
    x0_hat = [x1_hat(1), diff(x1_hat)];

    % 精度检验
    e = x0 - x0_hat;
    C = std(e) / std(x0);       % 后验差比 <0.35 优 <0.5 合格
    p_val = sum(abs(e - mean(e)) < 0.6745 * std(x0)) / n;  % 小误差概率
    fprintf('C=%.4f, P=%.4f\n', C, p_val);
end
```

## 5. ARIMA 时间序列

```matlab
% 1. 平稳性检验
[h, p] = adftest(data);        % p<0.05 → 平稳

% 2. 拟合模型
mdl = arima(p, d, q);          % ARIMA(p,d,q)
est = estimate(mdl, data);

% 3. 残差诊断
res = infer(est, data);
figure; subplot(2,1,1); plot(res); title('残差');
subplot(2,1,2); autocorr(res); title('ACF');

% 4. 预测
[forecast, ~, ci] = forecast(est, 10, 'Y0', data);

% 5. AIC/BIC 选最优
best_aic = inf;
for p = 0:3
    for q = 0:3
        try
            mdl = arima(p, 1, q);
            est = estimate(mdl, data, 'Display', 'off');
            [aic, bic] = summarize(est);
            if aic < best_aic
                best_aic = aic;
                best_order = [p, 1, q];
            end
        catch
        end
    end
end
```

## 6. 蒙特卡洛模拟

```matlab
% 参数不确定性传播
N = 10000;
a = normrnd(2, 0.3, [N, 1]);
b = unifrnd(0.8, 1.2, [N, 1]);
Y = a .* exp(b .* X);
ci = prctile(Y, [2.5, 97.5]);  % 95% CI

% Bootstrap
function ci = bootstrap_ci(data, n_boot, alpha)
    if nargin < 3, alpha = 0.05; end
    n = length(data);
    stats = zeros(n_boot, 1);
    for i = 1:n_boot
        idx = randi(n, [n, 1]);           % 有放回抽样
        stats(i) = mean(data(idx));
    end
    ci = prctile(stats, [100*alpha/2, 100*(1-alpha/2)]);
end

% Latin Hypercube Sampling (更均匀)
N = 100;
dim = 3;
lhs = lhsdesign(N, dim);
samples = lhs .* (ub - lb) + lb;  % 缩放
```

## 7. PCA 主成分分析

```matlab
% 标准化
X_scaled = zscore(X);

% PCA
[coeff, score, latent] = pca(X_scaled);

% 方差解释率
explained = latent / sum(latent);
cumulative = cumsum(explained);

% 碎石图
figure;
yyaxis left; bar(explained); ylabel('各主成分方差占比');
yyaxis right; plot(cumulative, 'ro-'); ylabel('累积方差');
yline(0.85, 'k--', '85%阈值');

% 选 k
k = find(cumulative >= 0.85, 1);          % 累积 85%
k_kaiser = sum(latent >= 1);               % Kaiser λ≥1

% 主成分回归
Z_k = score(:, 1:k);
mdl = fitlm(Z_k, y);
disp(mdl);

% 载荷矩阵
loadings = array2table(coeff(:, 1:k), 'RowNames', feature_names, ...
                       'VariableNames', compose('PC%d', 1:k));
disp(loadings);

% 降维图
figure;
scatter(score(:,1), score(:,2), 20, y, 'filled');
colorbar; xlabel(sprintf('PC1 (%.1f%%)', explained(1)*100));
ylabel(sprintf('PC2 (%.1f%%)', explained(2)*100));
title('PCA 降维图');
```

## 8. 岭回归 + Lasso

```matlab
% Ridge
B_ridge = ridge(y, X, lambda_list);  % lambda_list: 向量
% 输出 B_ridge 每列一个 lambda 的系数

% Ridge 自动选 λ（手动 CV）
lambdas = logspace(-2, 3, 20);
cv_err = zeros(size(lambdas));
for i = 1:length(lambdas)
    B = ridge(y, X, lambdas(i), 0);  % 0=不自动缩放
    % 此处插入你的 CV 逻辑
end
[~, best] = min(cv_err);
fprintf('最优 λ = %.4f\n', lambdas(best));

% Lasso
[B_lasso, FitInfo] = lasso(X, y, 'CV', 5);
idx_min = FitInfo.IndexMinMSE;
coef = B_lasso(:, idx_min);
fprintf('最优 λ = %.4f, 非零系数 %d\n', FitInfo.Lambda(idx_min), sum(coef ~= 0));

% Lasso 路径图
figure; lassoPlot(B_lasso, FitInfo, 'PlotType', 'CV');
```

## 9. 粒子群算法 PSO

```matlab
function [gbest, gbest_val, history] = pso(obj_func, lb, ub, n_particles, max_iter)
    dim = length(lb);
    w = 0.7; c1 = 1.5; c2 = 1.5;

    x = lb + (ub - lb).*rand(n_particles, dim);
    v = -0.1 + 0.2 .* rand(n_particles, dim);
    pbest = x;
    pbest_val = arrayfun(@(i) obj_func(x(i,:)), (1:n_particles)');
    [gbest_val, idx] = min(pbest_val);
    gbest = x(idx, :);
    history = gbest_val;

    for t = 1:max_iter
        r1 = rand(n_particles, dim); r2 = rand(n_particles, dim);
        v = w*v + c1*r1.*(pbest-x) + c2*r2.*(gbest-x);
        v = max(min(v, 1), -1);
        x = max(min(x + v, ub), lb);

        val = arrayfun(@(i) obj_func(x(i,:)), (1:n_particles)');
        improved = val < pbest_val;
        pbest(improved, :) = x(improved, :);
        pbest_val(improved) = val(improved);

        [min_val, idx] = min(val);
        if min_val < gbest_val
            gbest_val = min_val; gbest = x(idx, :);
        end
        history(end+1) = gbest_val;

        if t > 30 && abs(history(end) - history(end-10)) < 1e-8
            break;
        end
    end
end

% 使用
obj = @(x) (1-x(1))^2 + 100*(x(2)-x(1)^2)^2;
[best, val, hist] = pso(obj, [-5, -5], [5, 5], 50, 200);
```

## 10. 遗传算法 GA

```matlab
function [best_x, best_val, history] = ga_simple(obj_func, lb, ub, n_pop, max_gen)
    dim = length(lb);
    cross_rate = 0.8; mut_rate = 0.05;
    n_elite = max(2, floor(n_pop/20));

    pop = lb + (ub - lb).* rand(n_pop, dim);
    history = zeros(max_gen, 1);

    for gen = 1:max_gen
        fitness = arrayfun(@(i) obj_func(pop(i,:)), (1:n_pop)');
        fitness = 1.0 ./ (1.0 + fitness - min(fitness));  % 归一化
        [~, sort_idx] = sort(fitness, 'descend');
        history(gen) = min(arrayfun(@(i) obj_func(pop(i,:)), (1:n_pop)'));

        new_pop = pop(sort_idx(1:n_elite), :);
        prob = fitness / sum(fitness);

        while size(new_pop, 1) < n_pop
            a = randsample(n_pop, 1, true, prob);
            b = randsample(n_pop, 1, true, prob);
            p1 = pop(a, :); p2 = pop(b, :);

            if rand < cross_rate
                alpha = rand(1, dim);
                c1 = alpha.*p1 + (1-alpha).*p2;
                c2 = (1-alpha).*p1 + alpha.*p2;
            else
                c1 = p1; c2 = p2;
            end

            mask = rand(1, dim) < mut_rate;
            c1(mask) = c1(mask) + randn(1, sum(mask)) .* (ub(mask)-lb(mask))*0.1;
            c2(mask) = c2(mask) + randn(1, sum(mask)) .* (ub(mask)-lb(mask))*0.1;

            new_pop = [new_pop; c1; c2];
        end

        pop = max(min(new_pop(1:n_pop, :), ub), lb);
    end

    fitness = arrayfun(@(i) obj_func(pop(i,:)), (1:n_pop)');
    [best_val, idx] = min(fitness);
    best_x = pop(idx, :);
end

% MATLAB 内置（Global Optimization Toolbox）
% [x, fval] = ga(obj_func, dim, [], [], [], [], lb, ub);
```

## 11. 模拟退火 SA

```matlab
function [best_x, best_fx] = simulated_annealing(obj_func, lb, ub, T_start, alpha, max_iter)
    dim = length(lb);
    x = lb + (ub - lb).*rand(1, dim);
    fx = obj_func(x);
    best_x = x; best_fx = fx;
    T = T_start;

    for iter = 1:max_iter
        x_new = x + randn(1, dim) .* (ub - lb) * 0.05;
        x_new = max(min(x_new, ub), lb);
        fx_new = obj_func(x_new);

        if fx_new < fx || rand < exp(-(fx_new - fx) / T)
            x = x_new; fx = fx_new;
            if fx < best_fx
                best_x = x; best_fx = fx;
            end
        end

        T = T * alpha;
        if T < 1e-3, break; end
    end
end

% MATLAB 内置（Global Optimization Toolbox）
% [x, fval] = simulannealbnd(obj_func, x0, lb, ub);

% 或者用 simulanneal (老版本)
% [x, fval] = simulanneal(obj_func, x0);
```

## 12. 模型检验四件套

```matlab
mdl = fitlm(X, y);
residuals = mdl.Residuals.Raw;

% 残差图
figure;
subplot(2,2,1);
scatter(mdl.Fitted, residuals, 20, 'filled');
yline(0, 'r--');
xlabel('拟合值'); ylabel('残差'); title('残差 vs 拟合值');

subplot(2,2,2);
qqplot(residuals); title('QQ 图');

subplot(2,2,3);
histogram(residuals, 30, 'Normalization', 'pdf', 'FaceAlpha', 0.7);
hold on;
x_fit = linspace(min(residuals), max(residuals), 100);
plot(x_fit, normpdf(x_fit, mean(residuals), std(residuals)), 'r-');
title('残差分布');

subplot(2,2,4);
autocorr(residuals, NumLags=20); title('残差 ACF');

% 统计检验
[h, p_norm] = lillietest(residuals);             % 正态性 p>0.05=正态
dw = dwtest(mdl);                                  % DW≈2=无自相关
fprintf('Lilliefors p=%.4f, DW=%.3f\n', p_norm, dw);
```

## 13. 画图模板（论文用）

```matlab
set(groot, 'DefaultAxesFontName', '宋体');
set(groot, 'DefaultTextFontName', '宋体');

% 折线图 + 置信区间
figure('Position', [100, 100, 800, 500]);
plot(x, y, 'o-', 'LineWidth', 1.5);
hold on;
fill([x; flipud(x)], [y_ci_low; flipud(y_ci_high)], ...
     [0.3 0.7 0.9], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
xlabel('自变量'); ylabel('因变量');
title('模型拟合结果');
legend('观测值', '95% 预测区间', 'Location', 'best');
grid on;
print('-dsvg', '-r600', '../figs/fig');

% 热力图
figure;
imagesc(corr_mat);
colorbar; colormap('RdBu_r');
caxis([-1, 1]);
xticklabels(var_names); yticklabels(var_names);
title('相关系数热力图');

% 多子图
figure;
subplot(2,2,1); plot(x1, y1, 'o-'); title('(a) 趋势');
subplot(2,2,2); scatter(x2, y2, 20, y, 'filled'); title('(b) 相关');
subplot(2,2,3); histogram(data, 30); title('(c) 分布');
subplot(2,2,4); boxplot(data, groups); title('(d) 分组');
```

## Python ↔ MATLAB 对照速查

| 操作         | Python                              | MATLAB                   |
| ---------- | ----------------------------------- | ------------------------ |
| 最小二乘解      | `np.linalg.lstsq(B, Y)`             | `B \ Y`                  |
| 特征值分解      | `np.linalg.eig(A)`                  | `[V, D] = eig(A)`        |
| 矩阵乘法       | `A @ B`                             | `A * B`                  |
| 逐元素乘       | `A * B`                             | `A .* B`                 |
| 线性回归       | `LinearRegression().fit(X, y)`      | `fitlm(X, y)`            |
| Ridge      | `Ridge(alpha=1).fit(X, y)`          | `ridge(y, X, 1)`         |
| Lasso (CV) | `LassoCV().fit(X, y)`               | `lasso(X, y, 'CV', 5)`   |
| PCA        | `PCA().fit_transform(X)`            | `pca(X)`                 |
| 正态检验       | `stats.shapiro(resid)`              | `lillietest(resid)`      |
| QQ 图       | `sm.qqplot(resid)`                  | `qqplot(resid)`          |
| 自相关        | `durbin_watson(resid)`              | `dwtest(mdl)`            |
| 标准化        | `StandardScaler().fit_transform(X)` | `zscore(X)`              |
| 最小值        | `np.min(X, axis=0)`                 | `min(X, [], 1)`          |
| 最大值        | `np.max(X, axis=0)`                 | `max(X, [], 1)`          |
| 按行求和       | `np.sum(X, axis=1)`                 | `sum(X, 2)`              |
| 按列求和       | `np.sum(X, axis=0)`                 | `sum(X, 1)`              |
| cumsum     | `np.cumsum(x)`                      | `cumsum(x)`              |
| argsort    | `np.argsort(x)[::-1]`               | `sort(x, 'descend')`     |
| 分段         | `np.where(cond, a, b)`              | `(cond).*a + (~cond).*b` |

## 常见坑点速查

| 坑 | 正确做法 |
|----|----------|
| 索引从 0 开始 | MATLAB 索引从 1 开始——`x_train(1,:)` 不是 `x_train(0,:)` |
| `A * B` 矩阵乘法 | 逐元素用 `.*`，矩阵乘法用 `*` |
| 函数需独立文件 | 主函数放 `xxx.m`（文件名 = 函数名）；R2016b+ 支持局部函数 |
| 行尾忘加分号 | 不加 `;` 会在命令行打印——处理大矩阵时刷屏 |
| figure 不关闭 | 每次 `figure` 创建新窗口——用 `clf` 重用当前窗口 |

## 相关笔记

- [[MATLAB 学习笔记]] — MATLAB 从零开始
- [[MATLAB 代码速查]] — 常用命令速查
- [[Python 建模代码库]] — Python 版本对照
- [[数学建模索引]] — 知识库导航
