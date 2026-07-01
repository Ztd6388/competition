# 竞赛笔记库（Obsidian Vault）

本文件为 L3（项目级），与 L1 `competition/CLAUDE.md` 同时生效。

本目录是 Obsidian 笔记仓库（Vault），通过 Obsidian Local REST API 插件的 MCP 进行管理。支持直接读写、搜索、组织笔记。

## 权限
继承 L1：所有操作默认允许。

## 连接方式
Obsidian MCP（16 工具），已配置于用户全局 `.claude.json`：
- 传输：HTTP → `http://127.0.0.1:27123/mcp/`
- 前提：Obsidian 必须打开此 Vault 并运行

## 已安装的 Obsidian 插件

| 插件                          | 对我可用  | 说明                             |
| --------------------------- | ----- | ------------------------------ |
| **Local REST API with MCP** | ✅ 核心  | MCP 16 工具直连，所有笔记操作的基础          |
| **Templater**               | ✅ 可用  | `command_execute` 调用模板批量创建笔记   |
| **Tasks**                   | ✅ 可用  | `command_execute` 创建/切换任务状态    |
| **Dataview**                | ❌ 用不到 | 用户查询用，我直接 MCP 搜索替代             |
| **Calendar**                | ❌ 用不到 | `periodic_note_get_path` 已覆盖日记 |
| **Obsidian Git**            | ❌ 冗余  | 已有 GitHub MCP + 仓库级 Git        |
| **Excalidraw**              | ❌ 用不到 | 手绘工具，非文本操作                     |
| **PDF++**                   | ❌ 用不到 | PDF 查看，内容提取用 markitdown MCP    |
| **LaTeX Suite**             | ❌ 用不到 | 编辑器加速，我直接写 LaTeX               |
| **Math+**                   | ❌ 用不到 | 数学块插入，我直接写                     |
| **Iconize**                 | ❌ 用不到 | 纯 UI 美化（文件夹图标）                 |
| **Style Settings**          | ❌ 用不到 | 纯 UI 主题配置                      |

**结论**：除 Local REST API MCP 外，Templater 和 Tasks 可通过 `command_execute` 间接利用。其余插件均为用户手动使用 Obsidian 时的辅助工具。

## Vault 结构
详见 [[Vault结构]]

## 笔记命名与结构规范
- 文件名：中文简短描述，不包含序号
- 目录名：按学科/用途分类，中文命名
- frontmatter：每篇笔记头部包含 YAML frontmatter
  ```yaml
  ---
  tags: [算法, 回归分析]
  source: "Aapmcm26204551fj/q1"
  date: 2026-06-23
  ---
  ```
- wikilink：相关笔记之间用 `[[笔记名]]` 互相链接
- 公式：LaTeX 格式，行内 `$...$`，行间 `$$...$$`

## 知识萃取规则
详见 [[知识萃取规则]]

## 助手职责
- 根据用户需求创建、编辑、删除笔记
- 调整目录结构：新建文件夹、重命名、移动笔记，保持结构清晰
- 搜索笔记内容、标签，快速定位信息
- 整理知识结构，提出目录优化建议
- 比赛结束后主动从 thinking/ 萃取通用经验，生成结构化笔记
- STM32 项目完成后，提取模块配置和调试经验到笔记库
- 维护笔记间 wikilink 关联网络
- 用户提供的新参考资料 → 阅读后整理为结构化笔记，收录到对应目录
- 执行任务需要参考时 → **优先读取笔记中的内容**，笔记中找不到再查参考资料原始文件
