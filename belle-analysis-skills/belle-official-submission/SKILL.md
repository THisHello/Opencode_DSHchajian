---
name: belle-official-submission
description: 为 Belle 和 Belle II 官方真数据及 generic MC 选择样本、处理版本和输入组织方式，核对跨流重叠、独立 MC 事件及 Belle 分卷覆盖。实际 Grid 投放与恢复见 belle2-grid-submission。
---

# Belle 与 Belle II 官方样本选择及提交准备

先确定本次要计数的碰撞或生成事例、所需时期、能点、数据流和处理版本。保留样本来源与排除范围，使提交和回收后都能核对输入分母。若输入清单已经确定，可直接使用相应平台的提交 skill。

- **Belle。** 对 `bweb3` 可查的 Case B 数据与强子 MC，可按 run 段组织 `.datalink`。共享盘专用 MC 可在同一过程、时期、能点与 stream 内成组读入，一次 `basf2` 合写一个 ROOT。按实测运行时间、输入大小、输出成本与失败重跑代价定组大小。LSF 派发和队列参数见 [KEKCC 作业提交](../kekcc-job-submission/SKILL.md)。遇到 Panther 续卷或实读分母异常，查[分卷读入与验收](references/input-identity.md#panther-续卷)。
- **Belle II。** 提交前展开总 collection，按时期、能点、流及实验号/run 范围核对 production、DB、分期推荐清单及官方废弃说明；`_v2`、文件 `good` 和首文件抽查均不足以判定全体成员适用。完整匹配可用 `-i`；混有旧版、跨版补齐或补跑时冻结逐 LFN 清单，记录取舍和覆盖。已混跑的真数据在计数前按源文件排除废弃版，同步重算候选、谱和分母；按事件号去重会漏掉旧版独有候选。每作业读几份 mDST、一个项目提交几个作业、何时下载到组盘分别决定，详见 [Belle II Grid 提交](../belle2-grid-submission/SKILL.md)。
- **事件身份。** 保存原始输入及文件内位置以追踪记录。对真数据，跨流、跨版本计数前确认同一次碰撞只计一次；对独立 MC 保留各自产生的事例。合并 ROOT 或做事例级选优前，若存在重复编号或样本重叠，查[记录来源与碰撞身份](references/input-identity.md#记录来源与碰撞身份)。
