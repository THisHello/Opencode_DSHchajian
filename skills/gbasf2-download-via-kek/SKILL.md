---
name: gbasf2-download-via-kek
description: 把 grid 上已完成的用户作业数据集先复制到 KEK 服务器（KEK-DISK-TMP-SE），检查复制状态后再下载到本地。当作业的 ntuple 文件很多、直接从远端 SE 下载慢或经常断连时使用。涉及 gb2_ds_rep、gb2_ds_rep_status、gb2_ds_get。
---

# 通过 KEK 服务器下载 grid 作业结果

## 1. 适用场景

- 作业已经在 grid 上跑完（`gb2_job_status` 显示 Done），需要把 ntuple 取到本地；
- 文件数量多（几百到几万个），直接从远端 SE 下载慢或经常中断；
- 希望先把副本集中到 KEK，再从 KEK 高速下载。

大规模下载的机时与队列安排（复制与下载分离、LSF 墙钟限制、重启后如何接上）
见配套 skill `gbasf2-download-cluster-job`。

数据集名格式：

```text
/belle/user/<grid-user>/<project-name>
```

例如：

```text
/belle/user/<grid-user>/<YYMMDD>_<analysis>_rel9
```

## 2. 前提

```bash
source /cvmfs/belle.cern.ch/tools/b2setup release-09-00-14
source /cvmfs/belle.kek.jp/grid/gbasf2/pro/bashrc -g belle
gb2_proxy_info
```

要求：

- proxy 有效且 group 与提交作业时一致（例如 `belle`）；
- `/tmp` 是节点本地的，换登录节点后 proxy 可能失效，建议
  `export X509_USER_PROXY=$HOME/.x509up_u<uid>`；
- 确认作业已经 Done：

```bash
gb2_job_status -p <project>
```

## 3. 三步流程

### 3.1 复制到 KEK 服务器

```bash
gb2_ds_rep /belle/user/<grid-user>/<project1> \
           /belle/user/<grid-user>/<project2> \
           -d KEK-DISK-TMP-SE -f --lifetime 1m
```

要点：

- `-d KEK-DISK-TMP-SE`：目标是 KEK 的临时磁盘 SE；
- `-f`：跳过交互确认，适合脚本；
- `--lifetime 1m`：副本保留 1 个月，默认也是 1m；
- 可以一次给多个数据集，命令是异步的，提交后立即返回。

复制只是登记副本和传输，不会改动原始数据集。

### 3.2 查询复制状态

```bash
gb2_ds_rep_status /belle/user/<grid-user>/<project1> \
                  /belle/user/<grid-user>/<project2> -l
```

轮询建议：

```bash
while true; do
  gb2_ds_rep_status /belle/user/<grid-user>/<project> -l
  sleep 600
done
```

- 状态全部为 complete/done 后再下载；
- 不要重复执行 `gb2_ds_rep`，重复提交不会更快，反而可能报错；
- 大样本（几十 GB 以上）通常需要数十分钟到数小时。

### 3.3 下载到本地

```bash
gb2_ds_get /belle/user/<grid-user>/<project> -o <本地目录>
```

脚本或后台运行时必须加 `-f`，否则 `gb2_ds_get` 会等待交互确认并以
`EOFError` 退出：

```bash
echo Y | gb2_ds_get /belle/user/<grid-user>/<project> -o <本地目录> -f
```

要确保从 KEK 副本下载（否则可能选到其他站点的副本），加 `--se`：

```bash
echo Y | gb2_ds_get /belle/user/<grid-user>/<project> -o <本地目录> \
  -f --se KEK-DISK-TMP-SE
```

常用选项：

| 选项 | 用途 |
|---|---|
| `-o DIR` | 输出目录，默认当前目录 |
| `-f` | 覆盖已存在的同名文件 |
| `--noSubDir` | 不按子目录展开，全部放同一层 |
| `-i file_with_lfns` | 只下载指定 LFN 列表 |
| `--failed_lfns out.txt` | 记录失败的 LFN，便于补下 |
| `--se SE` | 指定从哪个 SE 取文件 |

下载会按数据集在本地创建子目录：

```text
<本地目录>/<project>/sub00/*.root
```

完成后检查：

```bash
find <本地目录> -name '*.root' | wc -l
```

数量应与作业数一致。

## 4. 清理 KEK 副本

KEK-DISK-TMP-SE 有配额且副本有生命周期，下载完建议删除：

```bash
gb2_ds_quota --se KEK-DISK-TMP-SE
gb2_ds_rm_rep /belle/user/<grid-user>/<project> -d KEK-DISK-TMP-SE -f
```

确认本地文件完整后再删，删除的是 KEK 上的副本，不影响 grid 上的原始输出。

## 5. 常见问题

| 现象 | 原因 | 处理 |
|---|---|---|
| `PEM file has expired` | 当前节点 `/tmp` 里的 proxy 过期 | 在当前节点重新 `gb2_proxy_init`，或用 home 下的共享 proxy |
| `dataset not found` | 名字拼错或作业还没注册数据集 | 用 `gb2_ds_list -s all /belle/user/<user>/<project>` 确认 |
| 复制一直不完成 | 源 SE 慢或文件被占用 | 继续等，不要重复提交；必要时用 `-s <src_se>` 指定源 |
| 下载到 0 个文件 | 副本还没完成或 SE 不可读 | 先看 `gb2_ds_rep_status`，确认状态后再下载 |
| 下载中断 | 网络或 SE 波动 | 用 `--failed_lfns failed.txt` 记录，再按清单补下 |
| 配额不足 | KEK 临时盘满 | `gb2_ds_quota` 查看，先 `gb2_ds_rm_rep` 删旧副本 |

## 6. 完整示例

```bash
# Run1
gb2_ds_rep /belle/user/<grid-user>/<YYMMDD>_<analysis>_run1 -d KEK-DISK-TMP-SE -f --lifetime 1m
gb2_ds_rep_status /belle/user/<grid-user>/<YYMMDD>_<analysis>_run1 -l
gb2_ds_get /belle/user/<grid-user>/<YYMMDD>_<analysis>_run1 \
  -o <group-area>/<analysis>/data/run1

# Rel8
gb2_ds_rep /belle/user/<grid-user>/<YYMMDD>_<analysis>_rel8 -d KEK-DISK-TMP-SE -f
gb2_ds_rep_status /belle/user/<grid-user>/<YYMMDD>_<analysis>_rel8 -l
gb2_ds_get /belle/user/<grid-user>/<YYMMDD>_<analysis>_rel8 \
  -o <group-area>/<analysis>/data/rel8

# Rel9
gb2_ds_rep /belle/user/<grid-user>/<YYMMDD>_<analysis>_rel9 -d KEK-DISK-TMP-SE -f --lifetime 1m
gb2_ds_rep_status /belle/user/<grid-user>/<YYMMDD>_<analysis>_rel9 -l
gb2_ds_get /belle/user/<grid-user>/<YYMMDD>_<analysis>_rel9 \
  -o <group-area>/<analysis>/data/rel9
```

大批量下载建议写成脚本后台执行，并记录日志：

```bash
nohup bash download_rel9.sh > download_rel9.log 2>&1 &
```
