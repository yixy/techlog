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

- [MySQL 死锁分析](../database/mysql-deadlock-analysis.md) — 同一时间段发生的关联数据库问题
