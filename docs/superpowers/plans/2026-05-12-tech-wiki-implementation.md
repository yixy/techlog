# 技术知识库 Wiki 实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 创建结构化技术知识库，包含条目模板、CLAUDE.md 交互定义、辅助脚本，并通过示例条目验证完整流程。

**Architecture:** 项目根目录即 wiki 根目录，CLAUDE.md 在根目录定义行为。分类子目录按领域存放 Markdown 条目，templates/ 存放模板，scripts/ 存放辅助脚本。每个分类目录含 _index.md 索引。

**Tech Stack:** Markdown (条目存储), Bash (辅助脚本), Claude Code (交互层)

**Files:**
- Create: `CLAUDE.md`
- Create: `templates/entry.md`
- Create: `scripts/new-entry.sh`
- Create: `infrastructure/_index.md` (via script)

---

### Task 1: 初始化 Git 仓库和目录结构

**Files:**
- Create: 多个空目录

- [ ] **Step 1: 初始化 git 仓库**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki && git init
```
Expected: `Initialized empty Git repository in ...`

- [ ] **Step 2: 创建目录结构**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki && mkdir -p templates scripts infrastructure database network application tools
```
Expected: no output, exit 0

- [ ] **Step 3: 创建 .gitignore**

Write `.gitignore`:
```
.DS_Store
```

- [ ] **Step 4: 提交**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki && git add -A && git commit -m "$(cat <<'EOF'
chore: init repo with directory structure

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```
Expected: commit succeeds

---

### Task 2: 编写条目模板

**Files:**
- Create: `templates/entry.md`

- [ ] **Step 1: 创建模板文件**

Write `templates/entry.md`:
```markdown
---
title: ""
date: YYYY-MM-DD
tags: []
category: ""
severity: medium
status: open
---

# 背景

<!-- 事件发生的上下文：时间、环境、触发条件、影响范围 -->

# 内容

<!-- 事件的详细描述：现象、数据、日志、关键时间线 -->

# 分析思路

<!-- 排查过程：入口、工具、步骤、排除的假设 -->

# 应对方案

<!-- 各方案对比表格 -->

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

<!-- 交叉引用：文件路径或未来链接 -->
```

- [ ] **Step 2: 提交**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki && git add templates/entry.md && git commit -m "$(cat <<'EOF'
feat: add entry template

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```
Expected: commit succeeds

---

### Task 3: 编写 CLAUDE.md

**Files:**
- Create: `CLAUDE.md`

- [ ] **Step 1: 创建 CLAUDE.md**

Write `CLAUDE.md`:
```markdown
# 技术知识库

本目录是一个结构化的技术知识库，记录软件工程和系统运维中的具体事件、分析过程和应对方案。

## 目录结构

- `infrastructure/` — 基础设施（K8s、Terraform、服务器等）
- `database/` — 数据库（MySQL、PostgreSQL、Redis 等）
- `network/` — 网络（DNS、TCP/IP、CDN 等）
- `application/` — 应用层（API、业务逻辑、框架等）
- `tools/` — 工具链（CI/CD、监控、日志等）
- `templates/` — 条目模板
- `scripts/` — 辅助脚本

## 条目规范

每个条目以 Markdown 文件存放在对应分类目录中，包含：

- **Frontmatter 元数据**：title、date、tags、category、severity、status
- **标准章节**：背景、内容、分析思路、应对方案（多方案对比表格）、最终决策、相关条目
- **命名规范**：文件名与 title 语义一致，全小写英文 slug，仅 `[a-z0-9\-]`，空格和特殊字符用 `-` 替代

## 我的角色

### 1. 检索

当用户在本目录提问时：
- **按标签查询**：grep 所有条目的 frontmatter tags 字段进行匹配
- **全文搜索**：在所有条目正文中进行文本匹配
- **按分类浏览**：读取对应分类的 `_index.md`，再定位到具体条目
- **按状态/严重程度过滤**：在 frontmatter 中筛选 status 和 severity 字段

### 2. 创建新条目

当用户要求记录新事项时：
1. 加载 `templates/entry.md`，引导用户逐章节填写
2. 自动根据 title 生成符合命名规范的文件名（slug）
3. 创建条目文件到对应分类目录
4. 更新该分类的 `_index.md`（在表格中追加一行）
5. 扫描已有条目标题和标签，提示可能与新条目的交叉引用

### 3. 分析与建议

当用户寻求分析或方案建议时：
- **相似问题匹配**：根据描述的问题现象，匹配知识库中相似的历史条目
- **方案推荐**：综合历史条目中的应对方案和最终决策，按场景排序推荐
- **关联发现**：识别当前问题与知识库中其他条目可能的关联（同一系统、相同根因、时间相关）

### 4. 知识库维护

- 检查 `_index.md` 与实际条目文件的一致性
- 发现条目缺少标准章节或 frontmatter 字段时提醒补充
- 发现高度相似的条目时建议合并
```

- [ ] **Step 2: 提交**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki && git add CLAUDE.md && git commit -m "$(cat <<'EOF'
feat: add CLAUDE.md with knowledge base behavior definitions

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```
Expected: commit succeeds

---

### Task 4: 编写辅助脚本 new-entry.sh

**Files:**
- Create: `scripts/new-entry.sh`

- [ ] **Step 1: 创建脚本**

Write `scripts/new-entry.sh`:
```bash
#!/usr/bin/env bash
set -euo pipefail

WIKI_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# Helper: convert title to filename slug
slugify() {
    echo "$1" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/-\+/-/g' | sed 's/^-//' | sed 's/-$//'
}

echo "=== 创建新知识条目 ==="

# 1. Title
read -r -p "标题: " title
if [ -z "$title" ]; then
    echo "错误: 标题不能为空"
    exit 1
fi
slug=$(slugify "$title")
if [ -z "$slug" ]; then
    echo "错误: 无法从标题生成有效文件名"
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
```

- [ ] **Step 2: 添加可执行权限**

```bash
chmod +x /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki/scripts/new-entry.sh
```
Expected: no output, exit 0

- [ ] **Step 3: 提交**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki && git add scripts/new-entry.sh && git commit -m "$(cat <<'EOF'
feat: add new-entry.sh script for interactive entry creation

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```
Expected: commit succeeds

---

### Task 5: 创建示例条目验证完整流程

**Files:**
- Create: `infrastructure/k8s-pod-oom-kill.md`
- Modify: `infrastructure/_index.md`

- [ ] **Step 1: 运行 new-entry.sh 创建示例条目**

运行脚本并模拟输入：
```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki && printf 'K8s 集群 Pod OOM Kill 排查\ninfrastructure\nkubernetes, oom, 内存, 故障排查\n1\n' | bash scripts/new-entry.sh
```
Expected: 创建文件成功，输出文件路径和索引路径

- [ ] **Step 2: 验证文件和索引内容**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki
echo "=== 条目文件 ===" && cat infrastructure/k8s-pod-oom-kill.md
echo ""
echo "=== 索引文件 ===" && cat infrastructure/_index.md
```
Expected: 条目文件包含正确的 frontmatter（title, date, tags, category: infrastructure, severity: high, status: open）和模板骨架；索引文件包含一行条目链接

- [ ] **Step 3: 用真实内容填充示例条目**

Write `infrastructure/k8s-pod-oom-kill.md` (完整替换):
```markdown
---
title: "K8s 集群 Pod OOM Kill 排查"
date: 2026-05-12
tags: ["kubernetes", "oom", "内存", "故障排查"]
category: "infrastructure"
severity: high
status: resolved
---

# 背景

生产环境 K8s 集群（v1.28）在凌晨 2:15 收到 PagerDuty 告警，api-gateway 服务返回大量 502 错误。经初步排查发现 Deployment `api-gateway` 的 Pod 被反复 OOM Kill，持续约 15 分钟。

# 内容

- **集群**：prod-us-east-1
- **受影响 Deployment**：api-gateway（副本数 3）
- **Pod 内存限制**：512Mi
- **实际内存峰值**：580Mi（超出 limit 13%）
- **重启次数**：Pod api-gateway-7d4f8b9c-xyz 在 10 分钟内被 Kill 3 次
- **关键日志**：
  ```
  State: Waiting, Reason: CrashLoopBackOff
  Last State: Terminated, Reason: OOMKilled
  ```
- **时间线**：02:15 告警 → 02:18 oncall 响应 → 02:22 定位到 OOM → 02:25 临时提高 limit

# 分析思路

1. 收到告警后先查 `kubectl get pods`，发现 api-gateway Pod 处于 CrashLoopBackOff
2. `kubectl describe pod` 确认终止原因为 OOMKilled
3. 查看 Prometheus 内存趋势（`container_memory_working_set_bytes`），发现该 Pod 内存在近 48 小时持续上升，呈典型泄漏模式
4. 对比其他副本，同样存在内存上升趋势但尚未触发 Kill，排除单实例异常
5. 使用 `kubectl cp` 导出 heap profile，`go tool pprof` 分析发现 `sql.DB.connPool` 中未关闭的连接占用了 120Mi+
6. 进一步查代码，确认 gorm v1.25.3 中一处 `db.Raw()` 查询未使用 `rows.Close()`

# 应对方案

| 维度 | 方案 A: 临时提高 limit | 方案 B: 修复连接泄漏 | 方案 C: HPA 自动伸缩 |
|------|------------------------|---------------------|---------------------|
| 实施成本 | 低，改 Deployment yaml | 高，需排查 + 改代码 | 中，配置 HPA 规则 |
| 生效时间 | 立即（kubectl apply） | 1-2 天（测试 + 发布） | 数小时（配置 + 生效） |
| 风险 | 掩盖问题，内存继续增长 | 低 | 可能引入其他资源竞争 |
| 根本解决 | 否 | 是 | 部分（缓解但未修复泄漏） |
| 资源开销 | 增加内存占用 | 无额外开销 | 可能增加副本数和资源消耗 |

## 方案 A: 临时提高内存限制（已采用 - 紧急止血）

- **具体操作**：`kubectl patch deployment api-gateway -p '{"spec":{"template":{"spec":{"containers":[{"name":"api-gateway","resources":{"limits":{"memory":"1Gi"}}}}]}}}}'`
- **优势**：立即恢复服务，操作简单，无需任何代码改动
- **劣势**：不解决内存泄漏根本问题，长期来看内存占用会继续增长
- **适用场景**：紧急故障止损，为后续根因修复争取时间窗口

## 方案 B: 修复连接泄漏（已采用 - 根因修复）

- **具体操作**：定位 gorm 中 `db.Raw()` 未调用 `rows.Close()` 的代码路径，添加 `defer rows.Close()`，提交 PR #2342，经 code review 后合并
- **优势**：从根本解决问题，不增加资源开销
- **劣势**：排查和修复周期长，需要完整测试回归
- **适用场景**：根因明确、可复现的代码缺陷修复

## 方案 C: 配置 HPA 自动伸缩

- **具体操作**：基于内存使用率配置 HorizontalPodAutoscaler，当内存超过 80% 时自动扩容。`kubectl autoscale deployment api-gateway --min=3 --max=10 --cpu-percent=80`
- **优势**：自动应对流量峰值和内存波动，减少人工介入
- **劣势**：不解决泄漏，只是通过更多副本分摊负载来缓解
- **适用场景**：流量波动大的无状态服务，作为长期运营兜底策略

# 最终决策

采用 A + B 组合策略：
1. **第一时间（02:25）执行方案 A**，将 memory limit 临时提高到 1Gi，5 分钟内服务恢复正常
2. **当日上午执行方案 B**，定位并修复代码中连接未关闭的 bug，当日发布 hotfix
3. 发布 hotfix 后观察 24 小时内存趋势确认泄漏修复，然后将 memory limit 调回 512Mi
4. **方案 C 暂缓**，待确认内存泄漏修复后，根据后续流量特征再评估是否需要 HPA

# 相关条目

- [MySQL 死锁分析](database/mysql-deadlock-analysis.md) — 同一时间段发生的关联数据库问题
```

- [ ] **Step 4: 更新索引反映真实数据**

Write `infrastructure/_index.md` (完整替换):
```markdown
# infrastructure 分类索引

| 条目 | 标签 | 严重程度 | 状态 | 日期 |
|------|------|----------|------|------|
| [K8s 集群 Pod OOM Kill 排查](k8s-pod-oom-kill.md) | kubernetes, oom, 内存, 故障排查 | high | resolved | 2026-05-12 |
```

- [ ] **Step 5: 提交**

```bash
cd /Users/youzhilane/0x37/myworkspace/github.com/yixy/argument-wiki && git add infrastructure/ && git commit -m "$(cat <<'EOF'
feat: add example entry for k8s pod OOM kill troubleshooting

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```
Expected: commit succeeds

---

### 验证检查清单

全部完成后确认：

- [ ] `git log --oneline` 显示 5 个提交
- [ ] `ls infrastructure/` 包含 `_index.md` 和 `k8s-pod-oom-kill.md`
- [ ] `scripts/new-entry.sh` 存在且可执行
- [ ] `CLAUDE.md` 在根目录，`templates/entry.md` 在 templates/ 下
- [ ] 在项目目录下启动 Claude Code 后，CLAUDE.md 中定义的行为生效
