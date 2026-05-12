# rebuild-index.sh + TechLog 命名 实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 创建 rebuild-index.sh 脚本自动重建所有分类 _index.md，并将项目更名为 TechLog。

**Architecture:** 一个独立的 Bash 脚本，遍历分类目录、解析条目 frontmatter、覆盖写入 _index.md。CLAUDE.md 标题更新为项目名。

**Tech Stack:** Bash, sed

---

### Task 1: 创建 rebuild-index.sh

**Files:**
- Create: `scripts/rebuild-index.sh`

- [ ] **Step 1: 写入脚本文件**

```bash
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
```

- [ ] **Step 2: 添加可执行权限**

```bash
chmod +x scripts/rebuild-index.sh
```

- [ ] **Step 3: 验证 — 运行脚本并检查输出**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki
bash scripts/rebuild-index.sh
```

Expected: 输出显示重建 `infrastructure/_index.md (1 条)`，共重建 1 个索引文件。

- [ ] **Step 4: 验证 — 确认 infrastructure/_index.md 内容正确**

```bash
cat infrastructure/_index.md
```

Expected:

```
# infrastructure 分类索引

| 条目 | 标签 | 严重程度 | 状态 | 日期 |
|------|------|----------|------|------|
| [K8s 集群 Pod OOM Kill 排查](k8s-pod-oom-kill.md) | kubernetes, oom, 内存, 故障排查 | high | resolved | 2026-05-12 |
```

- [ ] **Step 5: 验证 — 脚本对空分类目录也能正常处理**

```bash
# database 目录当前无条目，脚本应生成仅含表头的索引
cat database/_index.md
```

Expected: 仅含表头和列头，无数据行。

---

### Task 2: 更新项目名称为 TechLog

**Files:**
- Modify: `CLAUDE.md:1-3`

- [ ] **Step 1: 更新 CLAUDE.md 标题和描述**

将第 1 行 `# 技术知识库` 改为 `# TechLog`，第 3 行加入项目名。

```diff
- # 技术知识库
+ # TechLog

- 本目录是一个结构化的技术知识库，记录软件工程和系统运维中的具体事件、分析过程和应对方案。
+ TechLog — 结构化技术知识库，记录软件工程和系统运维中的具体事件、分析过程和应对方案。
```

- [ ] **Step 2: 验证**

```bash
head -3 CLAUDE.md
```

Expected:

```
# TechLog

TechLog — 结构化技术知识库，记录软件工程和系统运维中的具体事件、分析过程和应对方案。
```
