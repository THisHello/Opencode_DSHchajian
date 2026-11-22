---
name: belle2-analysis-cautions
description: Belle / Belle II 分析注意点。首要记录候选多重数识别（事件分段）：__candidate__ 语义、run/event 回收、行级 skim 导致的 candidate-0 丢失、合并文件的处理、结构审计与推荐分段规则。适用于任何以 VariablesToNtuple 候选级 ntuple 为输入的分析。
---

# Belle / Belle II 分析注意点 Skill

持续补充的分析注意事项清单。条目按“结论 / 失效场景 / 验证方法”写，
不记录具体文件路径，也不记录会随生产版本变化的数字。

---

## 1. 候选多重数识别（事件分段）

### 1.1 输入格式

`VariablesToNtuple` 写出的是**候选级** ntuple：一个候选一行，同一个事件的候选连续存放。

| 分支 | 含义 |
|---|---|
| `__candidate__` | 事件内候选序号，从 0 开始连续递增 |
| `__ncandidates__` | 写 ntuple 时该事件 `ParticleList` 的大小，事件内为常量 |
| `__run__`、`__event__` | run 与 event 号 |
| `__production__` | production 编号 |

关键点：

- `__candidate__` 不是全局唯一 ID，每个事件都从 0 重新数；
- `__ncandidates__` 是**最终选择之前**的候选数，不能当作“通过离线选择的候选数”；
- `__candidate__ == 0` 是唯一隐含的“事件起点”标记。

### 1.2 三种分段方法

| 代号 | 规则 | 失效场景 |
|---|---|---|
| A | `__candidate__ == 0` | candidate-0 行被行级 skim 删除 |
| B | 每文件内 `(run,event)` 首次出现 | 同文件内 event 号回收 |
| C | 每文件内 `(run,event)` 变化 | 相邻两个事件共用同一个 key |

### 1.3 推荐规则

```text
new_event = (run,event) 变化
         || __candidate__ <= 上一个 __candidate__
```

第二个条件处理“候选序号回退或重置”，两个条件分别覆盖两种失效模式：

- candidate-0 丢失时，`(run,event)` 会变化；
- 相邻两个事件共用同一个 key 时，候选序号会从 0 重新开始。

必须用 `<=` 而不是 `<`：相邻同 key 时序号从 0 重新开始，`0 <= prev` 才成立。

在未经过 skim 的文件上，这条规则与 A 完全等价。只在“相邻同 key 且后一个事件
也丢 candidate 0”时失效，属于极端组合。

### 1.4 合并后的文件

| 情况 | 做法 |
|---|---|
| 用 `TChain` 读 per-job 文件 | 加文件序号，最稳 |
| `hadd` 合并成单文件，未 skim | 文件来源丢失，`treeNumber` 恒为 0；A 仍然精确，建议仍用 1.3 的规则 |
| `hadd` 合并 + 行级 skim | 来源和 candidate-0 行同时丢失，必须用 1.3 的规则，或重新合并时写入 `__file__` / `__jobid__` 分支 |

`TChain` 读法：

```cpp
chain->GetEntry(i);
int tn = chain->GetTreeNumber();      // GetEntry 之后有效
key = (tn, run, event);
```

`(file, run, event)` 天然唯一，不依赖 candidate 结构。

禁止：跨文件使用全局 `map<(run,event)>`。Belle 的 event 号会在文件之间大量回收，
全局 map 会把不同事件合并成一个。

### 1.5 结构审计

任何分段实现都应在遍历时顺手记录：

```text
blocks(cand==0) vs key_runs vs key_unique
adjacent_key_collision      (cand==0 且 key 与上一行相同)
candidate_sequence_violation
blocklen != __ncandidates__
```

判读：

- 三者相等且后两项为 0：candidate-0 分段精确；
- `blocks < key_runs`：存在 candidate-0 丢失，必须换 1.3 的规则；
- `key_runs > key_unique`：存在 event 号回收，key map 必须带文件索引。

### 1.6 candidate-0 为什么会丢

候选级 ntuple 用**行布局**隐式表达事件边界：

- `__candidate__ == 0` 表示事件起点；
- 一个事件的行数等于 `__ncandidates__`。

行级 `CopyTree` 只写入通过 cut 的行，并且不改写分支的值，所以：

- `__candidate__` 保留原值，不会重新编号；
- `__ncandidates__` 保留原总数；
- 行数变少，`block 长度 == __ncandidates__` 的一致性失效；
- 如果未通过 skim cut 的正好是 candidate-0 行，这个事件就没有起点标记，
  剩余行会和上一个事件连成一块。

影响程度取决于事件候选数、skim cut 的松紧、以及相邻事件是否都被选中，
必须逐样本实测，不能假定。

如果 skim cut 是 final cut 的超集，被删的行本来也进不了最终样本，
那么丢失只影响**分组**，不影响**候选集合**。这一点也要实测确认。

### 1.7 正确 skim 的做法

- 优先做**事件级 skim**：先写 event 级布尔分支，再对该分支 CopyTree，整块保留或删除；
- 或者在 skim 时写入 `(file, run, event)` 显式事件标识；
- 不要把可能删掉 candidate 0 的 cut 直接用于候选级 ntuple 的行级 CopyTree。

### 1.8 常见错误

| 错误 | 后果 |
|---|---|
| 用 `__ncandidates__` 判断事件边界 | 相邻事件候选数相同则失效 |
| 全局 `(run,event)` map | Belle 的事件被大量错误合并 |
| 认为 `__candidate__` 是唯一 ID | 它在每个事件重新从 0 开始 |
| 在 skim 文件上直接用 `candidate==0` | 部分事件被并入前一个事件 |
