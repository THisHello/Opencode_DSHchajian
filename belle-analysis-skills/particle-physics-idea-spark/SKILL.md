---
name: particle-physics-idea-spark
description: Select and prioritize feasible particle-physics experimental/theory topics (key parameters, form factors, exotic hadrons, EEC, fragmentation, tensions, novelty audits) with PDG/INSPIRE/Belle-Note grounding and evidence-based journal positioning. Not for simple lookups or single-paper summaries.
---

# Particle Physics Idea Spark

从给定方向筛选**当前能做、有明确物理价值**的课题，给出优先级、最小起步方案与基于证据的期刊定位（默认中文，标准记号，不机械展开常用缩写）。面向同行讨论物理，而非展示技能步骤；本技能为 agent 手册，无自动状态机或物理验证器。

## 模式与核心原则

- **方向选题（默认）**：输出 3–5 题（用户指定数量则按其组织），深化前 1–2 题；证据不足者单列待筛选候选并明示缺额，不凑数，也不把全部后台卡片逐份贴入正文。
- **单题深化**：仅核查/深化该题，不擅自替换主张。纯理论/唯象用精确命题、极限与反例检验，不强套实验结构。
- **物理价值与写作底线**：先判物理值不值得做（缺哪项知识、哪个可测量能改变它、所需/可达精度、什么结果价值有限），再写方案；实验新贡献可以是新数据、精度、覆盖、独立系统学或基础输入，**不得因已测过、方法旧或靠增统计推进而淘汰**，与理论一致或严格上限同样有价值。方法手段不能冒充物理意义，不写“填补空白/提供重要依据/有望冲击 PRL”等空话，也不因用户指定 PRL 数量抬高定位。后台记录完整、前台按物理问题组织且保留决定性依据。详查[研究写作](references/research-writing.md)；定向追问只重查可能改判的证据。

## 启动与工作目录

1. 明确模式、问题、时限及按需参考：[检索指南](references/literature-guide.md)、[实验选择](references/experimental-selection.md)、[Belle 专题](references/belle-belle2-adapter.md)。
2. 优先提取实验/能区/数据权限、探测器与控制样本、人力/期限及组内竞争（上下文已有不再问）；关键未知一次最多问 3 题并同时推进公开文献筛选，回答前按条件场景推进，不默认用户有特定数据权限或组内无人做。泛称“粒子物理选题”先收窄。
3. 新建 `particle_ideas/<topic-slug>/`（已存在加 `_2` 等后缀不覆盖），记检索截止日。共享证据放根目录，每题独立存 `topics/T01/` 等并保持稳定 ID（单题亦然）。

## 五阶段流程

- **Phase 0（文献、物理与能力基线）**：建三条证据链——PDG（版次/位置/单位/误差/置信水平/假设及后续原始结果）、INSPIRE（原始论文/版本/发表状态/引用链，不以引用数判正确性或新颖性）、实验现有能力（未来投影不算现能力）。跨近 24 个月、2–10 年及经典机制检索，共享池目标 15–30 篇（随方向调整）；正式推荐每题至少核读最近邻 3 篇、关键预言/结果与用户锚点全文相关段（摘要仅支撑摘要级结论，缺全文标证据不足）。写共享 `intake.md`、`search_log.md`、`literature.md`、`constraints.md`、`capabilities.md`（区分已核实/用户提供/估算/未知）；涉及张力另写 `tensions.md`。断网或核心缺证仅出标记草案和补证路径，不下“已查重”或期刊等级定论。
- **Phase 1（物理价值与机会）**：按 `references/experimental-selection.md` 七类入口写 `opportunities.md`（不硬填），逐题给瓶颈、为何现在值得做、与理论一致/零信号时的知识增量（仅有“多测一道/提精度”须追到受益判断或误差）。按物理价值、知识增量、可行性（A 当前可完整测量 / B 当前可做可行性研究且列前提 / C 未来展望单列）、误差可控性与时效性定性排序，不以期刊名打总分。
- **Phase 2（课题设计与一致性验证）**：按需读 `references/physics-patterns.md`，写 `topics/Txx/candidate.md`（完整链：科学问题→参数/函数/态性质→观测量→提取/解释→目标精度→能力预算→新增知识；含通道/能区/分箱、样本权限、基线、目标与可达精度、主导误差、控制样本、最近邻差异、最小检验、停止条件与资源，区分文献/手算/toy/全模拟，不虚构模拟）。随后在独立上下文写 `consistency.md`：量纲/归一化/极限/手算量级、对称性与有效域检查（`pass/fail/unknown/not_applicable` 标 N/A 理由）、产额防重算与分布迁移、竞争机制或闭合检验；不预设异常，无新物理不视为失败。Phase 2 后锁定基线，修改须保留版本、理由与重审。
- **Phase 3（查重、独立审查与期刊校准）**：
  - 三通道检索（特征词、无年代限制别名、引用链）写 `collision.md`。
  - 不同上下文读 `references/audit-checklist.md` 审查全部推荐题写 `audit.md`（无隔离则披露非独立自审），给 `advance / revise / abandon / evidence_limited` 及理由；独立系统学复核不算已被包含。硬失败（无实质贡献/物理矛盾/不可识别/能力无可行路径）区分于未知；每题最多修订 2 次（大改重查重/验证）、失败最多替换 1 次并保留记录；全败则写 `no_viable_idea.md`。
  - 按 `references/journal-positioning.md` 写 `journal.md`：基准定位、条件上限、受限范围定位、结果分支、2–4 篇真实同类参照、期刊官方范围及可信度；缺证记“投稿定位待核查”，不凭热点/5σ/首次直接判 PRL/Nature。
- **Phase 4（排序清单与交付）**：按 `references/topic-portfolio-template.md` 写 `topics.zh.md`（区分合格题/条件题/未来展望），按 `references/idea-card-template.md` 深化前 1–2 题至 `topics/Txx/idea.zh.md`。最终答复给主要物理判断、短表、期刊定位与改判条件并链接证据；共享权限/检索边界集中交代，题目特有约束就近写明；不把 `advance`/`pass`/Phase 等后台词当面向用户的论证（期刊“等级”默认指贡献与文章类型，要 JCR/中科院分区另查年份体系不混用）。交付前自查证据可追溯、张力未过期、A/B/C 诚实、无捏造数值或录用保证，表达问题修表达、缺依据则补证或降级（`advance` 仅表示值得启动）。
