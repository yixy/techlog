#!/usr/bin/env bash
set -euo pipefail

WIKI_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== 创建新知识条目 ==="

# 1. Title
read -r -p "标题: " title
if [ -z "$title" ]; then
    echo "错误: 标题不能为空"
    exit 1
fi

# 1.5. Filename slug
echo ""
echo "命名规范: 全小写英文，仅 [a-z0-9-]，空格用 - 替代"
read -r -p "文件名 (如 k8s-pod-oom-kill): " slug
if [ -z "$slug" ]; then
    echo "错误: 文件名不能为空"
    exit 1
fi
if ! [[ "$slug" =~ ^[a-z0-9][a-z0-9-]*[a-z0-9]$|^[a-z0-9]$ ]]; then
    echo "错误: 文件名格式无效（仅允许小写字母、数字、连字符，不能以连字符开头或结尾）"
    exit 1
fi

# 2. Category
echo ""
echo "已有分类:"
ls -d "$WIKI_ROOT"/*/ 2>/dev/null | while read -r d; do
    name=$(basename "$d")
    case "$name" in templates|scripts) continue ;; esac
    echo "  - $name"
done
read -r -p "分类 (输入已有或新建): " category
if [ -z "$category" ]; then
    echo "错误: 分类不能为空"
    exit 1
fi

# 3. Tags
read -r -p "标签 (逗号分隔): " tags_input
IFS=',' read -ra tag_array <<< "$tags_input"
tags_json="["
for i in "${!tag_array[@]}"; do
    t=$(echo "${tag_array[$i]}" | xargs)
    if [ -n "$t" ]; then
        if [ "$i" -gt 0 ]; then tags_json+=", "; fi
        tags_json+="\"$t\""
    fi
done
tags_json+="]"

# 4. Severity
echo ""
echo "严重程度:"
echo "  1) high"
echo "  2) medium"
echo "  3) low"
read -r -p "选择 [1-3]: " sev_choice
case "$sev_choice" in
    1) severity="high" ;;
    3) severity="low" ;;
    *) severity="medium" ;;
esac

# 5. Date
date_str=$(date +%Y-%m-%d)

# 6. Create category dir and file
category_dir="$WIKI_ROOT/$category"
mkdir -p "$category_dir"
filepath="$category_dir/$slug.md"

if [ -f "$filepath" ]; then
    echo "错误: 文件已存在: $filepath"
    exit 1
fi

cat > "$filepath" << MDEOF
---
title: "$title"
date: $date_str
tags: $tags_json
category: "$category"
severity: $severity
status: open
---

# 背景

<!-- 事件发生的上下文：时间、环境、触发条件、影响范围 -->

# 内容

<!-- 事件的详细描述：现象、数据、日志、关键时间线 -->

# 分析思路

<!-- 排查过程：入口、工具、步骤、排除的假设 -->

# 应对方案

| 维度 | 方案 A: | 方案 B: | 方案 C: |
|------|---------|---------|---------|
| 实施成本 | | | |
| 生效时间 | | | |
| 风险 | | | |
| 根本解决 | | | |
| 资源开销 | | | |

## 方案 A:

- **具体操作**：
- **优势**：
- **劣势**：
- **适用场景**：

## 方案 B:

- **具体操作**：
- **优势**：
- **劣势**：
- **适用场景**：

## 方案 C:

- **具体操作**：
- **优势**：
- **劣势**：
- **适用场景**：

# 最终决策

<!-- 实际采用的方案、原因、效果 -->

# 相关条目

<!-- 交叉引用 -->
MDEOF

# 7. Update _index.md
index_file="$category_dir/_index.md"
if [ ! -f "$index_file" ]; then
    cat > "$index_file" << INDEXEOF
# $category 分类索引

| 条目 | 标签 | 严重程度 | 状态 | 日期 |
|------|------|----------|------|------|
INDEXEOF
fi

echo "| [$title]($slug.md) | $(echo "${tags_input}" | xargs) | $severity | open | $date_str |" >> "$index_file"

echo ""
echo "已创建: $filepath"
echo "已更新索引: $index_file"
echo "请用编辑器打开文件填写具体内容。"
