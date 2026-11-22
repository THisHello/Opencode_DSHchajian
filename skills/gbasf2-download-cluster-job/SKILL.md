---
name: gbasf2-download-cluster-job
description: 把 gb2_ds_get 大规模下载放到集群队列里跑的经验：复制与下载必须分开、LSF 队列墙钟限制、会话/节点重启导致后台进程被杀、按数据集拆作业与断点补下。配合 gbasf2-download-via-kek 使用。
---

# 大规模下载 grid 作业结果的机时与队列经验

配合 `gbasf2-download-via-kek`（`gb2_ds_rep` / `gb2_ds_rep_status` /
`gb2_ds_get` 的具体用法）阅读。这里只讲「怎么跑、怎么不白费机时、怎么挂了能接上」。

## 1. 核心原则：复制与下载分成两个阶段

三条命令的性质完全不同：

| 命令 | 性质 | 是否需要占机时 |
|---|---|---|
| `gb2_ds_rep` | 只是向 DIRAC 提交复制请求，立即返回 | **不需要**，交完就可以退出 |
| `gb2_ds_rep_status` | 轻量查询 | 不需要，几秒一次即可 |
| `gb2_ds_get` | 真正把文件写到本地，占带宽和 CPU | 需要，可长可短 |

常见错误是把三件事写成一个脚本丢进队列：

```bash
# 错误示范：等待复制期间白占一个队列 slot，可能几小时
gb2_ds_rep $ds -d KEK-DISK-TMP-SE
while 未完成; do sleep 300; done   # 这段时间队列 slot 完全浪费
gb2_ds_get $ds -o $out
```

正确做法：

1. 在主节点一次性提交所有 `gb2_ds_rep`（每个数据集几秒）；
2. 轮询 `gb2_ds_rep_status`，确认某个数据集复制完成；
3. 只为「已复制完成」的数据集提交 `gb2_ds_get` 作业。

## 2. 队列墙钟限制必须先查

不同队列的 `RUNLIMIT` 差别很大，提交前先查：

```bash
bqueues -l <queue> | grep -A2 RUNLIMIT
```

KEKCC 实测（2026-11）：

```text
s           RUNLIMIT 300 min（5 小时）   CPULIMIT 150 min
gridshort   RUNLIMIT 360 min（6 小时）
l           RUNLIMIT 2400 min（40 小时） 但常年十几万作业排队
```

要点：

- 用 `-W 24:00` 提交到 `s` 会直接报
  `RUNLIMIT: Cannot exceed queue's hard limit(s)`，作业根本不会被创建；
- 13 万文件的下载不要塞进 `s` 的单个作业；
- `l` 限制长但排队极久，除非确实需要 40 小时，否则不值得。

结论：**按数据集拆成多个 `s` 作业**，每个作业只做一个数据集的 `gb2_ds_get`，
超时也只影响一个数据集。

## 3. 会话或节点重启会杀掉后台进程

`nohup ... &` 和 `setsid nohup ... &` 在 opencode 服务器重启、登录节点重启时
都会被杀，日志会停在半路。表现是：

```text
日志最后一行是几分钟/几小时前
ps 找不到进程
本地文件数远少于预期
```

两种可靠做法：

1. 用 LSF 提交，作业在计算节点上跑，不受会话影响：

```bash
bsub -q s -J <name> -o <name>.out -e <name>.err ./download_one.sh
```

2. 或者把每一步做成可重入的短操作，重启后从日志接着做。

不要依赖单个长驻后台脚本跑完几万文件。

## 4. 按数据集拆作业的写法

每个数据集一个脚本，参数化：

```bash
#!/bin/bash
# download_one.sh <dataset> <outdir>
source /cvmfs/belle.cern.ch/tools/b2setup release-09-00-14
source /cvmfs/belle.kek.jp/grid/gbasf2/pro/bashrc

DS=$1
OUT=$2
mkdir -p "$OUT"
echo Y | gb2_ds_get "$DS" -o "$OUT" --se KEK-DISK-TMP-SE -f
find "$OUT" -name '*.root' | wc -l
```

提交：

```bash
bsub -q s -J dl_<type> -o dl_<type>.out ./download_one.sh <dataset> <outdir>
```

好处：

- 单个作业失败只补一个数据集；
- 小数据集先跑，可快速验证路径、权限、磁盘；
- 队列调度更灵活，不会一个大作业长期占着 slot。

## 5. 断点与补下

- `gb2_ds_get ... -f` 会覆盖同名文件，重复执行是安全的，只是会重下已有文件；
- 想精确补下，用失败清单：

```bash
gb2_ds_get $ds -o $out -f --failed_lfns failed.txt
# 之后按清单补
gb2_ds_get $ds -o $out -f -i failed.txt
```

- 下载完先核对数量再删 KEK 副本：

```bash
find $out -name '*.root' | wc -l        # 与 gb2_job_status 的 Done 数比较
gb2_ds_rm_rep $ds -d KEK-DISK-TMP-SE -f # 确认完整后再删
```

## 6. proxy 与节点

- `/tmp/x509up_u<uid>` 是节点本地的，换节点或节点重启后可能变成很旧的过期文件，
  报 `PEM file has expired`；
- 现场重新 `gb2_proxy_init -g belle` 需要输入口令，非交互 shell 会
  `EOFError`，只能由用户在自己终端里续；
- 想避免反复续期，把 proxy 生成到共享目录并显式指定：

```bash
export X509_USER_PROXY=/home/<user>/.x509up_u<uid>
gb2_proxy_init -g belle -o $X509_USER_PROXY
```

## 7. 时间与体积估算

- 单文件大小差异很大：skim 过的 ntuple 约 0.1–0.5 MB，未 skim 的 MC 约 0.1–2 MB；
- 先小批量量平均大小再外推总量，不要凭直觉估；
- 下载瓶颈通常是网络，16 GB 量级在 KEKCC 约半小时到一小时；
- 复制（rep）在大样本上可能比重下载还慢，5 万文件级别预留数小时。

## 8. 检查清单

提交下载作业前：

```text
[ ] gb2_job_status 确认 Done 数，明确要下多少文件
[ ] 所有 gb2_ds_rep 已提交（不是只在计划里）
[ ] gb2_ds_rep_status 里 KEK-DISK-TMP-SE 那行 Replicating=0, Stuck=0
[ ] 本地目录已建好，磁盘空间够
[ ] 队列 RUNLIMIT 足够单个数据集下载
[ ] proxy 有效
```

下载完成后：

```text
[ ] 每个目录 root 文件数 == 对应 Done 数
[ ] 缺失文件用 --failed_lfns 补
[ ] 再删 KEK 副本
```
