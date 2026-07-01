# [比赛名称]

本文件为 L3（项目级），与 L1 `competition/CLAUDE.md` + L2 `math/CLAUDE.md` 同时生效。

## 权限
继承 L1：所有操作默认允许，读取文件直接允许，外部访问（WebFetch/WebSearch 等）直接执行，不询问。

## 基本信息
- 时间：
- 赛题：
- 队友分工：

## 技术方案
- 核心算法：
- 编程语言：MATLAB（主力）+ Python 3.10（辅助验证）
- 关键工具箱：Statistics and Machine Learning / Optimization / Curve Fitting
- 代码格式：`.m`（`%%` 分节，注释区写分析+公式，代码区写算法，MATLAB Engine 直执行）
- AI 辅助：`python scripts/run_matlab.py`（Claude 写 .m 后 Engine 自执行并读结果，Python 幕后核对数值一致性）
- 文档查询：Context7 MCP

## 文件说明
| 目录 | 内容 |
|------|------|
| data_raw/ | 原始数据 |
| data_out/ | 处理结果（格式不限） |
| code/ | MATLAB 代码（.m） |
| figs/ | 图表输出 |
| thinking/ | 思路笔记 |

## 决策记录
