# Token Cost Estimate & Budget Limit · TokenLid

Token cost estimate, API cost usage tracker and spend limit: estimate task cost from local history, track DeepSeek API peak/off-peak/cache token usage across subagents, warn at 80% and stop runaway agents at 100%.

![TokenLid Live UI Demo](https://www.zhiyuanv.com/gifs/demo-tokenlid-en.gif)

## Features

- Estimate a task's cost range before it runs from your own past sessions
- Add up each task's token spend step by step on your computer
- Account for DeepSeek peak, off-peak and cache-hit rates
- Warn at 80% of the task budget; stop further tool calls at 100% in DeepSeek Harness and Claude Code
- Refuse the same tool call with the same arguments repeated 4 times in a row
- Session logs and token counts are read on your computer and never uploaded
- Count subagents in the task that started them, and count history copied into resumed sessions only once

# Token费用预估与预算止损 · TokenLid

给 agent 的每个任务设一个预算：开跑前按你本机的历史会话估一个费用区间；跑的过程中按 DeepSeek 官方价（高峰 / 空闲、缓存命中 / 未命中）逐步累计本任务花了多少；到 80% 提醒，在 DeepSeek Harness 和 Claude Code 里到 100% 拒绝后续工具调用。预估是按历史推算的参考值，不保证实际花费。

![费用预估·TokenLid 真实界面演示](https://www.zhiyuanv.com/gifs/demo-tokenlid-zh.gif)

## 能做什么

- **开跑前预估**：拿任务说明和本机历史任务比相似度（中文按字的二元组、英文按词，到处都有的词分量小），取相似的任务，历史够多时再掺进说明长短接近的（没有相似的就取最近 30 个），把它们用掉的 token 数按你选的模型和**现在**的时段价格重新计价，给出 P25–P90 区间和中位数；DeepSeek 模型还会说现在是不是高峰、几点切换、换个时段跑大约多少钱。历史来源：DeepSeek Harness 的 `~/.dsh/sessions`、Claude Code 的 `~/.claude/projects` 和 Codex 的 `~/.codex/sessions`。
- **按任务计费**：用户发一条消息算一个新任务；只回复“继续”“接着做”“continue”之类算给当前任务追加预算（默认追加原预算的一半），不另开任务。
- **算得对**：续接、分叉会话时复制过去的旧记录只算一次；子代理的花费算进派它的任务；失败重试、压缩上下文的请求也计。
- **到线就停**（见下表，各宿主能做到的不一样）：80% 提醒；100% 拒绝后续工具调用，拒绝理由告诉模型停下来汇报进度；DeepSeek Harness 里到 120%（可调）连模型请求也暂停。
- **循环检测**：同一个工具、参数完全相同的调用连续第 4 次（可调）不执行。只比较参数的散列值，不保存参数原文。
- **查历史**：最近各个任务花了多少、调用了几次模型和工具；页面上还有今天和近 7 天的合计。只列数字。
- **价格表**：内置 DeepSeek、Claude 和 OpenAI 的官方价，可以在 `~/.tokenlid/settings.json` 的 `prices` 里补充或覆盖。

## 各宿主能做到什么

| 宿主 | 预估、查历史 | 提醒 | 到 100% 叫停 | 怎么做到的 |
| --- | --- | --- | --- | --- |
| DeepSeek Harness | ✓ | 右侧栏面板变色 | ✓ 拒绝工具调用；到 120% 暂停模型请求 | 插件包 `dsh-token-cost-budget-limit-tokenlid` 监听 `session/event` 计费，在 `tools/pre-execute` 返回拒绝，在 `llm/stream` 不发出请求 |
| Claude Code | ✓ | 过 80% 时显示一行提示 | ✓ 拒绝工具调用；**拦不住只输出文字的回复** | 插件里的 `UserPromptSubmit` 和 `PreToolUse` 钩子：读本会话和它的子代理日志里新增的 usage，超了就返回 `deny` |
| Cursor、Codex | ✓ | 只能问 `get_budget_status` | ✗ 不能自动叫停 | 只有 MCP 工具，没有可用的拦截钩子 |

`tokenlid install` 装到 Claude Code 时，会同时把这两个钩子写进 `~/.claude/settings.json`（`uninstall` 时撤掉，别人的钩子不动）。Claude Code 插件包（`dist/claude-code/tokenlid`）自带同样的钩子，两种装法只用一种，否则同一次调用会被记两遍。

## 价格

价格表查询日期 **2026-12-21**，以官方页面为准：

- DeepSeek（元 / 百万 tokens，[官方价格页](https://api-docs.deepseek.com/zh-cn/quick_start/pricing)）：

  | 模型 | 时段 | 缓存命中 | 缓存未命中 | 输出 |
  | --- | --- | --- | --- | --- |
  | deepseek-flash | 高峰 | 0.04 | 2 | 8 |
  | deepseek-flash | 空闲 | 0.02 | 1 | 4 |
  | deepseek-v4-pro | 高峰 | 0.30 | 9 | 27 |
  | deepseek-v4-pro | 空闲 | 0.15 | 4.5 | 13.5 |

  高峰：北京时间周一至周五（不含法定节假日）9:00–12:00、14:00–18:00，其余为空闲时段。旧名 deepseek-v4-flash 按 Flash 计。内置 2026、2027 年法定节假日（2027 年依据：[国务院办公厅通知](https://www.gov.cn/zhengce/content/202611/content_7085101.htm)）；调休上班的周末按“周一至周五”的字面算空闲。
- Claude（美元 / 百万 tokens，[Anthropic 价格页](https://platform.claude.com/docs/en/about-claude/pricing)）：输入、5 分钟和 1 小时缓存写入、缓存命中、输出分别计价；Haiku 5.5 超过 10 万 tokens 的请求、加速模式按官方的另一档价。
- OpenAI（美元 / 百万 tokens，[OpenAI 价格页](https://developers.openai.com/api/docs/pricing)）：给 Codex 的日志计价，输入超过 27.2 万 tokens 的请求按长上下文价。

金额都是按 **API 官方价**折算的。用 DeepSeek 账号登录、Claude 订阅套餐、赠送额度时，实际扣费方式不同，仅供参考。人民币和美元之间按设置里的汇率（默认 7.1）折算。

## 收费

- **免费**：设预算、逐步计费、80% 提醒、100% 叫停、追加预算、循环检测、价格表、算一份会话日志的花费，在命令行、MCP 工具和各宿主的插件里都不需要登录。
- **Pro**：开跑前预估和历史花费查询（命令行 `estimate`、`history`，MCP 工具 `estimate_task_cost`、`list_task_costs`，本机页面）。
- **内置示例不用开通**：免费次数用完后，本机页面的“一键试玩示例”（以及 `?demo=1`）仍然给出完整的预估结果，用的是随包的虚构任务和虚构历史，不读你的会话日志。
- 没有 Pro 时，预估和历史花费可以免费用 3 次，无需登录：预估一个任务算一次（同一句任务说明两小时内换模型再估还是同一次），看历史花费算一次，给不出金额区间的预估和内置示例不计次。用完后需要 Pro：¥19.9 终身买断，海外 $5。页面直接显示微信收款码，付款后立即开通，之后可以绑定邮箱。
- 此前已买断的用户权益不变，永久有效。

## 隐私

预估、计费、拦截全部在本机计算，**不经过模型**；会话日志、token 数、金额和对话内容都不上传。会联网的只有账号这一层：Pro 的状态、登录和开通、匿名的使用次数，以及打开本机页面时取一份其他云帆产品的推荐列表（存在 `~/.yunfan/`），都连云帆的服务器 zhiyuanv.com。设环境变量 `DO_NOT_TRACK=1`（通用的“不跟踪”约定）就不发使用次数、不取推荐列表。TokenLid 从会话日志里只取 token 数、时间、模型名和工具名；任务说明只在内存里拿来比相似度，不写进任何文件。它自己存的东西在 `~/.tokenlid/`：`settings.json`（预算、提醒线、循环次数、补充价格）和 `ledgers/<宿主>/<会话>.json`（当前任务的金额、次数和工具调用的散列值），没有对话内容。

## 用法

- **DeepSeek Harness**：装插件包后，点会话标题栏右侧的“预算”打开本会话的面板；第一次用时右下角还有一条提示，“体验示例”用的是随包的虚构数据。指令：

  ```
  /tokenlid                    本会话当前任务花了多少
  /tokenlid budget 5           本会话当前和以后的任务预算改为 5 元（美元计价的模型是 5 美元）
  /tokenlid extend [金额]       给当前任务追加预算
  /tokenlid estimate <任务说明>  开跑前预估
  /tokenlid off | on           本会话关掉 / 打开检查
  /tokenlid prices             价格表和现在是不是高峰
  ```

- **MCP 工具**（Cursor、Claude Code、Codex、DeepSeek Harness 都能用）：`estimate_task_cost`、`get_budget_status`、`set_task_budget`、`list_task_costs`、`get_price_table`。模型只在你要求或同意时才改预算。
- **本机页面**：`tokenlid serve`。当前任务的进度条和追加按钮、开跑前预估、预算设置、最近任务；地址后加 `?demo=1` 看示例。
- **命令行**（都可加 `--json`）：

  ```sh
  tokenlid estimate --text "给个人中心页补单元测试" [--model deepseek-v4-pro] [--host deepseek-harness] [--context 30000]
  tokenlid history [--host claude-code] [--limit 20]
  tokenlid cost <会话日志文件>                 # 某个日志里每个任务花了多少
  tokenlid status [--session <会话>]
  tokenlid budget [金额] [--currency CNY|USD] [--session <会话>]
  tokenlid extend --session <会话> [--amount 1]  # 给 Claude Code 的任务追加预算
  tokenlid prices
  ```

## 局限

- 预估只看本机历史：没有历史时给不出区间；任务说明写得越像以前做过的事，参考价值越大。
- 子代理和主任务共用一份预算；几个子代理同时跑时，已经发出去的请求收不回来，花费可能略超预算。
- 预估给的是参考区间：拿真实日志回测，约六成任务的实际花费落在区间里。
- 日志很多时，第一次预估或查历史要读几秒。
- Claude Code 里只在工具调用前检查，模型一次回复里花掉的钱要等到下一次工具调用才算进去；纯文字回复拦不住。
- 价格表和节假日表需要随官方调整更新（内置的节假日只到 2027 年；之后的年份只按周一至周五判断）。
- 不认识的模型（包括价格表还没收的新型号）只计次数、不计金额，可以在 `settings.json` 的 `prices` 里补上。

## Install

### DeepSeek Harness

```bash
dsh plugin --profile web add dsh-token-cost-budget-limit-tokenlid
```

### Claude Code, Codex and Cursor

```bash
npx -y token-cost-budget-limit-tokenlid-mcp@latest install
```

The same program also runs as `tokenlid mcp` after install. Files stay on this computer.

## Example

Open the product page for a worked example and the current version: https://zhiyuanv.com/tokenlid.html

```bash
tokenlid --help
```

<!-- related-plugins:start (generated by scripts/sync-related-plugins.mjs; edit scripts/related-plugins.json instead) -->
## More plugins from Zhiyuan Vision · 同作者的其他插件

Free and paid DeepSeek Harness / VS Code / Cursor / Claude Code plugins from the same team. If this one helps, a ⭐ on its repository helps others find it. 同一团队的其他插件，觉得有用欢迎到仓库点个 ⭐。

- **[AI Notes & To-Do for Focus · NoteHandoff](https://github.com/gifts1912/ai-notes-memo-todo-agent-task-manager-notehandoff)** — AI笔记·待办·任务交接 · NoteHandoff
- **[Markdown Mindmap · Inkmap](https://github.com/gifts1912/markdown-mindmap-inkmap)** — Markdown 思维导图 · Inkmap
- **[AI Humanizer & Chinese Rewrite · PlainTone](https://github.com/gifts1912/ai-humanizer-chinese-rewrite-plaintone)** — 去AI味改写与文章润色 · PlainTone
- **[AI Slop UI Linter & WCAG Contrast · DomCraft](https://github.com/gifts1912/frontend-ui-design-linter-domcraft)** — 前端去AI味与UI规范检查 · DomCraft
- **[Git Diff Review & Split Commit · ClaimDiff](https://github.com/gifts1912/ClaimDiff)** — AI代码审查与Git拆分提交 · ClaimDiff
- **[AI Chat History & Session Handoff · WarmPass](https://github.com/gifts1912/ai-chat-history-resume-session-handoff-claude-code-codex-cursor-warmpass)** — AI 对话历史续聊与会话迁移 · WarmPass

<details>
<summary>All 64 plugins · 全部 64 个插件</summary>

- **[i18n Missing Keys & Locale Sync · GlotGrid](https://github.com/gifts1912/GlotGrid)** — 国际化漏翻检查与硬编码扫描 · GlotGrid
- **[Visual Regression & E2E Testing · ProofStage](https://github.com/gifts1912/ProofStage)** — 视觉回归测试与截图对比 · ProofStage
- **[Visual Data Pipeline & DAG Workflow · WireDag](https://github.com/gifts1912/WireDag)** — 可视化工作流与数据管道增量重跑 · WireDag
- **[Undo Delete & File Snapshot · UndoVault](https://github.com/gifts1912/undo-delete-file-snapshot-undovault)** — AI误删恢复与文件快照回滚 · UndoVault
- **[Secret Scan & SBOM License Check · ShipShield](https://github.com/gifts1912/ShipShield)** — 密钥泄露检查与代码安全扫描 · ShipShield
- **[Codebase Graph & Blast Radius · ArchLens](https://github.com/gifts1912/codebase-architecture-code-graph-dependency-impact-analysis-archlens)** — 代码依赖图与改动影响分析 · ArchLens
- **[ER Diagram & SQL Migration Risk · SchemaDock](https://github.com/gifts1912/SchemaDock)** — 数据库ER图与SQL迁移风险检查 · SchemaDock
- **[Citation & Reference Checker · CiteProof](https://github.com/gifts1912/citation-reference-checker-citeproof)** — 参考文献核查与虚假引用检查 · CiteProof
- **[Duplicate Invoice & Expense Report · InvoSift](https://github.com/gifts1912/invoice-duplicate-expense-report-invosift)** — 电子发票查重与报销表 · InvoSift
- **[Thesis Defense PPT & Slides · DefenseDeck](https://github.com/gifts1912/thesis-defense-ppt-defensedeck)** — 论文答辩PPT与开题报告PPT · DefenseDeck
- **[Research Paper & PDF Translator · PaperLucid](https://github.com/gifts1912/pdf-translator-research-paper-translation-bilingual-paperlucid)** — 英文论文翻译与PDF文献翻译 · PaperLucid
- **[Journal Figure & Three-Line Table · PaperPlot](https://github.com/gifts1912/scientific-figure-three-line-table-paperplot)** — 论文作图与三线表 · PaperPlot
- **[Thesis Format & Word Template · ThesisFit](https://github.com/gifts1912/thesis-format-word-template-thesisfit)** — 毕业论文排版与论文格式调整 · ThesisFit
- **[Resume Optimizer & JD Match · CVTailor](https://github.com/gifts1912/resume-optimizer-jd-match-cvtailor)** — 简历优化与JD岗位匹配 · CVTailor
- **[Payslip Generator & Payroll Split · PaySlice](https://github.com/gifts1912/payslip-payroll-split-payslice)** — 工资条拆分与工资表加密 · PaySlice
- **[Exam Paper Maker & Quiz Builder · ExamPress](https://github.com/gifts1912/exam-paper-quiz-builder-exampress)** — 试卷排版与题库组卷 · ExamPress
- **[Official Document Format & Gongwen · RedMast](https://github.com/gifts1912/gongwen-official-document-format-redmast)** — 公文排版与公文格式检查 · RedMast
- **[Tender Compliance & Bid Checker · BidMatch](https://github.com/gifts1912/tender-bid-checker-bidmatch)** — 标书检查与投标文件响应核对 · BidMatch
- **[Grade Analysis & Student Comments · GradeNote](https://github.com/gifts1912/grade-analysis-student-comments-gradenote)** — 成绩分析与学生评语生成 · GradeNote
- **[Shenlun Essay Grading & Feedback · ScoreLens](https://github.com/gifts1912/shenlun-essay-grading-scorelens)** — 申论批改与采分点分析 · ScoreLens
- **[WeChat Markdown & Article Format · WeLayout](https://github.com/gifts1912/wechat-markdown-article-format-welayout)** — 公众号排版与Markdown转公众号 · WeLayout
- **[Content Repurpose & Cross-Post · CrossPost](https://github.com/gifts1912/multi-platform-content-repurpose-crosspost)** — 一稿多发与公众号转小红书 · CrossPost
- **[Banned Words & Ad Compliance · PostGuard](https://github.com/gifts1912/banned-words-ad-compliance-postguard)** — 违禁词检测与广告法极限词 · PostGuard
- **[Writing Style & Content Analytics · PenPrint](https://github.com/gifts1912/writing-style-content-analytics-penprint)** — 写作风格学习与账号复盘 · PenPrint
- **[Sponsored Script & Brief Checker · BriefCheck](https://github.com/gifts1912/sponsored-script-brief-checker-briefcheck)** — 商单脚本检查与Brief核对 · BriefCheck
- **[Video to Notes & Lecture Notes · LectureTrace](https://github.com/gifts1912/video-to-notes-lecture-notes-course-summary-lecturetrace)** — 网课笔记与视频转讲义 · LectureTrace
- **[PDF, Word, Excel & PPT Viewer · DocPeek](https://github.com/gifts1912/pdf-word-excel-ppt-docx-wps-office-document-viewer-preview-docpeek)** — Office文档预览与PDF预览 · DocPeek
- **[Image Viewer & GIF Player · PixPeek](https://github.com/gifts1912/image-photo-viewer-gif-player-psd-raw-pixpeek)** — 图片查看器与动图播放 · PixPeek
- **[Video Player & Audio Player · PlayPeek](https://github.com/gifts1912/video-audio-music-media-player-preview-playpeek)** — 视频播放器与音乐播放器 · PlayPeek
- **[Excel Data Cleaning & Pivot · SheetForge](https://github.com/gifts1912/SheetForge)** — Excel表格数据清洗与数据透视表 · SheetForge
- **[API Contract Drift & OpenAPI Mock · PactPulse](https://github.com/gifts1912/PactPulse)** — 接口调试与前后端联调 · PactPulse
- **[AI Refactor & Regression Guard · KeepFix](https://github.com/gifts1912/code-refactoring-regression-guardrail-git-bug-fix-keepfix)** — AI代码重构防回归与Bug修复保护 · KeepFix
- **[Software Copyright & Source Code · CopyReg](https://github.com/gifts1912/software-copyright-ruanzhu-copyreg)** — 软著申请材料与软著源代码整理 · CopyReg
- **[Figma to Code & Design QA · MockMend](https://github.com/gifts1912/figma-to-code-design-qa-mockmend)** — 设计稿还原度检查与Figma转代码 · MockMend
- **[PDF Binder & Bookmarks · DossierKit](https://github.com/gifts1912/pdf-binder-bookmarks-dossierkit)** — 职称评审材料组卷与PDF合并 · DossierKit
- **[Grant Proposal & Checklist · GrantProof](https://github.com/gifts1912/grant-proposal-review-grantproof)** — 基金申请书检查与形式审查 · GrantProof
- **[Research Flowchart & PPTX · ResearchMap](https://github.com/gifts1912/research-flowchart-pptx-researchmap)** — 科研技术路线图与可编辑PPT · ResearchMap
- **[Manuscript Data & Excel Check · DataProof](https://github.com/gifts1912/manuscript-data-check-dataproof)** — 论文数据核对与表文一致性检查 · DataProof
- **[Grant Budget & Justification · GrantBudget](https://github.com/gifts1912/grant-budget-calculator-grantbudget)** — 科研经费预算与预算说明 · GrantBudget
- **[Grant Number & Funding Check · GrantTrack](https://github.com/gifts1912/grant-number-funding-check-granttrack)** — 基金号核对与科研成果核验 · GrantTrack
- **[Statistics Check & P-value Review · StatProof](https://github.com/gifts1912/p-value-statistics-check-statproof)** — 论文统计复核与p值复算 · StatProof
- **[Scheduled Task Monitor · RunWatch](https://github.com/gifts1912/runwatch)** — 定时任务巡检 · RunWatch
- **[Word Mail Merge · BatchDoc](https://github.com/gifts1912/batchdoc)** — Word 批量套打 · BatchDoc
- **[Disk Space Monitor · DiskRadar](https://github.com/gifts1912/diskradar)** — 磁盘空间监控 · DiskRadar
- **[Assignment Submission Tracker · CollectCheck](https://github.com/gifts1912/collectcheck)** — 作业收交统计 · CollectCheck
- **[Manuscript Revision Review · RevisionCheck](https://github.com/gifts1912/revisioncheck)** — 论文返修核查 · RevisionCheck
- **[MCP Configuration Audit · ToolScope](https://github.com/gifts1912/toolscope)** — MCP 工具配置诊断 · ToolScope
- **[Agent Approval Inbox · ActionInbox](https://github.com/gifts1912/actioninbox)** — 智能体审批收件箱 · ActionInbox
- **[Demo Video Maker & Screen Recorder · DemoRedo](https://github.com/gifts1912/product-demo-video-maker-screen-recorder-demoredo)** — 产品演示视频制作与自动录屏 · DemoRedo
- **[Citation Impact Report · CiteFolio](https://github.com/gifts1912/citation-impact-report-citefolio)** — 论文查引与引用报告 · 引证簿 CiteFolio
- **[Next Prompt & Tab Completion · PromptWake](https://github.com/gifts1912/next-prompt-prediction-tab-completion-promptwake)** — 提示词预测与Tab补全 · PromptWake
- **[Lab Reports & Word Templates · LabReport](https://github.com/gifts1912/labreport)** — 实验报告整理与Word模板回填 · LabReport
- **[Equation Numbers & References · FormulaCheck](https://github.com/gifts1912/formulacheck)** — 公式编号与交叉引用检查 · FormulaCheck
- **[Thesis Consistency & Abstracts · ThesisSync](https://github.com/gifts1912/thesissync)** — 论文一致性检查与中英文摘要核对 · ThesisSync
- **[Mermaid to PPT & SVG · FigureBridge](https://github.com/gifts1912/figurebridge)** — Mermaid转PPT与流程图 · FigureBridge
- **[Project Defense & Code Map · ProjectDefense](https://github.com/gifts1912/projectdefense)** — 毕业设计答辩与源码核对 · ProjectDefense
- **[Reviewer Replies & Revisions · TutorReply](https://github.com/gifts1912/tutorreply)** — 盲审意见回复与论文修改说明 · TutorReply
- **[Research Code Packaging · ReproPack](https://github.com/gifts1912/repropack)** — 数学建模提交与科研代码打包 · ReproPack

</details>
<!-- related-plugins:end -->
