---
name: belle-note-access
description: 按编号、主题或官方链接查找 Belle Note 和 Belle II Note，区分公开论文及内部原稿，使用相应的成员登录流程，核验并归档下载的原件。适用于旧 Belle 的 gn 归档和 Belle II PubDB。
---

# Belle 与 Belle II Note 访问

先确定用户要找的实验、文档编号及版本。`Belle Note 875` 进旧 Belle 归档，`BELLE2-NOTE-…` 进 Belle II PubDB。只有题目或物理道时，用题目、作者或过程找候选，再核对封面与引文。用户只要网页时，返回官方记录或原件链接和所需登录入口。用户要打开或保存原稿时，复用当前获准访问的会话和已有原件，按需取档。

## 旧 Belle 成员归档

1. 从 [Belle 官网](https://belle.kek.jp/) 的 **Belle members only** 进入，沿成员页面上的 Note 链接定位。已知官方原件 URL 时可以直达。已核实的例子有 `https://belle.kek.jp/secured/belle_note/gn<N>/<file>.ps.gz`（按索引或引文确认编号与文件名）。文件名从索引、引文或已有可信链接确认。目录打不开时，检查索引或已知原件 URL，保留原始文件名。
2. 匿名访问 `https://belle.kek.jp/secured/belle_note/` 及上面两个原件 URL 会收到 `401` 和 HTTP **Digest** 挑战。在已有访问权限的 KEKCC 登录终端，用户可用 成员归档的现场说明文档 查阅现场登录说明。访问 Note 时按说明使用对应归档的组别。本项目已验证第二组适用于上述 Note 入口，仍以现场说明和当前挑战为准。让获授权的用户在自己的终端或浏览器里查阅和输入。凭据留在私有会话中。
3. Digest 通过后，站点可能再要求验证邮箱。确认用户指定的地址，用同一个浏览器会话完成当前验证码表单，优先由用户直接输入最新邮件的验证码。用站点实际回执确认邮件是否已经触发。重新打开表单或要求重发后，按新挑战处理。验证码和会话 cookie 只用于当前认证，避免将整页认证请求或响应写入日志。
4. 认证完成后重新打开目标原件。保存前核对响应内容，确保下载的是文档数据。若卡在 `401`，先检查是否用了对应路径的 Digest 凭据。若跳到邮箱页，先确认前一阶段成功及会话仍在。若已认证却收 `403`，记录该文档当前访问受限并查官方入口或已有授权副本。公开替代从 [Belle 期刊目录](https://belle.kek.jp/bdocs/b_journal.html) 和 [Belle 会议稿目录](https://belle.kek.jp/bdocs/b_conf.html) 查找，注明是公开稿及其编号。

## Belle II PubDB

1. 入口为 [Belle II Collaborators 的 pubDB](https://www.belle2.org/internal_links/) 和 [PubDB](https://pubdb.belle2.org/)。未登录时会进入 [公开文档目录](https://docs.belle2.org/pub_data/documents/)。先用 **Document number** 输入完整 `BELLE2-NOTE-…`，然后按需用 **Title or abstract**、作者、工作组和类别缩小结果。公开搜索可从已验证的 [文档号查询示例](https://docs.belle2.org/pub_data/documents/?number=BELLE2-NOTE-PL-2019-012) 开始。公开目录空结果只说明当前查询范围内没有匹配。
2. 内部 Note 从 PubDB 页面点 **Login**，沿官方跳转用用户自己的 Belle II/DESY 账号及页面要求的 MFA 登录。当前登录入口已核实跳转至 DESY Keycloak。遇到提示外部网络访问受限时，按 [官方服务访问指引](https://www.belle2.org/internal_links/access_to_services_and_tools/) 处理，或参考 [Belle II 账号和 MFA 帮助](https://public.belle2.org/)。若账号能登录但目标不可见，核对文档号、所处目录、过滤条件及该文档访问权限。
3. 从记录页选择用户所需的附件版本，再用该版本实际列出的下载链接。PubDB 记录页的数字 ID、`BELLE2-NOTE-…` 文档号和附件版本分别核对。将记录页链接、文档号、附件名和实际版本写入来源记录。对照历史分析时，优先取被引版本并记录是否有更新。

## 原件验收

- 网页登录提示可能作为 HTML 随 `200` 返回。对 `.ps.gz` 先用 `gzip -t` 检查。将 `gzip -cd` 输出保存为 `.ps`，再以 `ps2pdf -dSAFER` 生成阅读副本。对 PDF 用 `pdfinfo` 确认可解析，并检查封面、作者、日期和页数。旧稿公式可能在 `pdftotext` 中丢字，核对公式、图注和切选时查看原页。
- 保存用户需要的原始文件、可读副本和来源信息。记录官方链接、版本或日期、访问日期和原件的 `sha256sum`。旧 Belle 封面缺 Note 号时，用归档路径与可信引文交叉确认。若要给外部读者，先确认该版本允许外发，再选合适的公开稿或获授权附件。

成员路径取档前需确认对应归档凭据有效。本次核对验证了匿名 Digest 挑战、Belle II 公开文档号检索和 DESY 登录跳转。Belle II 成员登录后的记录和权限由实际会话确认。
