# Belle / Belle II 选题与实测桥接规范

本文件是 `particle-physics-idea-spark` 面向 Belle 与 Belle II（含双光子物理、重味/奇特强子分析）的本地扩展层，不修改上游核心方法论，仅在方向涉及 Belle / Belle II 实验时按需启用。

---

## 1. Phase 0 & Phase 3：合作组内部 Note 查重桥接

原版流程只能基于公开文献（PDG / INSPIRE）查重，无法确认合作组内部是否已有在研分析。涉及 Belle 或 Belle II 课题时，须补齐内部查重链：

1. **调用 `belle-note-access` 技能**，按实验分别检索：
   - **旧 Belle**：成员 `gn` 归档（以及公开期刊/会议目录作为对照）；
   - **Belle II**：PubDB 内部目录（核对文档号 `BELLE2-NOTE-...`、工作组、标题与附件版本）。
2. **按物理实质区分占位程度**（对齐 `two-photon-analysis`）：
   - 区分“已有同末态通道分析”、“已有相同产生机制（如无标记 $\gamma\gamma$ vs ISR vs $B$ 衰变）分析”与“已有目标态的专门检验”。
   - 已有同道 Note 不自动判死刑，需核对数据量（Run 1 vs Run 1+2 / Belle 联合）、运动学覆盖与物理目标差异。
3. **显式记录检索边界**：
   - 在 `collision.md` 中分别列出旧 Belle 与 Belle II 已查目录、检索关键词、登录态/可见范围及截止日期；未检出只代表“已查可见范围内未见”，不宣称“全合作组绝对无人开展”。

---

## 2. Phase 1 & Phase 2：实验能力基线与 B → A 实测升级

1. **能力基线录入（`capabilities.md`）**：
   - 明确记录用户当前 KEKCC 本地与 Grid 的实际可达资源：旧 Belle Case B 真数据与共享盘 MC（B2BII + KEKCC LSF）、Belle II 官方 Data / Generic MC collection（`gbasf2` + Grid）、已有 steering 模板与分析框架。
   - 仍须严格区分“合作组已采集数据”与“用户当前已获权限/已有官方 collection 且已验证可跑通的数据”。
2. **最小可行性检验（从纸面估算升级到实测 Pilot）**：
   - 当候选课题处于 **B 级**（物理价值明确，但关键背景压制或产额不确定）且用户希望验证可行性时，将 Phase 2 的最小检验直接映射到：
     - **`belle-background-analysis`**：建立分过程背景覆盖表（低多重数/双光子分析必须显式纳入 QED、其他双光子、ISR 及四费米过程，不可只看强子 Generic MC），用代表性单 stream 或 1% 整文件 pilot 实测产额、背景纯度、输出字节与 CPU；
     - **`belle-official-submission` / `belle2-grid-submission` / `kekcc-job-submission`**：按默认低空壳规范执行小规模 pilot，回读实测分母与切流。
   - 只有通过 pilot 实测确认产额/背景与存储预算可控后，方可将对应课题由 B 级升级为 A 级，并在 `topics/Txx/candidate.md` 中将原“文献估计/手算”标注更新为“pilot 实测”。
3. **涉及双光子物理时的专项核查**：
   - 涉及双光子碰撞、双光子衰变或参考道归一化时，同步查阅 `two-photon-analysis` 及其专题参考，确保运动学边界、质心系 $p_T$ 定义、TREPS 生成链及低多重数触发/接受度没有在立项阶段被误估。

---

## 3. 产物与磁盘治理边界

- **轻量文稿与证据链**：按上游规范写入当前分析工作区的 `particle_ideas/<topic-slug>/`（如 `intake.md`、`literature.md`、`collision.md`、`audit.md`、`journal.md`、`topics.zh.md`）。
- **实测 Pilot 与大体积数据**：严禁将 ROOT、批处理日志、MC 或大体积缓存写入 home 目录；统一放置到用户工作盘（如 `/group/belle/users/<user>/...` 或 `/group/belle2/users2022/<user>/...`）。
- **审批红线**：凡触发预计新增输出 $\ge 10\text{ GB}$、复制原始文件或大批量产生专用 MC 的实测检验，提交前必须先报预算并取得用户明确同意。
