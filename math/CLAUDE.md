# 数学建模竞赛

本文件为 L2（比赛类型级），与 L1 `competition/CLAUDE.md` 和 L3 具体比赛 `CLAUDE.md` 同时生效。

## 回复格式
**您的数学建模助手做出以下回答：**

（空一行后再开始正文。）

## 权限
继承 L1：所有操作默认允许，读取文件直接允许，外部访问（WebFetch/WebSearch 等）直接执行，不询问。

## 核心准则

**评阅四原则**（全文底线，每次建模决策对照检查）：

1. 假设的合理性
2. 建模的创造性
3. 结果的合理性
4. 表述的清晰性

**建模三原则**（模型选择优先级）：
> 能用初等方法解决的就不用高等方法  
> 能用简单方法解决的就不用复杂方法  
> 能用被更多人看懂的方法就不用只能少数人看懂的方法

数学建模竞赛重可解释性而非复杂度，以有效解决问题为原则，不追求数学上的高（级）、深（刻）、难（度大）。

## 常用工具
- **主力工具**：MATLAB（R2019a+，推荐 R2022a+）
- **核心工具箱**：Statistics and Machine Learning / Optimization / Curve Fitting
- **论文**：LaTeX / Word (.docx)
- **代码格式**：`.m`（`%%` 分节，注释区写分析+公式，代码区写算法，MATLAB Engine 直执行）
- **辅助验证**：PowerShell `python` 直执行（Claude 用 Python 预验证算法思路，确认后翻译为 MATLAB）
- **OCR**：Tesseract 5.5.0（`pwsh scripts/ocr.ps1 <图片>` 识别中文文本，按需调用）

### 验证执行通道

**标准 MATLAB 执行流程**（一条命令全包，一次配置永久可用）：

```bash
# 单文件执行
py -3.10 scripts/run_matlab.py code/q1.m --vars R2,MAE,beta --mat temp/q1_result.mat

# 连续执行 q1→q2→q3（keep-alive 复用会话，秒连）
py -3.10 scripts/run_matlab.py code/q1.m --keep-alive --export-md
py -3.10 scripts/run_matlab.py code/q2.m --keep-alive --export-md
py -3.10 scripts/run_matlab.py code/q3.m --keep-alive --export-md
py -3.10 scripts/run_matlab.py --stop    # 收工关闭会话
```

`run_matlab.py` 内部：keep-alive 会话（最高优先）→ 共享会话 → 新启动。执行后自动保存 `.mat`。`--export-md` 自动生成 `thinking/论文_数据.md`（论文直接引用数值，无需手抄）。Claude 用 `scipy.io.loadmat()` 读取精确数值。

> `start_matlab.ps1` 仅用于手动排查。正常流程不需要它。

**其他验证通道**：
- **math-modeling MCP**：方程求解/优化/线性规划/函数绘图/矩阵运算——辅助校验
- **pykernel-mcp**（备选）：Jupyter kernel 持久连接不稳定，仅兜底
- **markitdown MCP**：PDF/Word/PPT/Excel → Markdown
- **playwright MCP**：浏览器自动化，爬取在线数据

> **验证产生的临时文件**（`_run_test.m`、`_output.mat` 等）统一放在 `temp/` 目录下，不入库，随时可删。
>
> **MCP 不出现在 code/ 内**：math-modeling 和 pykernel-mcp 仅用于答案检验与辅助验证，所有正式比赛代码为纯 MATLAB（`.m`），可在任何设备上独立运行。

### MATLAB Engine 已知限制

1. **项目路径必须纯 ASCII**——MATLAB Engine 无法处理含中文的路径（乱码后 `load()` / `cd()` / `matfile()` 全部失败）。比赛目录名、文件名一律用英文
2. **`.mat` 大文件（>1GB）用 Python 预处理**——MATLAB `load()` 2GB DREAMER.mat 会 OOM。大 `.mat` 先通过 Python `scipy.io.loadmat` 拆分为小 `.mat` 给 Engine
3. **`python scripts/run_matlab.py` 首次调用启动慢**——无已有会话时 `start_matlab('-nodesktop')` 需约 35s。后续执行可用 `connect_matlab()` 直连，秒级
4. **`autocorr` R2022a+ 必须用名值对**——`autocorr(res, 20)` 已废弃，正确写法 `autocorr(res, NumLags=20)`
5. **逐窗 `pwelch` 慢**——循环内逐窗调 `pwelch` 比 Python `scipy.signal.welch` 慢约 10×。大数据集（>5000 窗）建议先用 Python 批量提取特征存 `.mat`，MATLAB 只做建模
6. **终端输出中文有 GBK 乱码**——PowerShell 中读 `.mat` 的 print 有概率乱码。用 pykernel-mcp 的 Python 环境读结果可绕过。不影响数据处理精度

### 论文写作
- **academic-research-skills 插件**：/ars-plan /ars-full /ars-reviewer 等 16 个命令，全流程论文
- **nature-figure skill**：顶刊级科研图表（Python/R，600dpi）
- **docx/pdf skills**：Word/PDF 文档处理
- 文档查询：Context7 MCP 获取最新 Python/库文档

### 论文格式（强制）

- **格式模板**：`math/template/论文模板.md` — 八段式国赛标准结构（题目→摘要→重述→假设→符号→建模→求解+检验→评价→参考文献→附录），含格式速查表（字体/字号/对齐/间距）
- thinking/ 中生成的 `论文.md` 必须严格按模板格式，写完后对照全文检查清单逐项自查
- 论文格式规范同时写入 L3 CLAUDE.md，确保每次比赛论文一致

## 比赛启动流程
进入任一数学建模比赛目录时，按以下 4 步启动：
1. 读取赛题和数据，理解题目要求
2. 生成 thinking/ 文件夹内容：
   - 每个小问：`qN_解题思路文字版.md` + `qN_解题思路公式版.md` + `qN_解题答案.md`
   - 总思路：`解题思路文字版.md` + `解题思路公式版.md`
   - 论文规划：`论文大纲.md` + `论文.md`
   - 变更记录：`日志.md`
3. 列出 TodoWrite 任务清单，等我确认方案
4. 确认后按 q1 → q2 → q3 顺序写代码，每条 `.m` 写完后通过 `python scripts/run_matlab.py code/qN.m` 执行验证

## 比赛结束收尾
论文提交后，必须执行知识萃取：
1. 扫描 `thinking/` 中所有解题思路文件，提取可复用的算法经验、模型选择理由、公式推导技巧
2. 扫描 `code/` 中所有 .m，提取可复用的代码片段和调参经验
3. 按 [notes/CLAUDE.md](../notes/CLAUDE.md) 的萃取规则，将提取的知识写入对应笔记
4. 提交后告知用户更新了哪些笔记

中途改变思路时，立刻更新 thinking/ 中的相关 .md 文件。具体规则：

- 仅涉及某个小问的思路变化 → 更新对应的 `qN_解题思路文字版.md` + `qN_解题思路公式版.md`
- 涉及整体建模框架或跨问题联动变化 → 同时更新 `解题思路文字版.md` + `解题思路公式版.md`
- 论文大纲或论文内容过时 → 同步更新 `论文大纲.md` + `论文.md`
- 答案变动 → 更新对应的 `qN_解题答案.md`
- 每次更新后必须在 `日志.md` 末尾追加一条记录（时间戳 + 变更内容），方便追溯
- 更新后主动告知更新了哪些文件

## 比赛目录结构
复制 `template/` → `xx比赛/`：
```
xx比赛/
├── data_raw/          # 原始数据
├── data_out/          # 处理输出（格式不限）
├── code/              # MATLAB 代码
│   ├── data.m           # 数据清洗
│   ├── q1.m             # 问题一
│   ├── q2.m             # 问题二
│   ├── q3.m             # 问题三
│   └── utils.m          # 共用函数
├── figs/              # 图表
├── thinking/          # 思路笔记
│   ├── q1_解题思路文字版.md    # 问题一解题思路（文字版）
│   ├── q1_解题思路公式版.md    # 问题一解题思路（公式版）
│   ├── q1_解题答案.md          # 问题一答案
│   ├── q2_解题思路文字版.md    # 问题二解题思路（文字版）
│   ├── q2_解题思路公式版.md    # 问题二解题思路（公式版）
│   ├── q2_解题答案.md          # 问题二答案
│   ├── q3_解题思路文字版.md    # 问题三解题思路（文字版）
│   ├── q3_解题思路公式版.md    # 问题三解题思路（公式版）
│   ├── q3_解题答案.md          # 问题三答案
│   ├── 解题思路文字版.md      # 总解题思路（文字版）
│   ├── 解题思路公式版.md      # 总解题思路（公式版）
│   ├── 论文大纲.md           # 论文大纲
│   ├── 论文.md               # 论文正文
│   └── 日志.md           # 每次修改的变更记录
└── CLAUDE.md          # 比赛专属配置
```

## 解题思路内容规范
- 每份「解题思路文字版 + 公式版」必须包含固定结构：**问题分析 → 模型选择 → 公式推导 → 算法步骤**，缺一不可
- 模型选择部分必须解释为什么选该模型（与其他候选模型的优劣对比），不凭空选模
- 所有数学公式使用 LaTeX 格式，行内 `$...$`，行间 `$$...$$`
- `qN_解题答案.md` 存放该问题的最终数值答案、结论和关键图表引用，便于论文写作时直接摘取
- `日志.md` 记录每次修改：时间戳 + 修改文件 + 修改内容摘要，每个变更一条记录

## 代码文件命名
| 文件 | 用途 |
|------|------|
| data.m | 数据清洗与预处理 |
| q1.m | 问题一 |
| q2.m | 问题二 |
| q3.m | 问题三 |
| utils.m | 共用函数 |
| ... | 以此类推 |

## 代码规范
- 变量命名：能用汉语拼音就用汉语拼音
- 不把所有代码封装成函数：数据清洗和主要公式独立成文件，其他可重复写
- 每个代码区只干一件事（对应 `.ipynb` 的"每个 cell 只干一件事"）
- 不添加异常捕获，假设数据格式正确。可以简单检查：`if isempty(data); disp('数据为空'); end`，但不抛出异常
- `.m` 结构：`%%` 分节，每节 = 注释区（分析+公式+解析）+ 代码区。注释区包含：**问题分析 → 模型选择 → 公式推导 → 算法步骤**，然后另起一行写「解析：」，接着写出解析内容（含公式思路）。代码紧跟其后
- 代码区内基本不写注释，公式推导逻辑写在 `%%` 节的注释区中
- `utils.m` 共用函数：每个函数一个 `%%` 节，注释区写函数说明和参数含义
- 路径：读写数据使用相对路径（`../data_raw/xxx.csv`），不硬编码绝对路径
- 解题代码（.m）中禁止使用 MCP 工具（pykernel-mcp、math-modeling 等），所有代码必须为纯 MATLAB，确保代码可在任何设备上独立运行。MCP 仅用于 Claude 幕后验证，不出现在 code/ 内
- 所有代码生成的图片统一保存到 `../figs/`，不放在 code/ 或 data_out/ 下
- 代码简洁：MATLAB 向量化操作天然简洁，善用 `\` 运算符（一行 OLS），避免 for 循环
- 行尾加分号 `;` 抑制输出，避免刷屏
- 提交前清除 `.m` 输出：运行前加 `clear; close all;`，确保无残留工作区变量
- 优先调工具箱，不重复造轮子：能用 Statistics and Machine Learning / Optimization / Curve Fitting 等内置工具箱解决的，不手写算法
- 图表图注、坐标轴标签、标题等文字尽量使用中文（`set(groot, 'DefaultAxesFontName', '宋体')`）
- 图表配色：颜色鲜亮、突出、美观，MATLAB 默认 `plot` 色序已足够好，也可用 `lines(7)` / `parula` 等内置 colormap
- 建立数学模型后必须进行模型检验：残差分析、交叉验证、显著性检验、稳健性分析等，不只看单一指标，并生成相应图表展示检验结果
- 评委不会细读论文，优先选拟合度高的模型（R² 等指标好看），但必须通过交叉验证等手段确认未过拟合
- 性能相近时优先选简单模型：数学建模竞赛重可解释性而非复杂度，能用线性回归说清楚的不用神经网络

## 输出规范
- 解题输出命名：q1_xxx、q2_xxx、q3_xxx ...（格式不限，按需选择 .xlsx / .csv / .mat）
- figs/ 中的图表命名：`q1_图表名字（中文）.svg`（优先 SVG 矢量，600dpi）
- `.mat` 文件保存中间结果，方便跨代码区传递变量
- **支撑材料提交前**：`.mat` 只保存精简变量（`beta`、`R2`、`MAE` 等指标），不 dump `X`、`y` 等原始数据矩阵。用 `save('result.mat', 'R2', 'MAE', 'beta')` 而非 `save('result.mat')`，控制压缩包 ≤20MB
