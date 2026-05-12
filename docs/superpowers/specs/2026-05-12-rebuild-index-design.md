# rebuild-index.sh 设计

## 目标

自动扫描所有分类目录下的 `.md` 条目文件，解析 frontmatter 元数据，重建每个分类的 `_index.md`。

## 输入

- `WIKI_ROOT` 下所有分类子目录（排除 `templates/`、`scripts/`、`docs/`）
- 每个分类目录中的 `.md` 条目文件（排除 `_index.md`）

## 输出

- 每个分类目录的 `_index.md`，完全覆盖已有内容

## 流程

1. 遍历 `WIKI_ROOT/*/`
2. 跳过非分类目录（templates、scripts、docs）
3. 对每个分类目录：
   - 写入 `_index.md` 表头（分类标题 + 表格列头）
   - 遍历 `*.md`，跳过 `_index.md`
   - 对每个条目：解析 frontmatter 的 title、tags、severity、status、date
   - 追加表行到 `_index.md`

## Frontmatter 解析

- 用 `sed` 截取第一个 `---` 到 `---` 之间的内容
- title：支持双引号和单引号，回退为文件名
- tags：JSON 数组 `["a","b"]` → `a, b`
- severity、status、date：直接取值

## 边界处理

- 空分类目录：生成仅含表头的索引
- 字段缺失：title 回退为文件名，其余留空
- 已有 `_index.md`：完全覆盖

## 项目命名

- 名称：**TechLog**
