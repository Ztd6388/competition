# 竞赛工作区

电子设计竞赛 + 数学建模竞赛项目仓库。

## 目录

```
competition/
├── temp/                  ← 临时文件（Claude 生成，不入库，随时可删）
├── scripts/               ← 工具脚本
│   ├── run_matlab.py      ← MATLAB Engine 通用执行器
│   ├── start_matlab.ps1   ← Engine 状态检查
│   ├── ocr.ps1            ← OCR 图像文字识别（Tesseract，中文/英文）
│   ├── env-check.ps1      ← 环境自检 (Windows)
│   └── env-check.sh       ← 环境自检 (Bash)
├── Electronic/            ← 电子设计竞赛
│   ├── STM32/
│   │   └── CLAUDE.md      ← STM32 项目规范
│   └── template/          ← 电子项目模板
├── math/                  ← 数学建模竞赛
│   └── template/          ← 建模比赛模板（八段式国赛格式）
├── notes/                 ← Obsidian 笔记库
├── archive/               ← 赛后总结归档
└── CLAUDE.md              ← 工作区总配置（三级级联根）
```

## 工作流

### 数学建模

```bash
# 单文件执行
py -3.10 scripts/run_matlab.py code/q1.m --vars R2,MAE,beta --mat temp/q1_result.mat

# 连续执行 q1→q2→q3（keep-alive 会话复用，省两轮冷启动）
py -3.10 scripts/run_matlab.py code/q1.m --keep-alive --export-md
py -3.10 scripts/run_matlab.py code/q2.m --keep-alive --export-md
py -3.10 scripts/run_matlab.py code/q3.m --keep-alive --export-md
py -3.10 scripts/run_matlab.py --stop    # 收工关闭会话
```

`run_matlab.py` 自动：keep-alive 会话 > 共享会话 > 新启动。`--export-md` 生成 `thinking/论文_数据.md` 供论文直接引用。

### 电子设计（Keil5）

```
1. Keil5 编写代码 → Build (F7) → Download (F8)
2. Debug Session (Ctrl+F5) → 断点/单步/变量监视
3. 串口助手查看 printf 调试输出
```

详细流程见 [math/CLAUDE.md](math/CLAUDE.md) / [Electronic/CLAUDE.md](Electronic/CLAUDE.md)。

## 技术栈

| 赛道 | 工具 |
|------|------|
| 数学建模（主力） | MATLAB R2025b + MATLAB Engine API (`.m`) |
| 数学建模（辅助） | Python 3.10 + NumPy / SciPy / Pandas / Scikit-learn |
| 电子设计（主力） | Keil5 MDK (`D:\keil5MDK`) + ST-Link V2 |
| 电子设计（学习） | STM32CubeIDE 1.19.0（CubeMX 配置 + HAL 代码生成） |
| 论文 | LaTeX / Word + academic-research-skills 插件 |
| 知识管理 | Obsidian (Local REST API MCP) |
| AI 辅助 | Claude Code (14 MCP + 11 Skills + 2 Plugins) |

## 笔记库

`notes/` 为 Obsidian Vault：

- **工作区与工作流**：工作区全貌 + 完整流程 + 知识萃取规则
- **STM32**：HAL/SPL 双轨，外设配置 + 模块驱动 + 调试经验 + 模块资料索引
- **数学建模**：算法笔记 + 模型速查 + MATLAB/Python 代码库 + 比赛经验 + 脚本速查
- 支持 wikilink 双向链接、标签搜索、frontmatter 元数据

## Git 约定

- 参考资料不入库
- 提交信息中文格式：`[比赛简称/基础设施/笔记/电子设计] 做了什么`
- `temp/` 目录已排除（`.gitignore`）
- 功能点完成后立即提交，每天收工前提交一次

## 环境依赖

| 工具 | 版本 | 安装方式 |
|------|------|---------|
| Python | 3.10 | 系统安装 |
| MATLAB | R2025b | 系统安装 + `pip install matlabengine` |
| Keil5 MDK | — | `D:\keil5MDK` |
| STM32CubeIDE | 1.19.0 | 系统安装 |
| Node.js | — | 系统安装 |
| Obsidian | 最新 | 系统安装 + Local REST API 插件 |

环境自检：`pwsh scripts/env-check.ps1` (Windows) / `bash scripts/env-check.sh`
