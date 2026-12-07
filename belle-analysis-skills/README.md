# `.hep-skills` — Belle / Belle II 与双光子分析统一技能库

> **说明（只读脱敏镜像）**：本目录是工作机 `~/.hep-skills/` 的脱敏导出镜像，仅用于备份与共享。个人路径、用户名、组盘路径及具体分析目录名已替换为占位符；同步方向固定为本地 `~/.hep-skills/` → 本仓库，请勿直接覆盖本地工作副本。

本目录是跨宿主（Codex 与 Antigravity）通用物理分析与集群运维技能及全局规范的单一事实来源（Single Source of Truth），通过软链接分别挂载至：
- `~/.codex/skills/<skill-name>`（Codex 专属的 `opencode-flash-max` 与 `.system/` 保留在 `~/.codex/skills/` 原位；全局规则同步写入 `~/.codex/AGENTS.md`）
- `~/.gemini/config/skills/<skill-name>` 与 `~/.gemini/config/GEMINI.md`（指向 `rules/code-readability.md`）

## 技能全链路清单

| 阶段 | 技能名称 | 核心职责 |
| :--- | :--- | :--- |
| **1. 上游选题** | `particle-physics-idea-spark` | 粒子物理实验选题、PDG/INSPIRE 文献基线、期刊定位；含本地扩展 `references/belle-belle2-adapter.md` 桥接 Belle/Belle II 查重与 pilot 实测 |
| **2. 内部查重** | `belle-note-access` | 旧 Belle `gn` 归档与 Belle II PubDB 检索、成员登录流程及原件验收（已从 `<analysis>/.agents/skills/` 提升为全局技能） |
| **3. 背景与预算** | `belle-background-analysis` | Belle / Belle II 分过程 generic MC 与专用背景覆盖表、pilot 试跑与存储/CPU 规模预算 |
| **4. 集群与格点** | `belle-official-submission` | 官方 Data / Generic MC 的输入范围、版本归属、事件身份及分卷覆盖 |
| **4. 集群与格点** | `belle2-grid-submission` | `gbasf2` / BelleDIRAC / Rucio 提交、监控、回收与故障恢复 |
| **4. 集群与格点** | `kekcc-job-submission` | KEKCC LSF `bsub` 批处理作业提交规范 |
| **4. 集群与格点** | `kekcc-status` | KEKCC 队列、配额与作业状态检查 |
| **5. 核心分析与复核** | `belle-analysis-methods` | Belle/Belle II 粒子重建与物理过程基线、五维探索核对门、PID/切选优化、背景与标定、谱形拟合及回放验收 |
| **5. 核心分析与复核** | `two-photon-analysis` | 双光子物理诊断、预筛与选优、统计拟合与闭合验证；含 `references/red-team-audit.md` 独立红队复核协议 |
| **6. 成文与作图** | `belle2-note-and-plotting` | 内部 Note 写作、ROOT/RooFit/LaTeX 绘图规范（整合自 `<analysis>/Note/skills/`）及 `references/physics-writing-audit.md` 论证自查 |

## 修改技能时

在信息完整的前提下，尽量减少每次任务需要读取的上下文。入口保留影响选路的条件与关键约束，专题细节按触发条件链接到原文。精简后沿原任务逐项核对规则、例外、示例和证据是否仍可定位，并能据此作出相同判断。

## 上游同步记录

- `particle-physics-idea-spark` 同步自 `git@github.com:diracren/particle-physics-idea-spark.git`，基线提交：`238911b`（2026-11-29）。
- 本地扩展包括 `references/belle-belle2-adapter.md`、精简的技能描述和按任务阶段读取专题的指引。同步上游时对照基线核对这些改动。
