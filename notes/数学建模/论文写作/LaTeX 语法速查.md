---
level: 速查
tags: [LaTeX, 论文写作, 速查]
---

# LaTeX 语法速查

数学建模竞赛论文排版核心模板，覆盖 90% 的 LaTeX 使用场景。与 Word 不同，LaTeX 源码即排版——写完自动生成 PDF。

## 第一节：最小文档骨架

```latex
\documentclass[12pt,a4paper]{article}

% === 中文支持（推荐 ctex，自动处理中文字体） ===
\usepackage[UTF8]{ctex}

% === 常用宏包 ===
\usepackage{amsmath,amssymb}           % 数学公式
\usepackage{graphicx}                   % 图片
\usepackage{booktabs}                   % 三线表
\usepackage{geometry}                   % 页面边距
\geometry{margin=2.5cm}
\usepackage{hyperref}                   % 超链接
\usepackage[sort&compress]{natbib}      % 参考文献
\usepackage{algorithm,algorithmicx,algpseudocode} % 伪代码

\title{数学建模竞赛论文}
\author{参赛队号：XXXXX}
\date{\today}

\begin{document}
\maketitle
% ... 正文 ...
\end{document}
```

## 第二节：数学公式

### 行内公式与行间公式

```latex
% 行内：用 $...$
设 $R^2$ 为决定系数，$y_i$ 为第 $i$ 个观测值。

% 行间：用 \[...\]（不编号）或 equation 环境（编号）
\[
y = \beta_0 + \beta_1 x_1 + \beta_2 x_2 + \varepsilon
\]

\begin{equation}
\hat{\beta} = (X^T X)^{-1} X^T y
\label{eq:ols}
\end{equation}
```

### 常用符号

```latex
% 希腊字母
\alpha \beta \gamma \delta \epsilon \varepsilon \zeta \eta
\theta \vartheta \iota \kappa \lambda \mu \nu \xi \pi \varpi
\rho \varrho \sigma \varsigma \tau \upsilon \phi \varphi \chi \psi \omega
% 大写
\Gamma \Delta \Theta \Lambda \Xi \Pi \Sigma \Upsilon \Phi \Psi \Omega

% 关系符
\leq \geq \neq \approx \equiv \propto \sim \simeq
\ll \gg \ggg \pm \mp \times \div \cdot \circ \ast \star

% 集合符
\in \notin \subset \supset \subseteq \supseteq
\cap \cup \emptyset \varnothing \forall \exists \nexists

% 箭头
\rightarrow \leftarrow \Rightarrow \Leftrightarrow
\longrightarrow \mapsto \rightleftharpoons

% 导数/积分
\partial \nabla \int \iint \oint \infty
\frac{dy}{dx} \quad \frac{\partial f}{\partial x}
\sum_{i=1}^{n} \prod_{j=1}^{m} \lim_{x \to 0}
```

### 上下标与堆叠

```latex
x^2 \quad x^{10} \quad x_i \quad x_{ij} \quad x_{i}^{2}
x_{ijklm} \quad e^{-\lambda t}

% 上下同时
\sum_{i=1}^{n} \quad \prod_{j=1}^{\infty}
\int_{0}^{1} f(x)\,dx \quad \iint_D

% 堆叠（stackrel）
\hat{\beta} \stackrel{OLS}{=} (X^T X)^{-1} X^T y
```

### 矩阵

```latex
% 小矩阵（inline）
A = \begin{pmatrix}
a_{11} & a_{12} & \cdots & a_{1n} \\
a_{21} & a_{22} & \cdots & a_{2n} \\
\vdots & \vdots & \ddots & \vdots \\
a_{m1} & a_{m2} & \cdots & a_{mn}
\end{pmatrix}

% 带括号的选择
\begin{bmatrix} ... \end{bmatrix}   % [ ]
\begin{Bmatrix} ... \end{Bmatrix}   % { }
\begin{vmatrix} ... \end{vmatrix}   % | |（行列式）

% 分段函数（cases）
\delta_{ij} = \begin{cases}
1, & i = j \\
0, & i \neq j
\end{cases}
```

### 多行公式对齐

```latex
% align 环境（& 对齐点，\\ 换行）
\begin{align}
R^2 &= 1 - \frac{SS_{\text{res}}}{SS_{\text{tot}}} \\
    &= 1 - \frac{\sum (y_i - \hat{y}_i)^2}{\sum (y_i - \bar{y})^2}
    \label{eq:rsquared}
\end{align}

% gather 环境（居中对齐）
\begin{gather}
\bar{x} = \frac{1}{n} \sum_{i=1}^{n} x_i \\
s^2 = \frac{1}{n-1} \sum_{i=1}^{n} (x_i - \bar{x})^2
\end{gather}

% split 环境（equation 内换行，共用一个编号）
\begin{equation}
\begin{split}
\min \quad & \sum_{j=1}^{m} c_j x_j \\
\mathrm{s.t.} \quad & \sum_{j=1}^{m} a_{ij} x_j \leq b_i, \quad i = 1, \ldots, n \\
& x_j \geq 0, \quad j = 1, \ldots, m
\end{split}
\end{equation}
```

## 第三节：表格（三线表）

```latex
% 竞赛论文标配：booktabs 三线表
\begin{table}[htbp]          % h=here t=top b=bottom p=float page
\centering
\caption{各模型预测性能对比}
\label{tab:models}
\begin{tabular}{l c c c}     % l=左对齐 c=居中 r=右对齐
\toprule
\textbf{模型} & \textbf{R²} & \textbf{RMSE} & \textbf{MAE} \\
\midrule
OLS            & 0.812 & 2.34 & 1.87 \\
Ridge(α=1.0)   & 0.780 & 2.41 & 1.92 \\
LassoCV        & 0.763 & 2.52 & 2.01 \\
随机森林       & 0.848 & 1.95 & 1.45 \\
\midrule
\bottomrule
\end{tabular}
\end{table}

% 列类型
% l / c / r    左中右对齐
% p{3cm}       固定宽度，自动换行
% S[table-format=1.3]  对齐小数点（需 siunitx 宏包）
% | 加竖线（不推荐——和三线表风格冲突）
```

**表格数字按小数点对齐**（需 `\usepackage{siunitx}`）：

```latex
\begin{tabular}{l S[table-format=1.3] S[table-format=2.2]}
\toprule
模型     & {R²}   & {RMSE} \\
\midrule
OLS      & 0.812  & 2.34   \\
Ridge    & 0.780  & 2.41   \\
\bottomrule
\end{tabular}
```

## 第四节：图片

```latex
% 单图
\begin{figure}[htbp]
\centering
\includegraphics[width=0.8\textwidth]{figs/q1_残差图.png}
\caption{残差诊断图}
\label{fig:resid}
\end{figure}

% 双图并排
\begin{figure}[htbp]
\centering
\begin{minipage}{0.48\textwidth}
\centering
\includegraphics[width=\textwidth]{figs/q1_r2.png}
\caption{模型拟合结果}
\end{minipage}
\hfill
\begin{minipage}{0.48\textwidth}
\centering
\includegraphics[width=\textwidth]{figs/q1_qq.png}
\caption{残差 QQ 图}
\end{minipage}
\end{figure}

% 子图（推荐用 subcaption 宏包）
\usepackage{subcaption}
\begin{figure}[htbp]
\centering
\begin{subfigure}{0.45\textwidth}
\includegraphics[width=\textwidth]{figs/a.png}
\caption{子图 A}
\end{subfigure}
\begin{subfigure}{0.45\textwidth}
\includegraphics[width=\textwidth]{figs/b.png}
\caption{子图 B}
\end{subfigure}
\caption{整体标题}
\end{figure}
```

**图片格式**：PNG（截图/照片）、PDF（矢量图——SVG 转 PDF）、EPS。数学建模推荐用 PDF 矢量图（不会模糊）。

## 第五节：参考文献

```latex
% 方式一：手动 \bibitem（简单，竞赛够用）
\begin{thebibliography}{99}
\bibitem{jiang} 姜启源, 谢金星, 叶俊. 数学模型(第五版)[M]. 北京: 高等教育出版社, 2018.
\bibitem{si} 司守奎, 孙玺菁. 数学建模算法与应用(第三版)[M]. 北京: 国防工业出版社, 2021.
\bibitem{ridge} Hoerl A E, Kennard R W. Ridge regression: Biased estimation for nonorthogonal problems[J]. Technometrics, 1970, 12(1): 55-67.
\end{thebibliography}

% 文中引用
...如文献\cite{jiang}所述...
...已有研究\cite{ridge,si}表明...

% 方式二：BibTeX（大型文档推荐）
% 1. 建 refs.bib 文件
% 2. \bibliographystyle{plain}  \bibliography{refs}
```

## 第六节：常用文本命令

```latex
% 章节
\section{问题重述}
\subsection{问题一}
\subsubsection{模型建立}

% 加粗/斜体
\textbf{加粗} \textit{斜体} \texttt{等宽字体}

% 列表
\begin{itemize}
\item 第一项
\item 第二项
\end{itemize}

\begin{enumerate}
\item 步骤一
\item 步骤二
\end{enumerate}

% 脚注
这个结论已被证实\footnote{详见文献[3]的推导过程。}

% 引用
如式\eqref{eq:ols}所示... 如表\ref{tab:models}所示... 如图\ref{fig:resid}所示...
```

## 第七节：算法伪代码

```latex
% 需要 algorithmicx + algpseudocode 宏包
\begin{algorithm}[htbp]
\caption{粒子群优化算法 (PSO)}
\label{alg:pso}
\begin{algorithmic}[1]   % [1] = 每行编号
\State \textbf{输入}：目标函数 $f(x)$，边界 $\mathbf{lb},\mathbf{ub}$
\State \textbf{输出}：最优解 $\mathbf{x}^*$，最优值 $f^*$
\State
\State 初始化种群 $\mathbf{X}$，速度 $\mathbf{V}$
\State 计算各粒子的适应度 $f(\mathbf{x}_i)$
\State \textbf{for} $t = 1$ \textbf{to} $T_{\max}$ \textbf{do}
\State \quad 更新个体最优 $pbest$ 和群体最优 $gbest$
\State \quad \textbf{for} 每个粒子 $i$ \textbf{do}
\State \quad \quad $\mathbf{v}_i \gets \omega\mathbf{v}_i + c_1r_1(pbest_i-\mathbf{x}_i) + c_2r_2(gbest-\mathbf{x}_i)$
\State \quad \quad $\mathbf{x}_i \gets \mathbf{x}_i + \mathbf{v}_i$
\State \quad \textbf{end for}
\State \textbf{end for}
\State \textbf{return} $gbest$, $f(gbest)$
\end{algorithmic}
\end{algorithm}
```

## 第八节：数学论文常用写法

```latex
% 统计量
$R^2$ \quad $R^2_{\text{adj}}$ \quad $p\text{-值}$ \quad $\chi^2$
$\lambda_{\max}$ \quad $\bar{x}$ \quad $\hat{y}$

% 上下标文字
SS_{\text{res}} \quad SS_{\text{tot}}
R^2_{\text{adj}} \quad E_{\text{in}}

% 向量/矩阵（惯用加粗）
\mathbf{X} \quad \boldsymbol{\beta} \quad \mathbf{1}
\tilde{x} \quad \hat{\mu} \quad \bar{y}

% 分布
X \sim N(\mu, \sigma^2) \quad Y \sim \chi^2(k) \quad Z \sim U(0, 1)
```

## 第九节：间距与微调

```latex
% 水平间距
x\,y \quad x\:y \quad x\;y \quad x\!y \quad x \ y \quad x \quad y

% 虚位（phantom——对齐神器）
\hat{\beta} = X^{\phantom{-1}} y   % 给 X 上面的空位留空间

% 换行不换页
\\[6pt]    % 换行 + 6pt 额外间距

% 强制换页
\newpage \clearpage

% 注释
% 这是注释，不会被编译进 PDF
```

## 第十节：常见坑点

| 坑 | 解决 |
|----|------|
| 中文编译报错 | `\usepackage[UTF8]{ctex}` 或直接用 XeLaTeX 编译 |
| 下划线 `_` 报错 | 数学模式下用 `_` | 文本模式用 `\_` |
| 大括号 `{}` 不显示 | `\{` 和 `\}` 转义 |
| 百分号 `%` 不显示 | `\%` 转义 |
| 公式太长超出页面 | 用 `split` / `multline` 环境换行 |
| 表格太宽 | 用 `\small`、`\footnotesize` 缩小字体 或 `tabularx` |
| 图片不显示 | 路径用 `/`，不用 `\`；文件名不要含中文 |
| `\label` 引用显示 `??` | 编译两遍——第一遍写 `.aux`，第二遍才能读 |
| 段首缩进消失了 | 不要在段落间空行但中间又没文字——空行即新段落 |
| 公式里英文单词当变量 | 用 `\text{...}` 或 `\mathrm{...}` 包起来 |
| 参考文献格式混乱 | 竞赛直接用 `thebibliography`，格式查国标 GB/T 7714 |

## 竞赛论文完整宏包清单

```latex
\documentclass[12pt,a4paper]{article}
\usepackage[UTF8]{ctex}                    % 中文
\usepackage{amsmath,amssymb}               % 数学
\usepackage{graphicx}                      % 图片
\usepackage{booktabs}                      % 三线表
\usepackage{siunitx}                       % 单位 + 数字对齐
\usepackage{geometry}                      % 页面边距
\geometry{margin=2.5cm}
\usepackage{hyperref}                      % 超链接
\usepackage{algorithm,algorithmicx,algpseudocode}    % 伪代码
\usepackage{listings}                      % 代码块
\usepackage{xcolor}                        % 颜色
\usepackage[sort&compress]{natbib}         % 参考文献
\usepackage{float}                         % H 定位符（强制放这里）
\usepackage{subcaption}                    % 子图
\usepackage{multirow}                      % 表格合并行
\linespread{1.3}                           % 1.3 倍行距
\setlength{\parindent}{2em}                % 段首缩进 2 字符
```

## 相关笔记

- [[论文写作/摘要写作模板]] — 摘要写作模板
- [[论文写作/论文图表设计规范]] — 图表格式规范
- [[数学建模索引]] — 知识库导航
