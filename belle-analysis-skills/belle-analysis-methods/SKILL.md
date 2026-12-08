---
name: belle-analysis-methods
description: Belle/Belle II 分析方法。用于重建与过程基线、cut/PID 优化、背景与标定、谱形拟合、效率合并及写盘回放。
---

# Belle 与 Belle II 分析方法选择

用已授权样本做能区分当前物理解释的对照，给出适用实验、工作点、分母及影响结论的缺口。

## 首次探索五维基线核对门

新道首次定工作点或出含真数据谱的初报前，按[五维基线](references/channel-baseline.md)查全适用条件。接续旧工作点时沿用已有的五维核对证据，补查缺项；换实验、入口、拓扑或改 cut 时重查受影响项。

## 按问题查阅

- 重建、B2BII 或 release 差异查[对象表](references/object-baselines.md)；入口、观测量与标定查[过程表](references/process-playbooks.md)。按对象、过程或校正项检索首列，跨版本另查对应条目。
- 探索新道时逐项试文献与 Note 的适用条件，针对剩余背景提出新 cut。定阈值、重排候选及更新主谱见[工作点](references/working-points.md)。
- 归一化、样本覆盖和分期合并见[背景与效率](references/yields.md)。解释峰或提取产额见[谱形与拟合](references/spectra.md)。
- 设计紧凑输出，用实际 pilot 与同批原生输入验证筛选条件和重新选优（最佳候选变化）的能力。见[回放验收](../belle-background-analysis/references/selection-replay.md)。

查历史定义、release 源码或文献实例时见[方法依据](references/method-evidence.md)。
