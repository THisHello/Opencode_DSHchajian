---
name: mcrd-grid-submission
description: Belle II MC run-dependent (MCrd) signal MC 网格生产提交流程通用注意事项：prepare/count/test/register/upload/approve/DSS/Collection/profile，不绑定具体任务号。
---

# MCrd 网格提交通用 Skill

本文档是 Belle II **MC run-dependent (MCrd) signal MC** 的通用网格提交流程与注意事项。适用对象是 `mcrd_processing` 目录下的 `b2dp-*` 工具链，以及后续 DSS 注册。

**不要**把本文档绑定到某个具体 GitLab issue 或具体 EventType；使用时用占位符替换。

> 本文档只覆盖 grid/MCrd。**本地 LSF（bsub）sim+rec 生产**的磁盘配额、作业大小和输出验证，见 `mc-local-simrec-production`。

---

## 1. 整体流程

```text
b2dp-prepare-MCrd         生成 campaign 目录、grid json、steering、dec/sandbox
b2dp-count-generated-events
                          统计预计事件数/亮度
本地 test_steering        验证 steering 能跑通
b2dp-grid-register        注册 ProdID
b2dp-grid-uploadFile      上传 steering
b2dp-grid-approve         approve 生产
b2dp-register-dss-signal  注册 DSS 数据集（不建 collection）
gb2_ds_collection create  创建 Collection
gb2_prod_status / gb2_prod_summary
                          查看进度
```

---

## 2. 环境准备

- 生成配置：`basf2` 环境
- Grid 注册/上传/approve/DSS：`gbasf2` 环境
- 需要设置：
  ```bash
  export GB2_SETUP_SCRIPT=/cvmfs/belle.kek.jp/grid/gbasf2/pro/bashrc
  export RUCIO_ACCOUNT='<yourgriduser>'
  ```
- `GB2_SETUP_SCRIPT` 必须是 `.../pro/bashrc`：`grid_tools.get_gbasf2_env()` 会自动把它替换成同目录的 `bash_env`。旧文档里的 `.../pro/tools/setup.sh` 已经不存在，指向它会直接抛 `FileNotFoundError`。
- `b2dp-*` 脚本内部会把 `RUCIO_ACCOUNT` 固定成 `belle_dataprod`，父 shell 的值会被覆盖；只有手动跑 `gb2_*` 时才需要自己设。
- DSS/Collection 写入是例外：需要 `belle_dataprod` proxy 和对应的 production 授权，不要固定成个人账号，见 §6.2。
- 每个新 shell 都要重新 source 相应环境。

---

## 3. 生成生产配置

### 3.1 基础命令

```bash
./b2dp-prepare-MCrd \
  -c_d <dataset_config>.yaml \
  -c_g <signal_config>.yaml \
  [--minLumi 10000] \
  [-resub _v2]
```

- `-c_d`：dataset 配置，例如 run1-only 用 `config_dataset_proc16.yaml`，run1+run2 用 `config_dataset_proc16_prompt.yaml`。
- `-c_g`：signal/generic 配置。
- `--minLumi`：跳过亮度低于阈值的短 run，单位 nb。
- `-resub _v2`：为 `ProductionName` 加后缀，用于同一 EventType 的第二次及以后生产。

### 3.2 目录名

生成的目录名是：

```text
<campaign>_<gitlab>
```

例如 `<campaign>` 来自 signal config 的 `campaign`，`<gitlab>` 来自 `gitlab` 字段。

- 如果目录已存在，默认会 abort。
- `--force` 会删除旧目录并重建，**不是追加**。
- 需要保留旧文件时，应使用新的 `gitlab` 目录，或先备份旧目录。

### 3.3 `-resub` 的实际效果

- `-resub` 只改变 JSON 里的 `ProductionName`，例如：
  ```json
  "ProductionName": "..._v2"
  ```
- **不会**改变 steering/json 的文件名。
- 所以文件名不带 `_v2` 是正常的，关键看 JSON 里的 `ProductionName`。

### 3.4 只做 run1 / run2

- run1-only：`-c_d config_dataset_proc16.yaml`，signal config 用 run1 版本。
- run2-only：`-c_d config_dataset_prompt.yaml`。
- run1+run2：`-c_d config_dataset_proc16_prompt.yaml`。
- 注意 run1 和 run2 的 release 不同，`b2dp-prepare-MCrd` 会根据 exp 自动选择。

### 3.5 TotalLumi 校准

- `TotalLumi` 要填 prepare 实际选中的 run 的亮度和，而不是标称亮度。
- 第一次先填一个接近的值，跑完在 `logging.log` 里找：
  ```text
  lumi <actual> totalLumi <value> ev required <N>
  ```
- 把 `TotalLumi` 改成打印出来的 `<actual>`，加 `--force` 重跑，`ev required` 才会等于请求的事例数。
- 例：标称 358.269 /fb 只得到 36.65M；改成实际 357.2444 /fb 后得到 36.760M。
- 逐 run 取整会让总数比请求值多几个，属正常。

### 3.6 非默认 release

- 共享 `b2dp-prepare-MCrd` 会忽略 dataset config 里每个 bucket 的 `release`（那行被注释掉，run1/run2 是硬编码的）。
- 需要非默认 release 时，复制一份任务专用的 `b2dp-prepare-MCrd-<tag>`，把 release 解析改成优先读 `bucket_config['release']`，不要改共享脚本。
- 生成后逐个检查 JSON 的 `Release` 是否等于 dataset config 里的值。

### 3.7 campaign 名

- signal config 的 `campaign` 必须是 DIRAC 里 active 的 campaign 名，例如 `MC16rd_signal`。
- DP 申请描述里的 `campaign = MC16rd` 不是可注册的 campaign 名，直接写它会被 `gb2_prod_register` 拒绝。

---

## 4. 生成后检查

### 4.1 目录结构

```bash
ls <campaign_dir>
```

应包含：

```text
<dataset_config>.yaml
<signal_config>.yaml
exp*/                # 每个实验/能量点一个目录
logging.log
```

如果没有某个 exp 目录，通常是配置里没有对应能量点或 dataset 配置缺失。

### 4.2 计数

```bash
./b2dp-count-generated-events --dir <campaign_dir>
```

统计每个 EventType 的事件数、亮度、run 数。总数可能比请求值多几个（逐 run 取整），属正常。

注册后可以用官方命令看每个 production 的预期事例数和体积：

```bash
gb2_prod_expected -p `seq <start> <end>`
```

注意它的 GB 是按 kB→1024² 折算的，和按十进制 GB 手算会略小。

### 4.3 本地测试 steering

```bash
cd <campaign_dir>/<exp_dir>
../../test_steering.sh <exp> <run>
# 或 release6
../../test_steering_rel6.sh <exp> <run> <release>
```

检查输出：

```bash
head -n 20 *.out
```

也可以：

```bash
../../check_steering.sh
```

`test_steering.sh` 不可用或需要指定 run 时，可以手动改一份 steering：

- `EventInfoSetter` 的 `expList/runList` 改成真实值；
- `bg_local` 指到 `.../beambg/sub*/*`（只写 `.../beambg/` 会匹配到目录而不是文件）；
- `basf2 steering.py -n 10 -o test.root`，检查 `Error Summary` 和输出 entries。

---

## 5. Grid 注册/上传/approve

### 5.1 注册

注册前先确认三件事，否则 `gb2_prod_register` 会直接拒绝：

1. release 在 DIRAC 白名单 `SoftwareReleases/Basf2_prod`：
   ```bash
   gb2_prod_releases
   ```
   看 `Available releases for production` 那一行。上面那张 `Release / Campaigns` 表是按已有 production 统计的历史表，不是白名单。
2. campaign 在 `Production/Campaigns/Active`：
   ```bash
   source /cvmfs/belle.kek.jp/grid/gbasf2/pro/bash_env
   python3 - <<'EOF'
   from BelleDIRAC.Client.helpers.common import initializeCS
   initializeCS()
   from DIRAC.ConfigurationSystem.Client.Helpers.Operations import Operations
   print(Operations().getValue("Production/Campaigns/Active", []))
   EOF
   ```
3. ProductionName 不与已有 production 冲突：
   ```bash
   gb2_prod_status -c <campaign> -s all -l | grep <EventType>
   ```
   如果同一 EventType 已经生产过，prepare 时加 `-resub _v2`（或 `_v3`）。

然后注册：

```bash
./b2dp-grid-register \
  --dir <campaign_dir> \
  -sconfig <signal_config>.yaml
```

- `-sconfig` 必须是 **campaign 目录内**的 signal config 文件名，不是外层路径。
- 脚本会遍历 signal config 中的 EventType，对每个 exp 目录里的 `grid_*.json` 执行 `gb2_prod_register`。
- 结果写入 `<campaign_dir>/register.log`，得到 ProdID。

`--dry` 不可用：它内部调用 `gb2_prod_register --dry`，而该命令只接受 `--dryrun`。需要预演时手动执行：

```bash
gb2_prod_register --dryrun <json>
```

### 5.2 上传

```bash
./b2dp-grid-uploadFile --dir <campaign_dir>
```

- 读取 `register.log`，对 OK 的 ProdID 执行 `gb2_prod_uploadFile -p <prodID>`。
- 结果写入 `upload.log`。
- 新版 gbasf2（6.2.0）在 register 时就会把 steering 和 sandbox 传到 SE，所以这里通常全部显示 `Already`，**不是失败**。用下面的命令确认两个文件都是 `Uploaded`：
  ```bash
  gb2_prod_listFile -p <prodID>
  ```

### 5.3 approve

```bash
./b2dp-grid-approve --dir <campaign_dir>
```

- 读取 `upload.log`，检查状态是否为 `ToApprove`，然后 `gb2_prod_approve -p <prodID>`。
- 结果写入 `approve.log`。
- approve 后 production 停在 `Approved`、chain ring 还是 `Registered`（`TransID=0`）是正常的：要等 submission agent 初始化，可能几小时到几天。用下面的命令看进度：
  ```bash
  gb2_prod_chains -p <prodID>
  ```
  `TransID` 非 0 才表示已经初始化；同 campaign 有其他 production 在 `Running` 说明 agent 在工作，不用重复 approve。

### 5.4 只处理 run1 或 run2

`b2dp-grid-register` 支持：

```bash
--exp run1   # 只处理 exp <= 26
--exp run2   # 只处理 exp >= 30
```

默认是 run1+run2。

---

## 6. DSS 注册与 Collection 创建

### 6.1 前提与环境

- 所有相关 ProdID 的 Status 都必须为 `Done`。
- 如果还有 `Running`，DSS 脚本会拒绝注册并提示：
  ```text
  Not all prodID are done for EventType ..., please check the status!
  ```

DSS 脚本（`b2dp-register-dss-signal` / `b2dp-create-collection`）需要 basf2 环境和 data 目录的 `setup.sh`：

```bash
cd <data 目录>
source /cvmfs/belle.cern.ch/tools/b2setup <release>
source setup.sh
export GB2_SETUP_SCRIPT=/cvmfs/belle.kek.jp/grid/gbasf2/pro/bashrc
cd DSS
```

只跑下面的手动 `gb2_*` 命令时，只需要 gbasf2 环境：

```bash
source /cvmfs/belle.kek.jp/grid/gbasf2/pro/bashrc
```

### 6.2 权限：必须用 `belle_dataprod` proxy

DSS 写入（`gb2_ds_searcher_create`、`gb2_ds_collection create`）在服务端要求 `ProductionManagement` 授权。普通分析 proxy（`DIRAC group: belle`，`properties: NormalUser`）会报：

```text
Unauthorized query ( 1111 : Unauthorized query)
```

检查：

```bash
gb2_proxy_info
# 需要 DIRAC group: belle_dataprod
# properties 里要有 ProductionManagement
```

没有时创建单独的 proxy，不要覆盖正在用的分析 proxy：

```bash
export X509_USER_PROXY=$HOME/.x509up_belle_dataprod
gb2_proxy_init -g belle_dataprod -v 24:00
```

`/tmp` 下的 proxy 换节点或重启后会消失，长期使用建议放在 home。

### 6.3 用脚本注册（标准路径）

```bash
./b2dp-register-dss-signal \
  -b <BGx1> \
  -c <campaign> \
  -r <prod_start> <prod_end>
```

- `-c` 必须和生产的 `Campaign` 一致，否则范围查询不到。
- `-r` 接受两个数字：起始和结束 ProdID。
- ProdID 范围从 `register.log` / `approve.log` 获取。

输出解读：

- 开头的 `df.head()` 只是整份 status 的前 5 行预览，不是过滤后的结果。
- 如果 `Registered events: []` 且 `NOT registered events: []`，说明 `-c` campaign 不对，或 ProdID 范围不在该 campaign 下。
- 如果某个 EventType 未注册，是因为还有 ProdID 未 `Done`。

脚本的两个环境陷阱：

1. **proxy group 不对会触发交互式建 proxy**。`grid_tools.setup_proxy()` 发现 `DIRAC group != belle_dataprod` 时会执行 `gb2_proxy_init -g belle_dataprod`，非交互环境会卡住或失败。
2. **脚本会重建 gb2 环境**。`get_gbasf2_env()` 通过 `bash_env` 生成子进程环境，`X509_CERT_DIR` 和 `RUCIO_HOME` 会被重置为 cvmfs 的值，父 shell 里的 Rucio 证书绕过传不进去。结果是脚本内部的 `gb2_prod_show_metadata` 失败，生成 `metadata_failed_<prodID>.txt`。

两个陷阱都存在时，不要硬跑脚本，改用手动注册。

### 6.4 手动注册 fallback

每个 ProdID 两步：

```bash
cd <DSS 目录>
export X509_USER_PROXY=$HOME/.x509up_belle_dataprod
export X509_CERT_DIR=<合并后的 CA 目录>   # 见 6.5

for p in $(seq <start> <end>); do
  rm -f metadata_$p.txt metadata_failed_$p.txt create_failed_$p.txt
  gb2_prod_show_metadata -p $p -o metadata_$p.txt -e metadata_failed_$p.txt
  if [ -e metadata_failed_$p.txt ]; then echo "metadata failed: $p"; break; fi
  gb2_ds_searcher_create dataset -i metadata_$p.txt -e create_failed_$p.txt -bkg <BGx1>
  if [ -s create_failed_$p.txt ]; then echo "DSS create failed: $p"; cat create_failed_$p.txt; break; fi
done
```

检查每个 EventType 的 LPN 数是否等于该 EventType 的 prodID 数：

```bash
for i in <EventType1> <EventType2>; do
  echo "$i: $(gb2_ds_search dataset --data_type MC --campaign <campaign> --mc_event $i | grep -c '^/belle')"
done
```

`gb2_ds_searcher_create` 只写 DSS，不需要 Rucio；`gb2_prod_show_metadata` 需要 Rucio。

### 6.5 Rucio 证书问题

症状：

```text
SSL: CERTIFICATE_VERIFY_FAILED ... blrucio.sdcc.bnl.gov
rucio.common.exception.ServerConnectionException: Cannot connect to the Rucio server.
```

原因：BNL Rucio 服务器只发叶子证书，中间 CA 是 SSL.com 的 `SSL.com TLS Issuing RSA CA R1`，不在 grid 的 CA bundle 里。

两种绕过，按作用范围从小到大：

1. **只影响 Rucio 客户端**：在 home 建私有 `rucio.cfg`，把 `ca_cert` 指向包含 SSL.com 中间 CA 和根 CA 的 PEM 文件，然后：
   ```bash
   unset X509_CERT_DIR          # 关键：否则会覆盖 rucio.cfg 的 ca_cert
   export RUCIO_HOME=$HOME/.rucio_home
   ```
2. **只影响单条命令**：把 `X509_CERT_DIR` 指向合并后的 CA 目录：
   ```bash
   export X509_CERT_DIR=<grid CA 目录 + SSL.com 中间/根 CA>
   ```
   该目录必须已经 `c_rehash`，并且包含 IGTF CA，否则其他 grid 操作会失败。

注意：

- Rucio 的 `BaseClient` 优先读 `X509_CERT_DIR`，只有它为空才用 `rucio.cfg` 的 `ca_cert`。
- 不要把 `X509_CERT_DIR` / `RUCIO_HOME` 写进 `.bashrc`，只在需要的 subshell 或命令里设置。
- 这是服务端证书链问题，修好后应删除本地绕过。

### 6.6 创建 Collection

一个 EventType 一个 collection，不要把多个 EventType 混在一起。

生成 LPN 清单，标准方式（按 campaign + EventType，包含该 EventType 的全部 dataset）：

```bash
./b2dp-create-collection --campaign <campaign> --mc_event <EventType>
```

它只生成清单并打印一条 `/belle/collection/test/...` 的命令，不会直接建正式 collection；正式 collection 用下面的命令建在 `/belle/collection/MC/`。

只取某一段 ProdID（重生产或想排除旧样本时）：

```bash
gb2_ds_search dataset --data_type MC --campaign <campaign> --mc_event <EventType> \
  --production_id <start>:<end> \
  -o LPN_Collection_<campaign>_Signal_<EventType>_v1.list
```

检查行数：

```bash
grep -c '^/belle' LPN_Collection_<campaign>_Signal_<EventType>_v1.list
```

创建：

```bash
(
  unset X509_CERT_DIR RUCIO_ACCOUNT
  export X509_USER_PROXY=$HOME/.x509up_belle_dataprod
  export RUCIO_HOME=$HOME/.rucio_home
  yes Y | gb2_ds_collection create \
    /belle/collection/MC/<campaign>_Signal_<EventType>_v1 \
    -i LPN_Collection_<campaign>_Signal_<EventType>_v1.list \
    --description "Collection for Signal EventType <EventType> - MC campaign <campaign>"
)
```

- 建在 `/belle/collection/MC/`，不是 `test`，与现有 signal collection 一致。
- `yes Y` 回答确认；`rc=141` 是 `yes` 被 SIGPIPE 关闭，不是错误。
- 不传 `--int_lum`，signal collection 的 `int_luminosity` 保持 None。
- `unset X509_CERT_DIR` 是必须的，否则 6.5 的私有 `ca_cert` 不生效。

### 6.7 验证 Collection

```bash
(
  unset X509_CERT_DIR RUCIO_ACCOUNT
  export X509_USER_PROXY=$HOME/.x509up_belle_dataprod
  export RUCIO_HOME=$HOME/.rucio_home
  c=/belle/collection/MC/<campaign>_Signal_<EventType>_v1
  gb2_ds_search collection --get_metadata $c | grep -E "^name|^description|^account|^availability"
  gb2_ds_search collection --list_datasets $c | grep '^/belle'
  echo "datasets: $(gb2_ds_search collection --list_datasets $c | grep -c '^/belle')"
)
```

检查：

- dataset 数 = 该 EventType 的 prodID 数（每个 exp 一个 dataset）；
- exp 覆盖完整；
- `availability: AVAILABLE`；
- 内容与 `metadata_<prodID>.txt` 里的 `dataset` 列逐条一致。

### 6.8 v2 / 重复生产注意

- 同一 EventType 可以有多个 production，只要 `ProductionName` 不同。
- 第二次及以后生产使用 `_v2`、`_v3` 后缀。
- **不要删除旧的 DSS / Collection**，除非申请人明确要求。
- 新的 Collection 名要不同，例如：
  ```text
  <campaign>_Signal_<EventType>_v2
  ```
- 也可以把 v1+v2 放进一个新 collection，但名字仍要与旧 collection 不同。

### 6.9 使用修复后的 DSS 脚本

- 如果 `b2dp-register-dss-signal` 出现 stdout 解析错误，确认使用的是修复后的版本（采用 JSON 输出），而不是旧的 csv 解析版本。

---

## 7. 查看进度

```bash
gb2_prod_status -p `seq <start> <end>`
gb2_prod_status -c <campaign> -g signal -s all
gb2_prod_summary -p `seq <start> <end>` --type
gb2_prod_chains -p <prodID>          # TransID 非 0 表示已初始化
gb2_prod_listFile -p <prodID>        # sandbox / steering 是否 Uploaded
gb2_prod_expected -p `seq <start> <end>`   # 预期事例数与体积
```

---

## 8. 常见参数与注意事项

### 8.1 `special_request`

| 配置 | 行为 |
|---|---|
| 不设置 | 使用 `b2dp_generators.py` 生成标准 generator |
| `'generator'` | 使用 `b2dp_generators_special.py` 生成特殊 generator，仍用默认 steering 模板 |
| `'template'` | 不自动生成 generator，把 `GENERATORTOBEREPLACED` 置为 `dummy`，使用 `-tmplt_str` 指定的自定义模板 |

- `dummy` 只是占位值，若模板里没有 `GENERATORTOBEREPLACED`，不会出现在最终 steering 中。
- 使用特殊 generator 时，需要把新 EventType 分支加到 `b2dp_generators_special.py`。

### 8.2 `NewDecfile_format`

- `NewDecfile_format: dec` 表示使用本地 `<EventType>.dec`。
- `NewDecfile_format: dat` 用于 KKMC/TauolaBelle2 的 dat 文件（例如 tau-pair 的 `34xxxxxxxx.dat`）。
- 脚本会：
  - 检查当前目录是否存在该 dec/dat 文件；
  - 复制到每个 exp 子目录；
  - 加入 grid `InputSandboxFile`。
- steering 中应引用 `./<EventType>.dec` 或 `./<EventType>.dat`，不要用 `b2.find_file('decfiles/dec/...')`。
- dat 的 steering 写法：
  ```python
  decfile = b2.find_file('./<EventType>.dat')
  ge.add_kkmc_generator(path=main, finalstate='tau-tau+',
                        signalconfigfile=decfile, eventType="<EventType>")
  ```
- dat 文件头 `* MCEventType:`、文件名、JSON 的 `MCEventType` 三者必须一致。

### 8.3 PHOKHARA / ISR

- 使用 `ge.add_phokhara_evtgen_combination` 时，如果信号是 ISR 过程，必须保留：
  ```python
  isr_events=True
  ```
- 通常还需要：
  ```python
  min_inv_mass_vpho=minMass
  max_inv_mass_vpho=10
  ```
- 若申请人要求，还需在 `PhokharaInput` 里加：
  ```python
  m.param('MinInvMassHadronsGamma', 8**2)
  ```

### 8.4 能量点

- `BeamEnergy_NumEvents` 可以按能量点分别写：
  ```yaml
  BeamEnergy_NumEvents:
    4S: <N>
    4S_offres: <N>
    5S_scan: <N>
  ```
- 也可以写总事件数并指定能量点：
  ```yaml
  BeamEnergy_NumEvents:
    Inclusive: <N>
  Inclusive_BeamEnergy: ['4S', '4S_offres', '5S_scan']
  ```
  `Inclusive` 表示所有指定能量点**合计** N 个事件，按亮度比例分配。
- 如果要求“每个能量点各 N”，必须分开写。

### 8.5 dec 文件头

- 文件名和文件内 `# EventType:` 必须一致，避免后续混淆。
- 包含 charge conjugate 时，dec 文件里应有两个分支。

### 8.6 新 EventType 编号与未合并的 dat/dec

- 如果 WG 要求“新建一个 MC type number”，编号由 WG 专家在 decfiles MR 里新增 `<EventType>.dat`（TauolaBelle2 在 `decfiles/dec/TauolaBelle2/`）。
- 不要复用标准 generic 的编号：例如 tau-pair generic 是 `3400100040`（BBB、`IPHSPAC=0`、寿命 +0.33 fs），PHSP 样本需要新编号。
- 新编号先查唯一性：
  ```bash
  gb2_ds_search dataset --data_type mc --mc_event <EventType>
  ```
  返回 `No matching datasets found` 才可用；再在 production DB 里 grep 一遍。
- 如果 dat/dec 的 MR 还是 Draft，release 里没有这个文件。生产本身不受影响（steering 用沙箱里的文件），但 release 里查不到这个编号，DSS 注册和长期复现要注意，应推动 MR 合并。

---

## 9. 快速检查清单

- [ ] 当前目录是 `mcrd_processing`？
- [ ] `GB2_SETUP_SCRIPT` 指向 `.../pro/bashrc`？
- [ ] `-c_d` 是否对应 run1/run2 范围？
- [ ] `-c_g` 的 `campaign` / `gitlab` 是否符合预期目录名？
- [ ] `campaign` 在 `Production/Campaigns/Active` 里？
- [ ] release 在 `SoftwareReleases/Basf2_prod` 里？
- [ ] 同一 EventType 的 `ProductionName` 是否已存在（需要时加 `-resub`）？
- [ ] 信号配置里的 `special_request` 是否正确？
- [ ] `b2dp_generators_special.py` 中是否有对应 EventType 分支？
- [ ] 本地 `.dec` 文件是否存在、文件名是否正确？
- [ ] `isr_events=True` 是否保留？
- [ ] 能量点是否按申请人要求设置？
- [ ] 生成目录中是否包含所有 exp 目录？
- [ ] JSON 中 `ProductionName` 是否带 `_v2`（如需重提交）？
- [ ] JSON 的 `MCEventType` 与 dat/dec 文件头一致？
- [ ] approve 后用 `gb2_prod_chains` 确认 `TransID` 已非 0？
- [ ] `register.log` / `upload.log` / `approve.log` 状态是否 OK？
- [ ] DSS 注册前所有 ProdID 是否 `Done`？
- [ ] `-c` 是否与生产 Campaign 一致？
- [ ] DSS/collection 写入是否使用 `belle_dataprod` proxy（含 `ProductionManagement`）？
- [ ] 每个 EventType 是否单独一个 collection？
- [ ] collection 的 dataset 数是否等于该 EventType 的 prodID 数？
- [ ] collection 内容是否与 `metadata_<prodID>.txt` 逐条一致，`availability` 是否为 `AVAILABLE`？
- [ ] 是否保留了旧 v1 collection / DSS？
