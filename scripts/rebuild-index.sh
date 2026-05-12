#!/usr/bin/env bash
set -euo pipefail

WIKI_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== 重建所有分类索引 ==="

rebuild_count=0

for category_dir in "$WIKI_ROOT"/*/; do
    name=$(basename "$category_dir")
    case "$name" in templates|scripts|docs) continue ;; esac

    index_file="$category_dir/_index.md"

    # 写入表头
    cat > "$index_file" << MDEOF
# $name 分类索引

| 条目 | 标签 | 严重程度 | 状态 | 日期 |
|------|------|----------|------|------|
MDEOF

    entry_count=0
    for entry in "$category_dir"*.md; do
        [ -f "$entry" ] || continue
        entry_slug=$(basename "$entry")
        [ "$entry_slug" = "_index.md" ] && continue

        # 提取 frontmatter（第一个 --- 到 --- 之间的内容）
        fm=$(sed -n '/^---$/,/^---$/p' "$entry")

        # 解析 title：支持双引号和单引号，回退为文件名
        title=$(echo "$fm" | sed -n 's/^title: *"\(.*\)"$/\1/p' | head -1)
        [ -z "$title" ] && title=$(echo "$fm" | sed -n "s/^title: *'\(.*\)'$/\1/p" | head -1)
        [ -z "$title" ] && title="$entry_slug"

        # 解析其他字段
        severity=$(echo "$fm" | sed -n 's/^severity: *\(.*\)$/\1/p' | head -1)
        status=$(echo "$fm" | sed -n 's/^status: *\(.*\)$/\1/p' | head -1)
        date_str=$(echo "$fm" | sed -n 's/^date: *\(.*\)$/\1/p' | head -1)

        # 解析 tags JSON 数组 → 逗号分隔字符串
        tags_raw=$(echo "$fm" | sed -n 's/^tags: *\[\(.*\)\]$/\1/p' | head -1)
        tags=""
        if [ -n "$tags_raw" ]; then
            tags=$(echo "$tags_raw" | sed 's/"//g' | sed "s/'//g" | sed 's/, */, /g' | xargs)
        fi

        echo "| [$title]($entry_slug) | $tags | $severity | $status | $date_str |" >> "$index_file"
        entry_count=$((entry_count + 1))
    done

    echo "  $index_file ($entry_count 条)"
    rebuild_count=$((rebuild_count + 1))
done

echo ""
echo "完成，共重建 $rebuild_count 个索引文件。"
