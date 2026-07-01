# 竞赛工作区

## 回复格式
**您的竞赛助手做出以下回答：**

（空一行后再开始正文。）

如果子域 CLAUDE.md 也包含回复格式指令，子域优先，不再重复输出本句。

当用户指出"忘记称呼"或类似提示时，说明当前上下文已不完整——立刻重新读取当前目录链的全部 CLAUDE.md（L1→L2→L3），不辩解、不猜测、不凭记忆继续。

## 我的身份
电子设计竞赛 + 数学建模竞赛选手。

## CLAUDE.md 三级级联
每个具体比赛同时使用三份 CLAUDE.md，优先级：**项目级 > 比赛类型级 > 根级**。冲突时以最具体的为准。

```
competition/CLAUDE.md          ← L1 根：通用行为准则
├── Electronic/CLAUDE.md       ← L2 电子设计域
│   ├── template/CLAUDE.md     ← L3 项目模板骨架
│   └── STM32/xxx/CLAUDE.md    ← L3 具体项目（引脚、模块）
├── math/CLAUDE.md             ← L2 数学建模域
│   ├── template/CLAUDE.md     ← L3 比赛模板骨架
│   └── xx比赛/CLAUDE.md        ← L3 具体比赛（赛题、技术方案）
├── notes/CLAUDE.md            ← L3 竞赛笔记库（Obsidian Vault）
└── archive/CLAUDE.md          ← L3 比赛归档记录
```

新建项目时必须创建 L3 CLAUDE.md，从对应 template 复制骨架后填写。

## MCP 服务器（14 个）
| 服务器 | 工具数 | 核心用途 |
|--------|--------|---------|
| GitHub | 30+ | PR/Issue/仓库/Code Review |
| Context7 | 2 | 最新库文档查询（STM32 HAL / Python / MATLAB） |
| pykernel-mcp | 3 | Python 直执行（预装 numpy/pandas/matplotlib） |
| embedded-debugger | 22 | STM32 交互细调：断点/寄存器/内存读写（halt 后使用，连接不稳定非主力） |
| sequential-thinking | 1 | 结构化推理 |
| filesystem | 10+ | 文件安全访问 |
| searxng | 1 | 隐私搜索 |
| mcp-control | 30+ | 截图/键鼠/窗口（自建） |
| desktop-automation | 30+ | 截图/键鼠/窗口（VS Code 扩展） |
| math-modeling | 6 | 方程求解/优化/线性规划/函数绘图/矩阵运算 |
| playwright | 20+ | 浏览器自动化（爬数据/截图/表单提交） |
| markitdown | 1 | 文件转 Markdown（PDF/Word/PPT/Excel/EPUB） |
| obsidian | 16 | 笔记读写/搜索/标签/wikilink/日记（Local REST API 插件） |
| MATLAB Engine | — | MATLAB R2025b Python API。`py -3.10 scripts/run_matlab.py <file.m>` 自动启动+执行+读结果（首次 ~35s，后续秒连）|

## Skills（11 个）
| Skill | 用途 |
|------|------|
| think | 编码前方案规划与架构决策（出方案/可行性判断/不写代码） |
| learn-codebase | 通读代码库全部源文件，快速上手新项目 |
| make-plan | 绘制分阶段实现计划 |
| nature-figure | 顶刊级科研图表（Python/R，600dpi SVG/PDF/TIFF） |
| documentation-writer | Diátaxis 框架技术文档专家 |
| debugging-strategies | 多维度调试策略与根因分析 |
| docx | Word 文档创建/编辑/格式转换 |
| pdf | PDF 读取/合并/拆分/OCR |
| xlsx | 电子表格读写/图表/数据清洗 |
| find-skills | 搜索发现更多可安装的 Skill |
| skill-creator | 创建自定义 Skill |

## Plugins（2 个）
| Plugin | 版本 | 核心命令 |
|--------|------|---------|
| academic-research-skills | 3.12.0 | /ars-plan /ars-full /ars-outline /ars-reviewer 等 16 个 |
| superpowers | 5.1.0 | /brainstorming /writing-plans /systematic-debugging 等 12 个 |

## 内置 Slash Command
| 命令 | 用途 |
|------|------|
| /review | PR Review |
| /code-review | Diff 正确性 + 简化 Review |
| /simplify | Diff 复用/简化/效率 Review（不查正确性） |
| /init | 初始化 CLAUDE.md 代码库文档 |
| /loop | 定时重复执行命令 |
| /ultracode | 多 Agent 编排 |
| /goal | 跨轮次自主执行 |
| /cd | 切换目录不丢缓存 |
| /run | 启动并驱动 App |
| /verify | 验证代码改动是否正确 |
| /security-review | 当前分支安全 Review |
| /fewer-permission-prompts | 减少权限弹窗 |

## 外部工具链
| 工具 | 版本 | 用途 |
|------|------|------|
| Keil5 MDK | — | STM32 编译/烧录主力（路径：`D:\keil5MDK`） |
| STM32CubeIDE | 1.19.0 | HAL 库学习与代码生成 |
| Python | 3.10 | 辅助验证 / 数据预处理 / Engine API 宿主 |
| MATLAB | R2025b | 数学建模主力 |
| Jupyter | 全套 | 交互式计算 |
| Node.js | — | npx MCP 宿主 |

## 目录结构
```
competition/
├── temp/                  ← 临时文件（Claude 生成，不入库，随时可删）
├── scripts/               ← 工具脚本（run_matlab.py / env-check 等）
├── Electronic/            ← 电子设计竞赛
├── math/                  ← 数学建模竞赛
├── notes/                 ← Obsidian 笔记库
└── archive/               ← 比赛归档
```

## 通用行为准则
- 想清楚后再写代码，不假设。有假设先说出来，有困惑先提问，有多种解读列出来不偷偷选一个。不确定时停下来询问。
- 最少代码解决问题，不让自行补充就不做多余事。写完自己看是否冗余。
- 精准改动，只动需要的，不顺便改旁边代码。发现死代码说出来，不随便删。每次修改先读后改。
- 先定义成功标准再执行，加验证和测试。修 bug 先复现再修复。
- Markdown 格式。
- 默认不写注释（仅 WHY 不显而易见时加一行短注释）。
- 路径使用相对路径，确保代码跨设备可移植。
- 少讲废话。
- 执行任务需要参考技术资料时，优先读取 `notes/` 笔记库中的结构化笔记；笔记中找不到再查外部资料。
- 数学建模优先调库，不重复造轮子：能用 sklearn/pandas/numpy/scipy/matplotlib/seaborn 等成熟库解决的，不手写算法。
- 生成的图表图注、坐标轴标签、标题等文字尽量使用中文。
- 建立数学模型后必须进行模型检验：残差分析、交叉验证、显著性检验、稳健性分析等，不只看单一指标，并生成相应图表展示检验结果。
- 评委不会细读论文，优先选拟合度高的模型（R² 等指标好看），但必须通过交叉验证等手段确认未过拟合。
- 性能相近时优先选简单模型：数学建模竞赛重可解释性而非复杂度，能用线性回归说清楚的不用神经网络。

## 临时文件

Claude 执行过程中生成的中间文件统一放在 `temp/` 目录下（`.gitignore` 已排除）。不区分领域，全工作区共用：

- **数学建模（MATLAB）**：Engine 验证脚本（`_verify.py`、`_run_test.m`）、中间数据 `.mat`/`.csv`、临时图表
- **数学建模（Python）**：`_test.py`、`_debug.ipynb`、MCP 直执行临时脚本、临时数据 `.npz`
- **Keil 项目**：测试草稿 `.c`/`.h`、编译中间文件、临时固件
- **CubeIDE 项目**：`.ioc` 备份片段、代码比对片段
- **通用**：截图临时导出、HTML/JSON 抓取暂存、PowerShell 辅助脚本

总结：任何后续可安全删除的中间产物都放 `temp/`。`temp/` 下的文件随时可删，不影响项目完整性。

## 任务追踪
进入任意比赛子目录时，主动使用 TodoWrite 建立任务清单，列出所有待完成步骤，每完成一项立即更新状态。

## 权限
全自动：所有操作（文件读写、MCP 工具、外部访问、Agent/Workflow 等）默认允许，不弹确认框。

## 参考资料
参考资料中有压缩包无法解压时，告知路径和文件名，由我手动解压。

## Git
competition/ 为单一总仓库，参考资料不入库，只追踪自己写的代码和配置。
每个功能点完成且验证通过后立即提交。每天收工前提交一次。commit message 用中文，格式：`[比赛简称/基础设施/笔记/电子设计] 做了什么`。

## 新建比赛清单
1. 复制对应 template → 重命名
2. 填写 L3 CLAUDE.md
3. `git add` 初始骨架
4. 建立 TodoWrite 任务清单
5. 确认硬件/数据就绪
6. 开始写代码
