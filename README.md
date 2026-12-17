# Token Cost Estimate & Budget Limit · TokenLid

Token cost estimate and budget limit: estimate a task's cost before it runs from past sessions, add up spend with DeepSeek peak, off-peak and cache rates, warn at 80% and stop tool calls at 100% in DeepSeek Harness and Claude Code.

## Features

- Estimate a task's cost range before it runs from your own past sessions
- Add up each task's token spend step by step on your computer
- Account for DeepSeek peak, off-peak and cache-hit rates
- Warn at 80% of the task budget; stop further tool calls at 100% in DeepSeek Harness and Claude Code
- Refuse the same tool call with the same arguments repeated 4 times in a row
- Session logs and token counts are read on your computer and never uploaded

# Token费用预估与预算止损 · TokenLid

给 agent 的每个任务设一个预算：开跑前按你本机的历史会话估一个费用区间；跑的过程中按 DeepSeek 官方价（高峰 / 空闲、缓存命中 / 未命中）逐步累计本任务花了多少；到 80% 提醒，在 DeepSeek Harness 和 Claude Code 里到 100% 拒绝后续工具调用。预估是按历史推算的参考值，不保证实际花费。

## 能做什么

- **开跑前预估**：拿任务说明和本机历史任务比相似度（中文按字的二元组、英文按词），取相似的任务（没有相似的就取最近 30 个），把它们用掉的 token 数按你选的模型和**现在**的时段价格重新计价，给出 P25–P90 区间和中位数；DeepSeek 模型还会说现在是不是高峰、几点切换、换个时段跑大约多少钱。历史来源：DeepSeek Harness 的 `~/.dsh/sessions/**/session.v4.jsonl.zstd` 和 Claude Code 的 `~/.claude/projects/**/*.jsonl`。
- **按任务计费**：用户发一条消息算一个新任务；只回复“继续”“接着做”“continue”之类算给当前任务追加预算（默认追加原预算的一半），不另开任务。
- **到线就停**（见下表，各宿主能做到的不一样）：80% 提醒；100% 拒绝后续工具调用，拒绝理由告诉模型停下来汇报进度；DeepSeek Harness 里到 120%（可调）连模型请求也暂停。
- **循环检测**：同一个工具、参数完全相同的调用连续第 4 次（可调）不执行。只比较参数的散列值，不保存参数原文。
- **查历史**：最近各个任务花了多少、调用了几次模型和工具。只列数字。
- **价格表**：内置 DeepSeek 和 Claude 的官方价，可以在设置里补充或覆盖。

## 各宿主能做到什么

| 宿主 | 预估、查历史 | 提醒 | 到 100% 叫停 | 怎么做到的 |
| --- | --- | --- | --- | --- |
| DeepSeek Harness | ✓ | 右侧栏面板变色 | ✓ 拒绝工具调用；到 120% 暂停模型请求 | 插件包 `dsh-token-cost-budget-limit-tokenlid` 监听 `session/event` 计费，在 `tools/pre-execute` 返回拒绝，在 `llm/stream` 不发出请求 |
| Claude Code | ✓ | 过 80% 时显示一行提示 | ✓ 拒绝工具调用；**拦不住只输出文字的回复** | 插件里的 `UserPromptSubmit` 和 `PreToolUse` 钩子：读本会话日志里新增的 usage，超了就返回 `deny` |
| Cursor、Codex | ✓ | 只能问 `get_budget_status` | ✗ 不能自动叫停 | 只有 MCP 工具，没有可用的拦截钩子 |

`tokenlid install` 装到 Claude Code 时，会同时把这两个钩子写进 `~/.claude/settings.json`（`uninstall` 时撤掉，别人的钩子不动）。Claude Code 插件包（`dist/claude-code/tokenlid`）自带同样的钩子，两种装法只用一种，否则同一次调用会被记两遍。

## 价格

价格表查询日期 **2026-12-11**，以官方页面为准：

- DeepSeek（元 / 百万 tokens，[官方价格页](https://api-docs.deepseek.com/zh-cn/quick_start/pricing)）：

  | 模型 | 时段 | 缓存命中 | 缓存未命中 | 输出 |
  | --- | --- | --- | --- | --- |
  | deepseek-flash | 高峰 | 0.04 | 2 | 8 |
  | deepseek-flash | 空闲 | 0.02 | 1 | 4 |
  | deepseek-v4-pro | 高峰 | 0.30 | 9 | 27 |
  | deepseek-v4-pro | 空闲 | 0.15 | 4.5 | 13.5 |

  高峰：北京时间周一至周五（不含法定节假日）9:00–12:00、14:00–18:00，其余为空闲时段。旧名 deepseek-v4-flash 按 Flash 计。内置 2027 年法定节假日（[国务院办公厅通知](https://www.gov.cn/zhengce/content/202611/content_7085101.htm)）；调休上班的周末按“周一至周五”的字面算空闲。
- Claude（美元 / 百万 tokens，[Anthropic 价格页](https://platform.claude.com/docs/en/about-claude/pricing)）：输入、5 分钟和 1 小时缓存写入、缓存命中、输出分别计价。

金额都是按 **API 官方价**折算的。用 DeepSeek 账号登录、Claude 订阅套餐、赠送额度时，实际扣费方式不同，仅供参考。人民币和美元之间按设置里的汇率（默认 7.1）折算。

## 收费

- **免费**：设预算、逐步计费、80% 提醒、100% 叫停、追加预算、循环检测、价格表、算一份会话日志的花费，在命令行、MCP 工具和各宿主的插件里都不需要登录。
- **Pro**：开跑前预估和历史花费查询（命令行 `estimate`、`history`，MCP 工具 `estimate_task_cost`、`list_task_costs`，本机页面）。
- **内置示例不用开通**：免费次数用完后，本机页面的“一键试玩示例”（以及 `?demo=1`）仍然给出完整的预估结果，用的是随包的虚构任务和虚构历史，不读你的会话日志。
- 没有 Pro 时，预估和历史花费可以免费用 5 次，无需登录：预估一个任务算一次（同一句任务说明两小时内换模型再估还是同一次），看历史花费算一次，给不出金额区间的预估和内置示例不计次。用完后需要 Pro：¥19.9 终身买断，海外 $5，7 天无理由退款。页面直接显示微信收款码，付款后立即开通，之后可以绑定邮箱。
- 此前已买断的用户权益不变，永久有效。

## 隐私

预估、计费、拦截全部在本机计算，**不经过模型**；会话日志、token 数、金额和对话内容都不上传。会联网的只有账号这一层：Pro 的状态、登录和开通、匿名的使用次数，以及打开本机页面时取一份其他云帆产品的推荐列表（存在 `~/.yunfan/`），都连云帆的服务器 zhiyuanv.com。设环境变量 `DO_NOT_TRACK=1`（通用的“不跟踪”约定）就不发使用次数、不取推荐列表。TokenLid 从会话日志里只取 token 数、时间、模型名和工具名；任务说明只在内存里拿来比相似度，不写进任何文件。它自己存的东西在 `~/.tokenlid/`：`settings.json`（预算、提醒线、循环次数、补充价格）和 `ledgers/<宿主>/<会话>.json`（当前任务的金额、次数和工具调用的散列值），没有对话内容。

## 用法

- **DeepSeek Harness**：装插件包后，右下角提示条里点“本会话预算”打开右侧栏面板，“体验示例”用的是随包的虚构数据。指令：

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
- 子代理在 DeepSeek Harness 里是单独的会话，各自按任务计费，不计入发起它的主任务。
- Claude Code 里只在工具调用前检查，模型一次回复里花掉的钱要等到下一次工具调用才算进去；纯文字回复拦不住。
- 价格表和节假日表需要随官方调整更新（内置的节假日只到 2027 年；之后的年份只按周一至周五判断）。
- 不认识的模型只计次数、不计金额，可以在 `settings.json` 的 `prices` 里补上。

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
