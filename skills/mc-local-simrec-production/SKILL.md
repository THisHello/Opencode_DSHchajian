---
name: mc-local-simrec-production
description: Belle II 本地 LSF（bsub）MC sim+rec 生产的通用注意事项：大文件放 group 盘、先估作业时间和总大小、确认磁盘配额、用 TTree entries 验证输出、Belle/Belle II mDST 格式与常见失败签名。
compatibility: opencode
metadata:
  whenToUse: 需要在 KEKCC 本地用 bsub 跑 MC simulation+reconstruction、输出 mDST/ntuple、担心 home 配额、选择 events/job 或验证作业是否真正完成时
---

# Belle II 本地 LSF MC sim+rec 生产

适用于在 KEKCC 用 `bsub` 跑 Belle II MC simulation+reconstruction（不是 grid，也不是纯 EvtGen 产生）。
核心原则：**大文件放 group 盘；先估作业时间和总大小；确认配额；用 TTree entries 验证输出。**

---

## 0. 硬性规则

1. **大文件从第一天就放 group 盘**，不要先写到 home 再搬。
   - home 配额通常很小（例如 100G），一个 300k 事件的 sim+rec 很容易写满。
   - group 盘：`<group-area>/...`（底层 `/gpfs/group`）。
2. **提交前必须估算**：
   - 每事件时间；
   - 每事件 mDST 大小；
   - 总事件数 → 总大小；
   - 目标文件系统的**用户/组配额**，不是只看 `df` 剩余空间。
3. **输出验证看 TTree entries**，不是看文件是否存在。
4. **队列选择**：EvtGen 产生可以用 `s`；Belle II sim+rec 用 `l`，但必须先测单 job 时间。
5. **不要用“文件数 = job 数”判断成功**。

---

## 1. 磁盘和配额检查

```bash
df -h <target>
du -sh <target>
quota -s
# GPFS 如果支持：
mmlsquota -u $USER <filesystem>
```

要点：

- `df` 的剩余空间不等于你的配额；GPFS 的用户/组配额可能单独限制。
- 先看 home 当前用量：
  ```bash
  du -sh /home/<user>
  ```
- 如果目标目录在 home，先算总大小；超过配额就换 group 盘或分批。
- 生产中途发现 `Disk quota exceeded` 时，已经写出的文件可能是**文件头或截断文件**，不能直接继续用。

---

## 2. 输出目录和软链接

推荐把大目录放 group，home 只留脚本和日志：

```text
<group-area>/<analysis>/MC/Generator/<project>/
├── belleII/<mode>/output/
└── belle/<mode>/{rec,gen}/
```

home 下建软链接：

```bash
ln -s <group-area>/.../output <home>/belleII/<mode>/output
ln -s <group-area>/.../rec    <home>/belle/<mode>/rec
ln -s <group-area>/.../gen    <home>/belle/<mode>/gen
```

注意：

- 软链接必须在**提交前**建好，job 的 `cd <output>/job_XXX` 才会写到 group；
- `find` 统计要加 `-L`，否则不会进入软链接目录；
- `du -sh` home 只显示软链接本身，不代表实际数据量；
- 移动已有数据后，原来的 `belleII_mdst.list` / `belle_mdst.list` 相对路径仍然有效。

---

## 3. 作业大小估算

先跑一个 100–500 事件的 test job：

```bash
time basf2 steering.py -n 100
ls -lh mdst.root
```

计算：

```text
per_event_time = test_time / N_test
per_event_size = test_size / N_test
job_time       = per_event_time * N_job
total_size     = per_event_size * N_total
```

经验值（Belle II sim+rec，供量级参考）：

- 约 1–2 秒/事件；
- mDST 约 10–15 KB/事件；
- 5k 事件/job 约 1.5–2 小时，`mdst.root` 约 50–60 MB。

如果 `job_time` 接近或超过 `l` 队列墙钟上限，就减小 `N_job`：

- 建议 **1000–2000 事件/job**；
- 300k 总事件：150 jobs/mode（2000/job）或 300 jobs/mode（1000/job）。

---

## 4. 提交

每个 job 一个 wrapper：

```bash
#!/bin/bash
source /cvmfs/belle.cern.ch/tools/b2setup <release>
export OMP_NUM_THREADS=1
export TBB_NUM_THREADS=1
export TF_NUM_INTRAOP_THREADS=1
export TF_NUM_INTEROP_THREADS=1
export MALLOC_ARENA_MAX=1
cd <jobdir>
basf2 <steering> -n <N> > log.txt 2>&1
```

提交：

```bash
bsub -q l -J <project>_<mode>_<job> \
     -o <jobdir>/bsub.log -e <jobdir>/bsub.err \
     <jobdir>/run.sh
```

注意：

- **不要在 wrapper 里用 `set -u`**：`b2setup` 会引用未定义的 `BELLE2_CONFIG_DIR`，直接失败。
- 登录节点 8 并行 `basf2` 会撞 `ulimit -u=2048`，出现 `pthread_create` 失败；建议 4 并行 + 上面的线程限制。
- `.dec` 要复制到每个 job 目录，steering 里的 `b2.find_file` 才能找到。
- 先确认 release 里有 `simulation` 模块；`light-*` 分析 release 通常没有，必须用完整 release。

---

## 5. 输出验证和失败签名

不要只数文件。对每个 `mdst.root` 检查 TTree：

```bash
root -l -b -q -e '
TFile f("mdst.root");
TTree* t=(TTree*)f.Get("tree");
cout << t->GetEntries() << endl;
'
```

或者用 PyROOT 批量检查，统计 `entries` 是否等于请求事件数。

常见失败签名：

| 现象 | 含义 |
|---|---|
| `mdst.root` 2256 B | 只有文件头，job 没写 TTree |
| 16/32 MB 等整数大小 | 写到配额或文件上限被截断 |
| `TFile::Init: file ... probably not closed` | 文件未正常关闭，可能被 kill |
| `no keys recovered, file has been made a Zombie` | 文件不可用 |
| `bsub.err: Disk quota exceeded` | 配额打满 |
| `find` 数到 60/60 | 只说明文件存在，不代表有效 |
| `log.txt` 只到 EvtGen/PYTHIA 初始化 | job 很早被杀或崩溃 |

监控脚本应统计：

- `tree->GetEntries()`；
- 文件是否 Zombie；
- 失败 job 的 `bsub.err` / `log.txt`；
- 对失败 job 单独重投，不要整批重跑。

---

## 6. Belle 和 Belle II 的 mDST 格式

- **Belle II**：`mdst.root` 是 ROOT，TTree 名通常是 `tree`；可以直接用 ROOT/uproot。
- **Belle**：旧 `.mdst` **不是 ROOT**，前四个字节常是 `\x00\x00HP`；必须走 B2BII 转换/分析链。
  - 不要直接把 Belle `.mdst` 喂给 uproot/ROOT；
  - 先用 B2BII 转成 ROOT ntuple，再统计大小和 entries；
  - 统计 Belle 文件数量时先确认格式。

---

## 7. 案例记录（2026-11，某背景 MC）

- 4 个 mode，每个 300k 事件，5k/job，共 240 个 Belle II job；
- 输出写在 home；home 配额约 100G，Belle 重建已占 26G；
- 结果：
  - 203 个文件 2256 B（只有头）；
  - 30 个 16 MB，约 900 entries；
  - 4 个 32 MB，约 2700 entries；
  - 1 个 48 MB，3544 entries；
  - 2 个 58 MB，5000 entries（完整）；
  - 总计 51,244 / 1,200,000 entries，约 4%。
- 原因：home 配额打满 + 5k/job 接近 `l` 队列墙钟上限；文件未正常关闭。
- 修正：
  - 输出改到 group 盘（软链接）；
  - 改成 2000 事件/job，150 jobs/mode；
  - 提交后按 TTree entries 验证；
  - 失败 job 单独重投。

---

## 8. 提交前检查清单

- [ ] 目标目录在 group 盘，或已建好到 group 的软链接
- [ ] `df` / `du` / `quota` 已检查，总大小 × 1.3 < 配额
- [ ] 用 100–500 事件测过单 job 时间和 mDST 大小
- [ ] `N_job` 使单 job 时间低于 `l` 队列墙钟上限
- [ ] `.dec` 已复制到每个 job 目录
- [ ] wrapper 没有 `set -u`，线程数已限制
- [ ] release 含 `simulation`
- [ ] 输出验证脚本检查 `tree->GetEntries()`，不是只数文件
- [ ] 失败 job 有单独重投流程
