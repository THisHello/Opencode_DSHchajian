# 从谱形到产额

**先确认谱量。** 对异常堆积查原始变量、单位、参考系、分箱与上游截断，尤其是物理阈值或切选门落在箱内时，用逐事件量核验边界与通过数（例如低质量候选可能满足实测子质量之和而低于名义质量之和）。质量约束会改变质量谱，研究分辨或旁带须保留拟合前质量并说明约束作用在哪一级。用不同粒子质量假设检查反射（如 $K_S^0\leftrightarrow\Lambda$、$\Omega^-\leftrightarrow\Xi^-$、$D^+\leftrightarrow D_s^+\leftrightarrow\Lambda_c^+$）。若有粒子未重建，先界定可见量和可推断量，例如有两个未测中子的双 $\pi$ 谱只直接描述可见系统。[Belle II 顶点拟合教程](https://training.belle2.org/online_book/basf2/vertex_fitting.html)

**按来源选对照。** 无标记双光子双共振末态可用二维子质量或侧带拆分双真、单真和组合成分，用质心系全系统横动量及控制样本检验排他性，再用总质量研究结构。低横动量的连续产生同样能含两个真共振。检验侧带转移、阈值、接受度、质量分辨和背景形状后，再判断是否支持新态。[Belle ηη 与 VV 的具体做法](method-evidence.md) · [双光子诊断](../../two-photon-analysis/references/physics-diagnostics-and-selection.md)

**验证拟合。** 选优、质量窗或背景抑制可能改变拟合变量的背景形状。按实际选择比较控制区谱形。采用连续谱分类器时核对剩余事例对象（ROE）的定义、训练与验证样本的独立性，以及分类器输出和拟合量的相关性。用参考信号校准峰位或分辨率；若成分可混淆，用独立模拟或已知混合注入检验产额回收和误差。拟合对替代背景或馈入假设敏感时，给出变化及可约束的量。[basf2 连续谱抑制](https://training.belle2.org/analysis/doc/ContinuumSuppression.html) · [Belle Λc 测量的拟合偏差检验](https://doi.org/10.1103/PhysRevD.107.032004)
