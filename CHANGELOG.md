# Changelog

## 0.1.1

- Counts which features are used (guard active, warn, block, estimate, budget) as anonymous numbers: no session logs, token counts or amounts are sent. `DO_NOT_TRACK=1` turns it off.

## 0.1.0

- First public release. Token cost estimate and budget limit: estimate a task's cost before it runs from past sessions, add up spend with DeepSeek peak, off-peak and cache rates, warn at 80% and stop tool calls at 100% in DeepSeek Harness and Claude Code.
