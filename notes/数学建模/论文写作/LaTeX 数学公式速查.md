---
level: 速查
tags: [LaTeX, 数学公式, 论文写作]
---

# LaTeX 数学公式速查

数学建模论文中最常用的公式写法，按场景分类。每个公式可直接复制使用。

## 回归模型

```latex
% 一元线性回归
y = \beta_0 + \beta_1 x + \varepsilon

% 多元线性回归
y = \beta_0 + \beta_1 x_1 + \beta_2 x_2 + \cdots + \beta_p x_p + \varepsilon

% 矩阵形式
\mathbf{y} = \mathbf{X}\boldsymbol{\beta} + \boldsymbol{\varepsilon}

% OLS 估计
\hat{\boldsymbol{\beta}} = (\mathbf{X}^T \mathbf{X})^{-1} \mathbf{X}^T \mathbf{y}

% 正规方程
\mathbf{X}^T \mathbf{X} \hat{\boldsymbol{\beta}} = \mathbf{X}^T \mathbf{y}
```

## 拟合优度与误差

```latex
% R²
R^2 = 1 - \frac{SS_{\text{res}}}{SS_{\text{tot}}}
     = 1 - \frac{\sum_{i=1}^{n} (y_i - \hat{y}_i)^2}
                  {\sum_{i=1}^{n} (y_i - \bar{y})^2}

% 调整 R²
R^2_{\text{adj}} = 1 - \frac{(1 - R^2)(n - 1)}{n - p - 1}

% RMSE
\text{RMSE} = \sqrt{\frac{1}{n} \sum_{i=1}^{n} (y_i - \hat{y}_i)^2}

% MAE
\text{MAE} = \frac{1}{n} \sum_{i=1}^{n} |y_i - \hat{y}_i|

% MAPE
\text{MAPE} = \frac{100\%}{n} \sum_{i=1}^{n}
             \left| \frac{y_i - \hat{y}_i}{y_i} \right|
```

## 正则化

```latex
% Ridge (L2)
\hat{\boldsymbol{\beta}}_{\text{Ridge}} =
\arg\min_{\boldsymbol{\beta}} \left\{
\| \mathbf{y} - \mathbf{X}\boldsymbol{\beta} \|_2^2
+ \lambda \sum_{j=1}^{p} \beta_j^2
\right\}

% Lasso (L1)
\hat{\boldsymbol{\beta}}_{\text{Lasso}} =
\arg\min_{\boldsymbol{\beta}} \left\{
\| \mathbf{y} - \mathbf{X}\boldsymbol{\beta} \|_2^2
+ \lambda \sum_{j=1}^{p} |\beta_j|
\right\}

% ElasticNet
\lambda \sum_{j=1}^{p} \bigl( \alpha |\beta_j| + (1-\alpha) \beta_j^2 \bigr)
```

## 优化模型

```latex
% 线性规划标准形式
\begin{aligned}
\min \quad & \mathbf{c}^T \mathbf{x} \\
\text{s.t.} \quad & \mathbf{A}\mathbf{x} \leq \mathbf{b} \\
& \mathbf{x} \geq \mathbf{0}
\end{aligned}

% 整数规划约束
x_j \in \mathbb{Z}_{\geq 0}, \quad j = 1, 2, \ldots, n

% 0-1 规划
x_j \in \{0, 1\}, \quad j = 1, 2, \ldots, n

% 非线性规划
\begin{aligned}
\min \quad & f(\mathbf{x}) \\
\text{s.t.} \quad & g_i(\mathbf{x}) \leq 0, \quad i = 1, \ldots, m \\
& h_j(\mathbf{x}) = 0, \quad j = 1, \ldots, l
\end{aligned}
```

## 评价模型

```latex
% TOPSIS——相对贴近度
C_i = \frac{d_i^-}{d_i^+ + d_i^-}, \quad i = 1, 2, \ldots, m

d_i^+ = \sqrt{\sum_{j=1}^{n} (r_{ij} - r_j^+)^2}, \quad
d_i^- = \sqrt{\sum_{j=1}^{n} (r_{ij} - r_j^-)^2}

% 熵权法——信息熵
e_j = -\frac{1}{\ln m} \sum_{i=1}^{m} p_{ij} \ln p_{ij}, \quad
p_{ij} = \frac{x_{ij}}{\sum_{i=1}^{m} x_{ij}}

w_j = \frac{1 - e_j}{\sum_{k=1}^{n} (1 - e_k)}

% AHP——一致性检验
CI = \frac{\lambda_{\max} - n}{n - 1}, \quad
CR = \frac{CI}{RI}

% 灰色关联——关联系数
\xi_{ij} = \frac{\min_i \min_k \Delta_{ik} + \rho \cdot \max_i \max_k \Delta_{ik}}
                {\Delta_{ij} + \rho \cdot \max_i \max_k \Delta_{ik}}
```

## 微分方程

```latex
% Logistic 人口增长
\frac{dP}{dt} = rP\left(1 - \frac{P}{K}\right), \quad P(0) = P_0

P(t) = \frac{K}{1 + \left(\frac{K}{P_0} - 1\right) e^{-rt}}

% SIR 传染病模型
\begin{aligned}
\frac{dS}{dt} &= -\beta \frac{SI}{N} \\
\frac{dI}{dt} &=  \beta \frac{SI}{N} - \gamma I \\
\frac{dR}{dt} &=  \gamma I
\end{aligned}

R_0 = \frac{\beta}{\gamma}

% 一阶常微分方程
\frac{dy}{dx} + P(x) y = Q(x)

% 二阶线性 ODE
a \frac{d^2 y}{dx^2} + b \frac{dy}{dx} + cy = f(x)
```

## 概率统计

```latex
% 正态分布
X \sim N(\mu, \sigma^2), \quad
f(x) = \frac{1}{\sigma \sqrt{2\pi}} \exp\left(-\frac{(x-\mu)^2}{2\sigma^2}\right)

% 多元正态
\mathbf{X} \sim N_p(\boldsymbol{\mu}, \mathbf{\Sigma})

% t 检验统计量
t = \frac{\bar{x} - \mu_0}{s / \sqrt{n}} \sim t(n-1)

% F 检验
F = \frac{SS_{\text{reg}} / p}{SS_{\text{res}} / (n - p - 1)} \sim F(p, n-p-1)

% 卡方检验
\chi^2 = \sum_{i=1}^{r} \sum_{j=1}^{c}
        \frac{(O_{ij} - E_{ij})^2}{E_{ij}}
        \sim \chi^2\bigl((r-1)(c-1)\bigr)

% p 值
p\text{-值} < 0.05 \quad \Rightarrow \quad \text{拒绝 } H_0

% Durbin-Watson
DW = \frac{\sum_{t=2}^{n} (e_t - e_{t-1})^2}{\sum_{t=1}^{n} e_t^2}
```

## 贝叶斯与概率

```latex
% 贝叶斯公式
P(A_k \mid B) = \frac{P(B \mid A_k) P(A_k)}
                     {\sum_{i=1}^{n} P(B \mid A_i) P(A_i)}

% 全概率公式
P(B) = \sum_{i=1}^{n} P(B \mid A_i) P(A_i)

% 期望与方差
\mathbb{E}[X] = \sum_{x} x \cdot P(X = x), \quad
\mathbb{E}[X] = \int_{-\infty}^{\infty} x f(x)\,dx

\operatorname{Var}(X) = \mathbb{E}[(X - \mathbb{E}[X])^2]
                     = \mathbb{E}[X^2] - (\mathbb{E}[X])^2

% 协方差与相关系数
\operatorname{Cov}(X, Y) = \mathbb{E}[(X - \mu_X)(Y - \mu_Y)]

\rho_{XY} = \frac{\operatorname{Cov}(X, Y)}{\sigma_X \sigma_Y}, \quad
-1 \leq \rho \leq 1
```

## 时间序列

```latex
% ARIMA(p,d,q)
\phi(B)(1 - B)^d y_t = \theta(B) \varepsilon_t, \quad
\varepsilon_t \sim WN(0, \sigma^2)

\phi(B) = 1 - \phi_1 B - \phi_2 B^2 - \cdots - \phi_p B^p

\theta(B) = 1 + \theta_1 B + \theta_2 B^2 + \cdots + \theta_q B^q

% 指数平滑
\ell_t = \alpha y_t + (1 - \alpha) \ell_{t-1}
\qquad (0 < \alpha < 1)

% Holt-Winters
\begin{aligned}
\ell_t &= \alpha(y_t - s_{t-m}) + (1-\alpha)(\ell_{t-1} + b_{t-1}) \\
b_t    &= \beta(\ell_t - \ell_{t-1}) + (1-\beta) b_{t-1} \\
s_t    &= \gamma(y_t - \ell_t) + (1-\gamma) s_{t-m}
\end{aligned}
```

## 灰色预测 GM(1,1)

```latex
% 原始序列与累加
X^{(0)} = (x^{(0)}(1), x^{(0)}(2), \ldots, x^{(0)}(n))

x^{(1)}(k) = \sum_{i=1}^{k} x^{(0)}(i), \quad k = 1, 2, \ldots, n

% 白化微分方程
\frac{dx^{(1)}}{dt} + a x^{(1)} = b

% 参数估计
\begin{bmatrix} a \\ b \end{bmatrix} = (\mathbf{B}^T \mathbf{B})^{-1} \mathbf{B}^T \mathbf{Y}

\mathbf{B} = \begin{bmatrix}
-z^{(1)}(2) & 1 \\
-z^{(1)}(3) & 1 \\
\vdots & \vdots \\
-z^{(1)}(n) & 1
\end{bmatrix}, \quad
z^{(1)}(k) = 0.5\bigl(x^{(1)}(k) + x^{(1)}(k-1)\bigr)

% 时间响应式
\hat{x}^{(1)}(k+1) = \left( x^{(0)}(1) - \frac{b}{a} \right) e^{-ak} + \frac{b}{a}
```

## 粒子群与启发式

```latex
% PSO 速度更新
\mathbf{v}_i^{t+1} = \omega \mathbf{v}_i^t
                   + c_1 r_1 (\mathbf{p}_i - \mathbf{x}_i^t)
                   + c_2 r_2 (\mathbf{g} - \mathbf{x}_i^t)

\mathbf{x}_i^{t+1} = \mathbf{x}_i^t + \mathbf{v}_i^{t+1}

% SA 接受概率
P(\text{接受}) = \begin{cases}
1, & \Delta E \leq 0 \\
\exp\left(-\dfrac{\Delta E}{T}\right), & \Delta E > 0
\end{cases}

% GA 适应度
f_i = \frac{1}{1 + \text{MSE}_i}
```

## 矩阵与向量

```latex
% 矩阵
\mathbf{A}_{m \times n} = \begin{pmatrix}
a_{11} & a_{12} & \cdots & a_{1n} \\
a_{21} & a_{22} & \cdots & a_{2n} \\
\vdots & \vdots & \ddots & \vdots \\
a_{m1} & a_{m2} & \cdots & a_{mn}
\end{pmatrix}

% 转置与逆
\mathbf{A}^T, \quad \mathbf{A}^{-1}, \quad \mathbf{A}^+

% 特征分解
\mathbf{A} \mathbf{v}_i = \lambda_i \mathbf{v}_i, \quad
\mathbf{\Sigma} = \mathbf{V} \mathbf{\Lambda} \mathbf{V}^T

% SVD 奇异值分解
\mathbf{X} = \mathbf{U} \mathbf{\Sigma} \mathbf{V}^T

% 范数
\|\mathbf{x}\|_1 = \sum_{i=1}^{n} |x_i|, \quad
\|\mathbf{x}\|_2 = \sqrt{\sum_{i=1}^{n} x_i^2}, \quad
\|\mathbf{x}\|_{\infty} = \max_i |x_i|

% 对角矩阵
\operatorname{diag}(\lambda_1, \lambda_2, \ldots, \lambda_n)
```

## PCA 主成分分析

```latex
% 方差解释率
\eta_k = \frac{\lambda_k}{\sum_{j=1}^{p} \lambda_j}, \quad
\eta_{\text{cum}}^{(k)} = \frac{\sum_{i=1}^{k} \lambda_i}{\sum_{j=1}^{p} \lambda_j}

% 主成分得分
Z_i = \mathbf{X} \mathbf{v}_i, \quad i = 1, 2, \ldots, k

% Kaiser 准则
\lambda_k \geq 1 \quad \text{或} \quad \eta_{\text{cum}}^{(k)} \geq 85\%
```

## 决策树与机器学习

```latex
% 信息熵
H(D) = -\sum_{k=1}^{K} p_k \log_2 p_k

% 信息增益
g(D, A) = H(D) - \sum_{v=1}^{V} \frac{|D^v|}{|D|} H(D^v)

% Gini 指数
\text{Gini}(D) = 1 - \sum_{k=1}^{K} p_k^2

% Sigmoid 激活
\sigma(x) = \frac{1}{1 + e^{-x}}

% Softmax
P(y = k \mid \mathbf{x}) = \frac{e^{\mathbf{w}_k^T \mathbf{x}}}
                              {\sum_{j=1}^{K} e^{\mathbf{w}_j^T \mathbf{x}}}

% 交叉熵损失
\mathcal{L} = -\frac{1}{n} \sum_{i=1}^{n}
              \sum_{k=1}^{K} y_{ik} \ln \hat{y}_{ik}
```

## 蒙特卡洛

```latex
% 蒙特卡洛积分
\hat{I} = \frac{1}{N} \sum_{i=1}^{N} f(X_i), \quad
X_i \sim U(a, b)

\int_a^b f(x)\,dx \approx \frac{b-a}{N} \sum_{i=1}^{N} f(x_i)

% 估计误差（大数定律）
\mathbb{E}[\hat{I}] = I, \quad
\operatorname{Var}(\hat{I}) = \frac{\sigma_f^2}{N}

% Bootstrap CI
\text{CI}_{1-\alpha} = \left[ \hat{\theta}_{(\alpha/2)}^*,\;
                               \hat{\theta}_{(1-\alpha/2)}^* \right]
```

## 常用数学结构

```latex
% 分段函数
f(x) = \begin{cases}
x^2,      & x \geq 0 \\
-x^2,     & x < 0
\end{cases}

% 取最值
\max_{x \in \Omega} f(x), \quad
\min_{1 \leq i \leq n} x_i, \quad
\arg\min_{\theta} \mathcal{L}(\theta)

% 极限
\lim_{x \to 0} \frac{\sin x}{x} = 1

% 级数
\sum_{n=1}^{\infty} \frac{1}{n^2} = \frac{\pi^2}{6}

% 连乘
\prod_{i=1}^{n} x_i

% 组合数与二项式
\binom{n}{k} = \frac{n!}{k!(n-k)!}

% 偏导与梯度
\frac{\partial f}{\partial x_i}, \quad
\nabla f = \left( \frac{\partial f}{\partial x_1}, \ldots,
                 \frac{\partial f}{\partial x_n} \right)
```

## 花体与黑板体

```latex
% 实数、整数、自然数
\mathbb{R} \quad \mathbb{Z} \quad \mathbb{N} \quad \mathbb{C} \quad \mathbb{Q}

% 数学期望、概率
\mathbb{E}[X] \quad \mathbb{P}(A) \quad \mathbb{V}\text{ar}(X)

% 花体（集合、空间）
\mathcal{N} \quad \mathcal{L} \quad \mathcal{F} \quad \mathcal{O}

% 粗体
\mathbf{x} \quad \boldsymbol{\beta} \quad \mathrm{x}
```

## 修饰符号速查

```latex
% 帽子（估计值）
\hat{y} \quad \hat{\beta} \quad \hat{\mu} \quad \hat{\sigma}^2

% 横线（均值）
\bar{x} \quad \overline{AB} \quad \bar{y}

% 波浪线（平滑/近似）
\tilde{x} \quad \widetilde{abc} \quad \tilde{\varepsilon}

% 点（导数——物理学常用）
\dot{x} \quad \ddot{x} \quad \dddot{x}

% 向量（两种风格）
\vec{v} \quad \overrightarrow{AB} \quad \mathbf{v}

% 下划线/上括号
\underline{\text{结果}} \quad
\underbrace{x_1 + x_2 + \cdots + x_n}_{n\text{ 项}} \quad
\overbrace{a + b + c}^{\text{sum}}
```

## 大型运算符（缩放）

```latex
% 小号
\sum \prod \int \bigcup \bigcap \bigoplus

% 行内大号（displaystyle 不让公式撑高行距）
\sum_{i=1}^{n}   % 行内默认小
{\displaystyle \sum_{i=1}^{n}}   % 行内强制拉伸

% 行间自动大号，不需要额外命令
\[ \sum_{i=1}^{n} x_i \]
```

## 括号伸缩

```latex
% 固定大小
( \frac{1}{2} )        % 太小，难看
\bigl( \frac{1}{2} \bigr)
\Bigl( \frac{1}{2} \Bigr)
\biggl( \frac{1}{2} \biggr)
\Biggl( \frac{1}{2} \Biggr)

% 自动伸缩（推荐）
\left( \frac{1}{2} \right)
\left[ \frac{\partial f}{\partial x} \right]
\left\{ \sum_{i=1}^{n} x_i \right\}

% 单边括号（左边有大括号，右边没有）
\left. \frac{dy}{dx} \right|_{x=0}

% 绝对值 / 范数
|x| \quad \lvert x \rvert \quad
\| \mathbf{x} \| \quad \lVert \mathbf{x} \rVert
```

## 公式编号与引用

```latex
% 自动编号
\begin{equation}
y = \beta_0 + \beta_1 x + \varepsilon
\label{eq:linear}
\end{equation}

% 不编号
\[ y = \beta_0 + \beta_1 x + \varepsilon \]

% 手动编号
\begin{equation*}
y = \beta_0 + \beta_1 x + \varepsilon \tag{1}
\end{equation*}

% 在 align 中跳过编号
\begin{align}
y &= \beta_0 + \beta_1 x + \varepsilon \label{eq:a} \\
R^2 &= 1 - \frac{SS_{\text{res}}}{SS_{\text{tot}}} \notag
\end{align}

% 引用
如式\eqref{eq:linear}所示，模型拟合良好。
```

## 文本与单位

```latex
% 公式中插入中文/英文（正体）
y_i = \hat{y}_i + \varepsilon_i, \quad \text{其中 } \varepsilon_i \sim N(0, \sigma^2)

P_{\text{接受}} = \exp\left(-\frac{\Delta E}{T}\right)

% 单位（用 siunitx 宏包）
v = \SI{3.0e8}{\meter\per\second}
T = \SI{298}{\kelvin}
\ang{90}   % 90°

% 不用宏包也行——但要用 \mathrm 或 \text
v = 3.0 \times 10^8 \,\mathrm{m/s}
```

## 多行公式对齐技巧

```latex
% 多条件堆叠
\delta_{ij} = \begin{cases}
1, & i = j \\
0, & i \neq j
\end{cases}

% 大括号左对齐
\begin{cases}
2x + 3y = 5 \\
4x - y = 1
\end{cases}

% 多行 middle 对齐（竖线）
\left.
\begin{aligned}
\dot{x} &= a(y - x) \\
\dot{y} &= x(\rho - z) - y \\
\dot{z} &= xy - \beta z
\end{aligned}
\right\} \quad \text{Lorenz 系统}

% 多公式共享一个编号
\begin{equation}
\begin{gathered}
\hat{\beta} = (X^T X)^{-1} X^T y, \\
s^2 = \frac{1}{n-p} \|y - X\hat{\beta}\|^2
\end{gathered}
\end{equation}
```

## 常见编译错误速查

| 报错 | 原因 | 解决 |
|------|------|------|
| `Missing $ inserted` | 数学命令用在文本模式 | 加 `$...$` 包起来 |
| `Extra } or forgotten $` | 大括号不配对 | 数 `{` 和 `}` 数量是否相等 |
| `Undefined control sequence` | 命令拼写错误或缺宏包 | 检查拼写，确认宏包已加载 |
| `Double subscript` | `x_i_j`（连续两个下划线） | `x_{ij}` 大括号包起来 |
| `Missing \right inserted` | `\left(` 没有配 `\right)` | 补上或加 `\right.` |
| `Display math should end with $$` | `$$...$$` 里有空行 | 行间公式中不能有空行 |
| `Misplaced alignment tab character &` | `&` 在普通文本中 | 用 `\&` 转义或多行对齐环境才用 `&` |

## 相关笔记

- [[LaTeX 语法速查]] — 文档骨架/表格/图片/伪代码/参考文献 完整模板
- [[论文图表设计规范]] — 图表格式规范
- [[摘要写作模板]] — 摘要写作模板
