---
name: belle2-note-and-plotting
description: Belle/Belle II 初步分析报告、内部 Note 写作、研究报告去包装自查，以及 ROOT/RooFit/matplotlib/LaTeX 绘图与排版规范（含 sideband、inclusive MC 叠加图与背景线）。
---

# Belle / Belle II Note 写作、作图与论证自查

本技能整合了日常 Belle / Belle II 内部 Note 写作规范、ROOT/RooFit/LaTeX 绘图排版经验，以及面向同行讨论的物理论证自查清单。按当前任务需要读取对应专题，不把所有检查项机械套用到每次输出。

---

## 按需查阅指引

| 当前任务 | 查阅文件 |
| :--- | :--- |
| 逐道制作信号 MC、真数据及比较图，标最终 cut，核对 N−1 谱和逐页图注 | [分析报告的切选与谱图](references/study_plot_conventions.md#分析报告的切选与谱图) |
| 撰写或修改 Belle / Belle II 内部 Note（内容取舍、公式公因子、LaTeX 大图大表 `resizebox`、子图宽度） | [内部 Note 写作规范](references/belle2_note_writing.md) |
| 绘制信号区或旁带谱、数据与分层 generic MC 比较图，确定过程权重与比值分母 | [Study 绘图约定](references/study_plot_conventions.md) |
| 解决 ROOT 画布像素补偿、RooFit `RooSimultaneous` 背景线归一化、图例、字号与 LaTeX 排版细节 | [通用绘图设置](references/general_plotting_settings.md) |
| 非交互式 shell 下可靠启动 `root`（自动 `b2setup` 并验证 PATH） | [scripts/run_root.sh](scripts/run_root.sh) |
| 审校选题报告、Note 物理动机、组会汇报或申请书的论证扎实度与“去空话”表达 | [物理论证与写作自查](references/physics-writing-audit.md) |

---

## 通用底线

1. **变量、实验与通道不写死**：各分析的观测量、能区与通道以当前项目的 `study.md` / 分析配置为准，参考文档中的具体路径与示例仅作格式对照。
2. **后台证据完整，前台表达克制**：内部 Note 与同行讨论稿按物理逻辑组织，不堆砌无关拟合参数表，也不把后台审计标签或过程账本原样贴进正文。
3. **图表先核再贴**：修改画图脚本后核对实际生成的 PNG/PDF 尺寸、图例遮挡、坐标轴单位。给用户本人看的报告默认可直接展示信号区真数据，包括初报；用户明确要求盲化的版本按指定范围遮蔽。
