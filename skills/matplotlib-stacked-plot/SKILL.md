---
name: matplotlib-stacked-plot
description: matplotlib 画 MC 堆叠 + data + data/MC ratio 的排版经验（字体、颜色、图例、坐标轴刻度与数字标注、PDF 字体嵌入、自检）；含 x 轴数字挤在一起时的处理。
---

# matplotlib 堆叠图 Skill

适用于“MC 成分堆叠 + data 点 + 下方 data/MC ratio”的 matplotlib 图。
不绑定具体分析；RooFit/ROOT 的图仍用 ROOT 风格，本文只记录 matplotlib 的经验。

---

## 1. 画布与字体

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.gridspec import GridSpec
from matplotlib.ticker import FormatStrFormatter

plt.rcParams["pdf.fonttype"] = 42
plt.rcParams["ps.fonttype"]  = 42
```

- `pdf.fonttype=42` 嵌入 TrueType，避免 PDF 里的 Type 3 字体。
- 常用尺寸：`figsize=(7.6, 7.4)`（主图 + ratio），`dpi=160`。
- 字号建议：
  - 轴标题 14；
  - 刻度 11；
  - 图例 8–9；
  - 图内注释 10–13。

---

## 2. 主图 + ratio 的布局

```python
fig = plt.figure(figsize=(7.6, 7.4))
gs = GridSpec(2, 1, height_ratios=[3.4, 1.0], hspace=0.06)
ax  = fig.add_subplot(gs[0])
axr = fig.add_subplot(gs[1], sharex=ax)
```

- `hspace=0.06` 让上下两图靠紧；
- 主图隐藏 x 刻度标签，ratio 图显示；
- `fig.subplots_adjust(left=0.11, right=0.98, top=0.98, bottom=0.10)`；
- 主图 y 轴留 1.3–1.4 倍最高点，给 legend 空间。

---

## 3. 堆叠与数据点

```python
bottom = np.zeros_like(data)
for c in order:
    ax.bar(centers, h[c], width=bin_width, bottom=bottom,
           color=colors[c], edgecolor="black", linewidth=0.25,
           align="center", label=labels[c])
    bottom += h[c]

ax.errorbar(centers, data, yerr=np.sqrt(np.maximum(data, 0)),
            fmt="o", color="black", markersize=3.2, capsize=0, zorder=20,
            label="Data")
```

- `width` 必须等于 bin 宽，避免条之间有空隙或重叠；
- `edgecolor="black", linewidth=0.25` 让相邻成分有细边界；
- data 放 `zorder=20`，保证在堆叠之上；
- ratio 用 `data / total`，误差用 `sqrt(data) / total`。

---

## 4. 坐标轴刻度与数字标注（重点）

### 问题

matplotlib 的自动 locator 会根据轴范围选步长。对 $\Delta E$ 这种
$[-0.20, 0.02]$ 的窄范围，它可能选 **0.025 或 0.02**，刻度数字挤在一起，
甚至出现 `-0.200, -0.175, -0.150, ...` 这种不好读的标签。

### 做法

**不要依赖自动 locator。** 对物理轴显式设置刻度：

```python
import numpy as np
from matplotlib.ticker import FormatStrFormatter

ticks = np.arange(-0.20, 0.201, 0.05)
ax.set_xticks(ticks)
ax.xaxis.set_major_formatter(FormatStrFormatter("%.2f"))
```

- $\Delta E$ 主图范围 0.40：0.05 步长 → 9 个标签，`7.6` 宽足够；
- 低端放大范围约 0.18：0.05 步长 → 4–5 个标签，刚好；
- **不要用 0.025 步长**，标签会挤；宁可少几个刻度；
- 统一两位小数，不要混用 0.1 和 0.05；
- 主图与 ratio 共享 x 时，主图 `ax.set_xticklabels([])`，
  但 ratio 图必须显示刻度，且 bottom margin 足够（≥ 0.10）；
- 检查最左/最右标签是否被画布裁掉：
  ```python
  fig.subplots_adjust(left=0.11, right=0.98)
  ```
  必要时把 `left` 加到 0.12–0.13。

### 其他轴

- ratio 图 y 轴固定 `[0, 2]`，画 `axhline(1, ls="--")`；
- 主图 y 轴 0 起，最大值取 `data+err` 和 stack 最大值，再乘 1.3–1.4；
- 如果 y 轴数字很大，考虑 `×10³` 或缩短标签，避免轴标题被裁。

---

## 5. 图例与注释

```python
leg = ax.legend(loc="upper right", ncol=2, fontsize=8.0, frameon=False,
                handlelength=1.4, columnspacing=1.2, borderpad=0.2)
leg.set_zorder(30)
```

- 不要边框；
- 不要压住 data：先看最高点，必要时把 y 上限放大或把 legend 移到空白角；
- 多成分时用 `ncol=2`；
- 图内注释放在数据低的区域，字号比轴标题小 2–4 pt；
- 归一化/拟合说明放在图底部小字（7–8 pt），不要挤进主图。

---

## 6. 颜色

一套可用的堆叠配色（按顺序）：

```python
colors = {
    "continuum":     "#7f7f7f",   # 灰
    "other":         "#c7c7c7",   # 浅灰
    "combinatorial": "#1f77b4",   # 蓝
    "direct":        "#2ca02c",   # 绿
    "xicstar":       "#bcbd22",   # 橄榄
    "xicprime":      "#ff7f0e",   # 橙
    "signal":        "#d62728",   # 红
}
```

- 同一物理成分在不同图里保持同一颜色；
- signal 放堆叠最上面，便于看峰；
- 灰色留给 continuum/other，避免和信号混淆。

---

## 7. 自检清单

- [ ] x 轴刻度是否显式设置？有没有 0.025 的挤字？
- [ ] 最左/最右刻度标签是否被裁？
- [ ] 主图 x 标签隐藏后，ratio 图是否还显示刻度？
- [ ] legend 是否压住 data 或 signal 峰？
- [ ] y 轴标题是否被左边裁掉？
- [ ] data 点是否在堆叠之上（zorder）？
- [ ] ratio 是否以 1 为中心，y 范围 0–2？
- [ ] PDF 是否嵌入 TrueType（`pdf.fonttype=42`）？
- [ ] 打开 PNG 目视检查四边、字号、图例。

---

## 8. 最小模板

```python
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.gridspec import GridSpec
from matplotlib.ticker import FormatStrFormatter
plt.rcParams["pdf.fonttype"] = 42

bins = np.linspace(-0.20, 0.20, 41)
centers = 0.5 * (bins[1:] + bins[:-1])
width = bins[1] - bins[0]
data = np.zeros_like(centers)
comp = {k: np.zeros_like(centers) for k in ["continuum", "combinatorial", "signal"]}

fig = plt.figure(figsize=(7.6, 7.4))
gs = GridSpec(2, 1, height_ratios=[3.4, 1.0], hspace=0.06)
ax = fig.add_subplot(gs[0])
axr = fig.add_subplot(gs[1], sharex=ax)

bottom = np.zeros_like(data)
for k in ["continuum", "combinatorial", "signal"]:
    ax.bar(centers, comp[k], width=width, bottom=bottom, label=k,
           edgecolor="black", linewidth=0.25, align="center")
    bottom += comp[k]
ax.errorbar(centers, data, yerr=np.sqrt(np.maximum(data, 0)),
            fmt="o", color="black", markersize=3.2, capsize=0,
            zorder=20, label="Data")

ax.set_xlim(-0.205, 0.205)
ax.set_ylabel("Events / 10 MeV", fontsize=14)
ax.tick_params(labelsize=11)
ax.set_xticks(np.arange(-0.20, 0.201, 0.05))
ax.xaxis.set_major_formatter(FormatStrFormatter("%.2f"))
ax.set_xticklabels([])
ax.legend(loc="upper right", fontsize=8, frameon=False)

ratio = np.divide(data, bottom, out=np.zeros_like(data), where=bottom > 0)
axr.axhline(1.0, color="black", ls="--", lw=1)
axr.errorbar(centers, ratio, yerr=np.divide(np.sqrt(np.maximum(data, 0)), bottom,
             out=np.zeros_like(data), where=bottom > 0),
             fmt="o", color="black", markersize=3)
axr.set_ylim(0, 2)
axr.set_xlabel(r"$\Delta E$ [GeV]", fontsize=14)
axr.set_ylabel("Data / MC", fontsize=12)
axr.set_xticks(np.arange(-0.20, 0.201, 0.05))
axr.xaxis.set_major_formatter(FormatStrFormatter("%.2f"))
axr.tick_params(labelsize=11)

fig.subplots_adjust(left=0.11, right=0.98, top=0.98, bottom=0.10)
fig.savefig("stack.png", dpi=160)
fig.savefig("stack.pdf")
```
