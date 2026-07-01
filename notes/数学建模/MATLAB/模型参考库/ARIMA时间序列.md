---
tags: [MATLAB, 模型参考, 时间序列]
---

# ARIMA 时间序列（MATLAB）

## 模型公式

**ARIMA(p,d,q)**：d 阶差分使序列平稳，AR(p) + MA(q) 建模。

- AR(p)：$y_t = c + \phi_1 y_{t-1} + ... + \phi_p y_{t-p} + \varepsilon_t$
- MA(q)：$y_t = \mu + \varepsilon_t + \theta_1\varepsilon_{t-1} + ... + \theta_q\varepsilon_{t-q}$
- I(d)：d 阶差分使不平稳序列变平稳

## MATLAB 代码

```matlab
% 数据
y = readmatrix('../data_raw/时序数据.csv');
T = length(y);

% === 1. 平稳性检验 ===
[h, p_adf] = adftest(y);
fprintf('ADF 检验: h=%d, p=%.4f → %s\n', h, p_adf, ...
    iif(h, '平稳', '不平稳，需差分'));

% 若不平稳，差分
if ~h
    d = 1;
    dy = diff(y);
    [h, p] = adftest(dy);
    while ~h && d < 3
        d = d + 1;  dy = diff(dy);
        [h, p] = adftest(dy);
    end
    fprintf('需差分 %d 阶\n', d);
else
    d = 0;
end

% === 2. ACF/PACF 辅助定阶 ===
figure;
subplot(2,1,1); autocorr(diff(y, d), 20); title('ACF');
subplot(2,1,2); parcorr(diff(y, d), 20); title('PACF');

% === 3. 网格搜索最优 (p,q) 按 AIC/BIC ===
p_max = 3;  q_max = 3;
best_aic = inf;
best_order = [0, d, 0];
for p = 0:p_max
    for q = 0:q_max
        try
            mdl = arima(p, d, q);
            est = estimate(mdl, y, 'Display', 'off');
            [aic, bic] = summarize(est);
            if aic < best_aic
                best_aic = aic;
                best_order = [p, d, q];
                best_mdl = est;
            end
        catch
        end
    end
end
fprintf('最优 ARIMA(%d,%d,%d), AIC=%.2f\n', best_order, best_aic);

% === 4. 残差诊断 ===
res = infer(best_mdl, y);
figure;
subplot(2,2,1); plot(res); title('残差序列'); yline(0, 'r--');
subplot(2,2,2); histogram(res, 30); title('残差直方图');
subplot(2,2,3); autocorr(res, 20); title('残差 ACF');
subplot(2,2,4); qqplot(res); title('残差 QQ 图');

% Ljung-Box 检验（残差是否白噪声）
[h_lb, p_lb] = lbqtest(res, 'Lags', 10);
fprintf('Ljung-Box: p=%.4f → %s\n', p_lb, ...
    iif(p_lb>0.05, '白噪声 ✓', '还有结构 ✗'));

% === 5. 预测 ===
n_forecast = 10;
[forecast, ~, ci] = forecast(best_mdl, n_forecast, 'Y0', y);

% 画预测图
figure;
t_hist = (1:T)';  t_fut = (T+1:T+n_forecast)';
plot(t_hist, y, 'b-', 'LineWidth', 1.2); hold on;
plot(t_fut, forecast, 'r-', 'LineWidth', 1.5);
fill([t_fut; flipud(t_fut)], [ci(:,1); flipud(ci(:,2))], ...
     'r', 'FaceAlpha', 0.15, 'EdgeColor', 'none');
xline(T, 'k--');
xlabel('时间'); ylabel('值');
legend('历史', '预测', '95% 置信区间', 'Location', 'best');
title(sprintf('ARIMA(%d,%d,%d) 预测', best_order));
grid on;

function s = iif(cond, t, f)
    if cond, s = t; else, s = f; end
end
```

## 定阶速查表

| ACF | PACF | 模型 |
|-----|------|------|
| 拖尾（衰减） | p 阶截尾 | AR(p) |
| q 阶截尾 | 拖尾 | MA(q) |
| 拖尾 | 拖尾 | ARMA(p,q) |

## 适用场景

- 有明显趋势/季节性的时间序列（差分处理）
- 宏观指标预测（GDP/人口/销量）
- 残差 = 白噪声 → 模型充分

## 常见坑点

| 坑 | 解决 |
|----|------|
| 不检验平稳性直接建模 | 必须先 ADF 检验，不平稳→差分 |
| p,d,q 凭感觉瞎猜 | 网格搜索 + AIC/BIC |
| 残差有自相关 | 模型不充分，增大 p 或 q |
| 预测区间过宽 | 小样本 + 大噪声导致，增加数据或换指数平滑 |
| 差分后预测难还原 | `forecast` 自动处理，手工还原用 `cumsum` |

## 相关笔记

- [[时间序列模型]] — 原理详讲
- [[ARIMA]] — 速查卡片
- [[MATLAB 建模代码库#5. ARIMA 时间序列]]
