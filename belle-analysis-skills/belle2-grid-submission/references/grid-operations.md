# Belle II Grid 操作与实测

## 预检与小样往返

沿用项目验证过的 Grid 环境。下例适用于每个作业读一个官方文件的分析，在 staging 目录把文件名、项目名和 release 换成本次值，并按 steering 补齐实际 sandbox 文件及参数。

```bash
gb2_proxy_info
gbasf2 steering.py -p "$project" -s "$release" --input_dslist lfns.txt -n 1 --dryrun
```

正式提交沿用核对后的参数，去掉 `--dryrun`，保存输出回执。2026-11-28 的个人组预检通过后，首批四个作业仍在 worker 读入前遇到字符串转换错误。修复后四份输入均读至 EOF 并回收，共 966,472 条。[四份文件的回读回执](<work_dir>/<hyperon_analysis>/runs/belle2/2026-11-28/full_preparation/grid/validated.json)

## 项目与内部块

`-i` 选择 collection，`--input_dslist` 提供输入清单，`-n` 控制每作业的输入文件数。用提交摘要的首作业输入、文件总数和正式作业数核对实际分组，scout 单列。同样走 `-i`，Luminosity 的 Exp. 37 批次为 7,939 份对 7,939 个作业，某三体衰变分析的一个 Run 2 批次用 `-n 4` 将 3,606 份分为 919 个作业。多文件可摊薄启动及输出开销，同时增加失败时的重读量；先确认 steering 和回收程序支持逐输入对账。要比较两个入口的提交速度，使用同一组输入、相同作业粒度与一致的回执计时范围。[Luminosity 回执](<work_dir>/Data/Luminosity/subInfo/exp37_1) · [Run 2 回执](<work_dir>/Data/<analysis_b>/belleII/Submitinfo/260405_v2/run2)

按当次客户端、个人组和服务配置核对 `GBasf2/MaximumJobsInSubmission`、`GBasf2/MaximumJobsPerBlock` 和服务端 `MaxParametricJobs`。前两项分别影响客户端一次可接受的项目规模和拆块大小；第三项限制一次参数化作业提交。站点匹配和同时 Running 的数量另看 DIRAC 实际状态。

2026-11-28 的配置读数分别为 60,000、1,000 和 2,000。一次 2,000 作业的正式项目取得两块各 1,000 个 JobID。按 `gb2_job_status -p "$project"` 的实际 ID 集合和每块回执核数，块间允许有间隔。两块的产物分别出现在 `sub00` 和 `sub01`，各有一份通过 ROOT 回读；在该次抽查时，全项目仍在执行。取得提交回执耗时 828.40 秒，同类三个 500 作业项目的中位耗时乘四为 863.16 秒。这是提交环节的一次对照，评估端到端收益还需看实际完工及归档时间。[项目测量](<<work_dir>/<analysis>/runs/belle2/2026-11-28/full_preparation/production/m0230_0233/scale_measurement.json>) · [两块输出抽查](<<work_dir>/<analysis>/runs/belle2/2026-11-28/full_preparation/production/m0230_0233/scale_probe.json>)

## 逐文件回收与故障恢复

- 提交中断时先查 `gb2_job_status -p "$project"`。保留已登记块，将实际作业对应回冻结输入；对应关系仍不明时保留待核状态，避免重复投放。
- 工作者失败时，用 `gb2_job_status -j "$job_id"` 和 `gb2_job_output -j "$job_id"` 查看当前尝试。已确认的瞬时条件服务超时可按原 JobID 用 `gb2_job_reschedule` 有界重排。多份输入都在同一处报代码错误时，先修复并验证一份代表性输入。上传或下载失败先检查目录登记、实际副本和本地暂存，完整副本可直接继续回收。
- Rucio 按精确文件 DID 下载时可能在目标目录下保留完整逻辑路径。按下载回执定位实际文件，核对字节和 Adler-32 后再归档。小批以实际提交文件为验收分母，全量空间才以相应分组的可提交清单为外推分母。案例中两个 500 文件项目的 1,000 份输出全部核对，共 459,750,239 条输入，ROOT 合计约 2.06 GB。[千文件验收与预算](<<work_dir>/<hyperon_analysis>/runs/belle2/2026-11-28/full_preparation/FIRST_1000.md>)
