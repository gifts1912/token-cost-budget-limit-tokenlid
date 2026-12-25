# Token费用预估与预算止损 · TokenLid（`dsh-token-cost-budget-limit-tokenlid`）

在 DeepSeek Harness 里给每个任务设预算，超了就叫停：

- 逐步计费：每次模型调用后，按 DeepSeek 官方价（高峰 / 空闲时段、缓存命中 / 未命中）累计本任务花费。用户发一条消息算一个新任务；只回复“继续”算追加额度。
- 到预算 80%：右侧栏面板变黄提醒。
- 到 100%：拒绝后续工具调用（`tools/pre-execute`），拒绝理由交给模型，让它停下来汇报进度；回复“继续”追加预算。
- 到 120%（可调）：连模型请求也拦下（`llm/stream`），防止只输出文字的死循环。
- 循环检测：同一个工具、参数完全相同，连续第 4 次（可调）不执行。
- 开跑前预估（Pro）：`/tokenlid estimate <任务说明>`，或让模型用技能里的命令行；按本机历史会话（DeepSeek Harness、Claude Code、Codex）里相似任务的 token 数，用现在的时段价格重新计价，给出 P25–P90 区间。
- 右侧栏：点会话标题栏的“预算”打开本会话的面板；第一次用时的提示条里，“体验示例”用虚构数据演示。
- `/tokenlid`、`/tokenlid budget <金额>`、`/tokenlid extend [金额]`、`/tokenlid off|on`、`/tokenlid prices`。

用量只从本机读取（实时事件和本机的会话日志），不上传，计算不经过模型。金额按官方 API 价折算，用 DeepSeek 账号登录、套餐或赠送额度时实际扣费可能不同。子代理和派它的任务共用一份预算。

预算、提醒、叫停和循环检测免费。预估和历史花费可以免费用 3 次，无需登录；用完后需要 Pro：¥19.9 终身买断（海外 $5），7 天无理由退款。

官网：https://zhiyuanv.com/tokenlid.html

点右侧栏的“+”，再点 **TokenLid** 卡片，不用先打开文件就能进来。
