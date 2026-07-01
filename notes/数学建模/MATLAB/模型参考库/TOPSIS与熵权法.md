---
tags: [MATLAB, 模型参考, 评价模型]
---

# TOPSIS + 熵权法（MATLAB）

## 模型公式

**TOPSIS**（逼近理想解排序）：计算各方案与正理想解、负理想解的距离，按相对贴近度排序。

1. 正向化 + 标准化（向量归一化）：

$$z_{ij} = \frac{x_{ij}}{\sqrt{\sum_{i=1}^{n} x_{ij}^2}}$$

2. 加权矩阵：$v_{ij} = w_j \cdot z_{ij}$

3. 正/负理想解：
   - $V^+ = (\max_i v_{i1}, \max_i v_{i2}, ..., \max_i v_{im})$
   - $V^- = (\min_i v_{i1}, \min_i v_{i2}, ..., \min_i v_{im})$

4. 距离：$D_i^+ = \sqrt{\sum_{j=1}^{m} (v_{ij} - V_j^+)^2}$，$D_i^-$ 同理

5. 相对贴近度：$S_i = \frac{D_i^-}{D_i^+ + D_i^-}$

**熵权法**：指标变异越大 → 信息熵越小 → 权重越大。

$$e_j = -\frac{1}{\ln n}\sum_{i=1}^{n} p_{ij}\ln p_{ij}, \quad w_j = \frac{1-e_j}{\sum(1-e_j)}$$

## MATLAB 代码

```matlab
function [scores, w] = topsis_entropy(matrix, indicator_type)
    % matrix: n方案 × m指标
    % indicator_type: 'benefit' 或 'cost' 的 cell/string 数组（可选）
    [n, m] = size(matrix);

    % --- 熵权法求权重 ---
    % 归一化
    if nargin < 2
        p = (matrix - min(matrix)) ./ (max(matrix) - min(matrix));
    else
        % 对成本型指标反向
        p = zeros(n, m);
        for j = 1:m
            if strcmp(indicator_type{j}, 'cost')
                p(:, j) = (max(matrix(:,j)) - matrix(:,j)) ./ ...
                          (max(matrix(:,j)) - min(matrix(:,j)));
            else
                p(:, j) = (matrix(:,j) - min(matrix(:,j))) ./ ...
                          (max(matrix(:,j)) - min(matrix(:,j)));
            end
        end
    end
    p = p ./ sum(p, 1);
    p(p == 0) = 1e-10;               % 避免 log(0)
    e = -sum(p .* log(p), 1) / log(n);
    w = (1 - e) / sum(1 - e);

    % --- TOPSIS ---
    % 向量归一化
    norm_m = matrix ./ sqrt(sum(matrix.^2, 1));
    weighted = norm_m .* w;

    ideal_pos = max(weighted, [], 1);  % 正理想解
    ideal_neg = min(weighted, [], 1);  % 负理想解

    d_pos = sqrt(sum((weighted - ideal_pos).^2, 2));
    d_neg = sqrt(sum((weighted - ideal_neg).^2, 2));
    scores = d_neg ./ (d_pos + d_neg);
end
```

## 使用示例

```matlab
% 4 个方案，3 个指标（全是效益型）
data = [
    0.1, 15, 5000;
    0.2, 20, 6000;
    0.3, 18, 5500;
    0.15, 25, 4800
];
[scores, w] = topsis_entropy(data);
[~, rank] = sort(scores, 'descend');

% 按得分排序输出
fprintf('方案  得分    排名\n');
for i = 1:length(rank)
    fprintf('  %d   %.4f   %d (权重: %s)\n', ...
        rank(i), scores(rank(i)), i, mat2str(w, 3));
end
```

## 适用场景

- 多方案多指标综合评价
- 指标量纲不统一时（标准化自动处理）
- 不需要专家打分（熵权法自动定权）

## 常见坑点

| 坑 | 解决 |
|----|------|
| 有负数 | 先平移使全部非负 |
| 成本型指标忘反向 | 传入 `indicator_type`，标记 `'cost'` |
| 某个指标全相等 | 熵权法分母为 0 → 该指标权重应为 0 |
| 样本量太少 | 熵权法在 n<5 时不稳定，建议用 AHP 组合赋权 |

## 相关笔记

- [[层次分析法]] — 主观赋权对比
- [[MATLAB 建模代码库#1. TOPSIS + 熵权法]]
- [[TOPSIS]]
