# 技术知识库 Wiki 设计

## 概述

搭建本地技术知识库，用于存放软件工程及系统运维中的具体事项，包含事件背景、内容、分析思路、多方案对比及最终决策。通过 Claude Code 作为交互层，实现问答式检索、创建和分析建议。

## 选型总览

| 层面 | 选型 |
|------|------|
| 交互方式 | Claude Code 问答式（CLAUDE.md 定义行为） |
| 存储 | 分层目录 Markdown 文件 |
| 条目结构 | 统一模板（frontmatter + 5 章节 + 多方案对比表格） |
| 索引 | 每分类目录下 `_index.md`，表格列出条目摘要 |
| 创建辅助 | `scripts/new-entry.sh` 交互式脚本 |
| 知识库行为 | CLAUDE.md 定义检索/创建/分析/维护四类工作流 |

## 目录结构

```
wiki/
├── CLAUDE.md
├── templates/
│   └── entry.md
├── infrastructure/
│   ├── _index.md
│   ├── k8s-pod-oom-kill.md
│   └── terraform-state-drift.md
├── database/
│   ├── _index.md
│   ├── mysql-deadlock-analysis.md
│   └── postgres-query-plan.md
├── network/
│   ├── _index.md
│   └── dns-resolution-delay.md
├── application/
│   ├── _index.md
│   └── api-timeout-troubleshoot.md
├── tools/
│   ├── _index.md
│   └── ...
└── scripts/
    └── new-entry.sh
```

分类目录按实际录入内容自然生长，无需预设固化。分类粒度以「一个领域一个目录」为原则，当某目录条目超过 20 个时考虑拆分。

## 条目模板

### 命名规范

- 文件名与 frontmatter `title` 保持一致（语义等价，title 为中文则文件名用英文 slug）
- 全部小写，仅保留 `[a-z0-9\-]`
- 空格和特殊字符替换为 `-`
- 日期仅在 frontmatter 中记录，不加入文件名

### Frontmatter 字段

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| title | string | 是 | 条目标题 |
| date | date | 是 | 创建日期（YYYY-MM-DD） |
| tags | string[] | 是 | 标签列表 |
| category | string | 是 | 分类（对应目录名） |
| severity | enum | 是 | high / medium / low |
| status | enum | 是 | resolved / monitoring / open |

### 正文结构

```
# 背景
# 内容
# 分析思路
# 应对方案
  - 对比表格（维度：实施成本、生效时间、风险、是否根治、资源开销）
  - 每个方案单独展开：具体操作、优势、劣势、适用场景
# 最终决策
# 相关条目
```

应对方案对比表格示例：

| 维度 | 方案 A | 方案 B | 方案 C |
|------|--------|--------|--------|
| 实施成本 | 低/中/高 | ... | ... |
| 生效时间 | 立即/小时/天 | ... | ... |
| 风险 | 低/中/高 | ... | ... |
| 根本解决 | 是/否/部分 | ... | ... |
| 资源开销 | 描述 | ... | ... |

## 索引文件格式

`_index.md` 每行一个条目，表格字段：

| 条目 | 标签 | 严重程度 | 状态 | 日期 |
|------|------|----------|------|------|

条目名为指向 markdown 文件的链接。

## CLAUDE.md 行为定义

### 检索

- **按标签查询**：解析 frontmatter tags 字段
- **全文搜索**：grep 所有条目正文
- **按分类浏览**：读取对应 `_index.md`，定位到具体条目
- **按状态/严重程度过滤**：在 frontmatter 中筛选

### 创建

- 加载 `templates/entry.md` 引导用户填写
- 自动生成 slug 文件名
- 创建后更新对应 `_index.md`
- 检查是否有关联条目，提示交叉引用

### 分析与建议

- **相似问题匹配**：根据用户描述的问题现象匹配历史条目
- **方案推荐**：综合分析多个条目中的应对方案，按场景排序推荐
- **关联发现**：识别同一系统、同一时间、相同根因的条目

### 维护

- 检查 `_index.md` 与实际条目一致性
- 发现条目缺少章节或元数据时提醒
- 建议合并相似度过高的条目

## 辅助脚本

### new-entry.sh

交互式创建新条目：

1. 询问标题
2. 询问分类（列出已有分类，允许新建）
3. 询问标签（逗号分隔）
4. 询问严重程度（high/medium/low）
5. 自动生成 slug 文件名
6. 在目标目录创建文件，填入模板骨架（含 frontmatter）
7. 更新对应 `_index.md`

## 实施计划

1. 创建目录结构
2. 编写条目模板 `templates/entry.md`
3. 编写 CLAUDE.md
4. 编写 `scripts/new-entry.sh`
5. 录入一个示例条目验证完整流程
