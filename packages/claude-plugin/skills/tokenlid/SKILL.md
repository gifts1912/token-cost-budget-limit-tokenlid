---
name: tokenlid
description: Estimate what an agent task will cost before it runs and keep each task inside a budget (Token费用预估、预算止损、超预算叫停、DeepSeek 峰谷价). Use when the user asks how much a task will cost, where their tokens or money went, wants to set or raise a task budget, or when TokenLid has refused a tool call because the budget is used up or the same call repeated. It covers the agent's own model spending only; it has nothing for writing pricing, billing or token-counting code in the user's project.
---

# TokenLid：任务费用预估与预算止损

用 `tokenlid` MCP 服务的工具。所有计算都在本机完成，**不经过模型**：TokenLid 只读本机的会话日志
（DeepSeek Harness 的 `~/.dsh/sessions`、Claude Code 的 `~/.claude/projects`），只取 token 数、时间和模型名，
不读取、不保存、不上传对话内容。任务说明只在本机拿来和历史任务比相似度。

## 什么时候用

- 用户问“这个任务大概要花多少钱”，或准备让 agent 长时间、无人值守地跑一件事 → `estimate_task_cost`。
- 用户问“钱 / token 都花到哪了”“最近几个任务各花了多少” → `list_task_costs`。
- 用户要给任务设预算、改预算 → `set_task_budget`；想看现在花了多少 → `get_budget_status`。
- 用户问 DeepSeek 什么时候便宜 → `get_price_table`（含现在是不是高峰、什么时候切换）。

## 开跑前预估

`estimate_task_cost`：`{ "description": "用户原话里的一两句任务说明", "model": "deepseek-flash" }`，
可加 `host`（`deepseek-harness` / `claude-code`，只参考这个宿主的历史）和 `context_tokens`（当前对话已有的 token 数）。

返回 P25–P90 区间、中位数、参考了几个历史任务（`basis`：`similar` 相似任务 / `recent` 最近的任务 / `none` 没有历史），
DeepSeek 模型还会给出现在是高峰还是空闲、下一次切换时间和另一个时段的中位数。
把区间和备注原样告诉用户；这是按历史推算的参考值，不要说成保证。`basis` 为 `none` 时如实说没有可参考的历史。

## 预算怎么起作用（不同宿主不一样，别夸大）

- **DeepSeek Harness**（装了 TokenLid 插件）：每个用户消息算一个任务。到预算 80% 提醒；到 100% 拒绝后续工具调用；
  到 120%（可调）连模型请求也暂停。同一个工具、参数完全相同，连续第 4 次不执行。
- **Claude Code**（装了 TokenLid 插件和钩子）：同样按任务计费，到 100% 拒绝后续工具调用、连续相同调用被拒；
  但拦不住只输出文字的回复。金额是按 API 官方价折算的，订阅套餐的实际扣费方式不同。
- **Cursor、Codex**：没有可用的拦截钩子，只能预估和查历史，**不能自动叫停**。用户问到时要说清楚。
- 用户说“超了就停”时，默认行为就是如此：到 100% 拒绝工具调用；120% 的硬上限只是给模型留出汇报进度的余地。
  `set_task_budget` 只改预算；提醒线、硬上限、连续相同调用次数是用户在 TokenLid 页面或 `~/.tokenlid/settings.json` 里自己定的，用户没点名要改时保持原样。

## 工具调用被 TokenLid 拒绝时

拒绝理由以 `TokenLid：` 开头。

1. **预算用完**：立刻停止调用工具，不要换别的工具或写法绕过。用一两句话告诉用户做到哪一步、还差什么，
   并转告：回复“继续”会追加预算（默认追加原预算的一半），也可以按拒绝理由里写的办法调整预算。
2. **连续相同的调用**：说明同一个调用重复了几次、可能卡在哪里，换一个思路，或停下来问用户。
3. **绝不自己加预算**：只有用户明确要求或同意时才调用 `set_task_budget`。

## 收费

预估和历史花费可以免费用 3 次，无需登录；用完后新的预估和历史花费查询需要 Pro。预算、提醒和叫停一直不需要 Pro。如果工具说免费次数已用完（free uses are used up），告诉用户这次没有预估，把回答里的价格和地址给用户：那是开通或登录的页面。不要自己手算代替。
