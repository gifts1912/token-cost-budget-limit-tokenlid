# Token Cost Estimate & Budget Limit · TokenLid (`dsh-token-cost-budget-limit-tokenlid`)

A per-task budget for DeepSeek Harness that actually stops the run:

- Adds up the current task's cost after every model call at official DeepSeek prices (peak / off-peak, cache hit / miss). Each user message starts a new task; a reply of just "继续" / "continue" adds budget instead.
- 80% of the budget: the sidebar panel turns yellow. Open it any time with the Budget button in the session header.
- 100%: further tool calls are refused (`tools/pre-execute`) with a reason the model reads, so it stops and reports; reply "continue" to add budget.
- 120% (configurable): model requests are blocked too (`llm/stream`), so a text-only loop cannot keep spending.
- Loop check: the 4th identical tool call in a row (same tool, same arguments) is not run.
- Estimate before you run (Pro): `/tokenlid estimate <task>` or the bundled skill re-prices similar past tasks from your own sessions (DeepSeek Harness, Claude Code and Codex logs on this computer) at the current rate and gives a P25–P90 range.
- `/tokenlid`, `/tokenlid budget <amount>`, `/tokenlid extend [amount]`, `/tokenlid off|on`, `/tokenlid prices`.

Usage is read on your computer only (live events and local session logs), never uploaded, and nothing is computed by a model. Amounts are API-price equivalents; plans or free credits can be billed differently. Subagents share the budget of the task that started them.

Budgets, warnings, stops and the loop check are free. Estimates and past-cost reports are free for the first 3 uses, without sign-in; after that they need Pro: ¥19.9 lifetime (7-day full refund) in mainland China or $5 lifetime (7-day full refund) elsewhere.

Website: https://zhiyuanv.com/tokenlid.html

To open it without a file, click “+” in the right sidebar and pick the **TokenLid** card.
