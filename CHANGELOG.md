# Changelog

## 0.1.2 (2026-12-14)

- Pro (cost estimates and past-cost reports) is now a subscription: ¥3.9 / month in mainland China or $19.9 / year elsewhere, with a 7-day free trial for new subscribers after signing up (nothing is charged for the first 7 days; cancel any time). The trial without an account is gone: without Pro, budgets, warnings, stops and the price table keep working, and estimates say that they need Pro instead of that a trial ended. Earlier one-time purchases remain valid forever.

- Migrate Official MCP Registry namespace to `com.zhiyuanv/tokenlid` and mirror public repo on GitLab.

## 0.1.1

- Counts which features are used (guard active, warn, block, estimate, budget) as anonymous numbers: no session logs, token counts or amounts are sent. `DO_NOT_TRACK=1` turns it off.

## 0.1.0

- First public release. Token cost estimate and budget limit: estimate a task's cost before it runs from past sessions, add up spend with DeepSeek peak, off-peak and cache rates, warn at 80% and stop tool calls at 100% in DeepSeek Harness and Claude Code.
