---
name: kekcc-status
description: 查询 KEKCC 在线状态、批处理节点与 LSF 队列负载，诊断作业长时间 PEND、维护期间的容量变化和作业恢复进度。
---

# 查询 KEKCC 集群状态

在 KEKCC 登录节点执行只读查询。需要对比前一次结果时，重新取样并标注查询时间和时区。用户的作业查询默认使用当前 KEKCC 登录账号，也可以按用户给出的队列或作业 ID 缩小范围。

用户要求提交作业或调整已有数组的并发时，使用 [kekcc-job-submission](../kekcc-job-submission/SKILL.md)。

## 查看集群和队列

```bash
lsid
bqueues -w
bhosts -w
```

- `lsid` 显示 LSF 集群名和主控。结合 `bqueues` 和 `bhosts` 的返回判断批处理服务及调度容量。`lsload -w` 可补查主机的 LIM 状态，在线主机仍可能被关闭调度。
- `bqueues -w` 的 `PEND`、`RUN` 按槽位计数，`PJOBS` 是待运行的作业数。`Open:Active` 表示队列开放且处于调度激活状态。实际有没有作业在跑，查看 `RUN`。对特定队列使用 `bqueues -w l`，需要查每用户上限或队列主机组时使用 `bqueues -l l`，再用 `bmgroup -w cnode` 展开 KEKCC 的 `cnode` 主机组。
- `bhosts -w` 区分 `ok`、`closed_Full`（槽位已满）、`closed_Adm`（管理员关闭）与 `unavail`（节点不可用）。汇总时注明统计的是全部批处理主机还是目标队列主机。KEKCC 的 `cnode` 目前由 `cb001` 至 `cb063` 组成，统计前可核对实际成员。
- 如需区分滚动维护和队列拥堵，用 `badmin hhist -t YYYY/MM/DD,YYYY/MM/DD cb001 cb035` 查代表节点开启或关闭的时间。对照官方公告，分别给出实时观测与已公告的维护时间。节点状态本身不足以确定维护原因或恢复时间。[KEKCC 官方状态页](https://wiki.kek.jp/spaces/kekcc/pages/33261808/KEKCC+Status+Dashboard)

## 定位作业等待原因

```bash
bjobs -u "$(id -un)" -noheader -o 'jobid stat queue submit_time exec_host job_name'
bjobs -p -u "$(id -un)"
```

- 大批量作业按队列、状态和数组 ID 汇总。`bjobs -A <数组ID>` 可快速查看 `PEND`、`RUN`、`DONE` 和 `EXIT`，已超出 LSF 保留窗口的结束记录可能不在当前摘要中。要核实过往的启动或结束事件，用 `bhist -l '<作业ID>[<索引>]'`。
- 用 `bjobs -lp '<作业ID>[<索引>]'` 查看代表性子作业的候选节点和资源要求。将 `Job slot limit reached` 对照候选节点的 `MAX` 和 `NJOBS`，并根据实际原因区分节点满载、账号或队列限制和资源约束。数组元素的方括号需引号保护。
- 候选节点的空闲槽位数只代表查询时刻。使用公平共享的队列会优先考虑动态优先级更高的用户或组。用 `bqueues -l <队列>` 查看 `SHARE_INFO_FOR` 的 `PRIORITY`，结合 `bhist` 的实际派发记录判断空位释放后是否持续补位。[LSF 公平共享优先级](/opt/lsf/10.1/man/man1/bqueues.1:1432)
- 如果等待原因突然变成 `System is not ready for scheduling after reconfiguration`，间隔片刻复查 `bqueues -w` 和 `bjobs -p`，确认调度重配置提示是否持续。
- 对依赖等待，用 `bjobs -l <作业ID>` 读取依赖表达式并检查上游状态。LSF 的 `ended()` 在上游作业 `DONE` 或 `EXIT` 时均可满足。要核实 `EXIT`，用 `bjobs -a -l '<作业ID>[<索引>]'` 查退出码和日志路径。
- 查询时保留 LSF 错误信息，区分明确的空队列和查询失败。

## 处理本地认证错误

在部分 Codex 沙箱中，`lsid` 和 `lsload` 能响应，但 `bjobs`、`bqueues`、`bhosts` 可能因为 KEKCC 的 LSF `eauth` 需要正常的 setuid 执行环境而报 `External authentication failed`。先核对所在主机与执行环境。若工具权限允许，通过正常的审批机制重试同一条只读查询。若仍无法认证，报告实际查到的主控和官方公告，并注明队列和作业状态未核实。使用公开公告与已有查询权限，保持诊断操作只读。
