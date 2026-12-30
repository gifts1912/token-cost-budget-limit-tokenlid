# Changelog

## 0.1.31 — 2026-12-30

恢复推荐卡片展示位置、可见时长及后续使用情况的统计，沿用已选的推荐偏好。

Restore the updated recommendation panel measurements for card position, visible time and follow-up use. Your recommendation settings still apply.

## 0.1.27 — 2026-12-30

改进推荐反馈统计，区分卡片展示位置与实际可见时长，并遵循推荐偏好设置。

Improve recommendation feedback measurement, including which suggestions were visible and for how long. Respect the selected recommendation preference.

## 0.1.26 — 2026-12-30

按当前工作场景推荐相关工具，支持服务端更新推荐内容。菜单卡片实际可见后才记录曝光，独立于任务提示的展示频率。

Improve related tool suggestions with workflow context and remotely managed recommendations. Keep menu impressions separate from task prompts.

## 0.1.25 - 2026-12-30

- Keep the current checkout session when switching payment methods and retry card verification safely.

## 0.1.23 (2026-12-29)

- Upgrade bilingual ASO display name, search keywords, real-UI documentation, and DeepSeek Harness integration metadata.

## 0.1.22 (2026-12-29)

- Clarify how to sync recent website payments and sign in to restore access after switching browsers.

## 0.1.21 (2026-12-28)

- Fixed WeChat Pay QR codes getting cut off in short sidebars. A checkout view is counted only after the code loads and is visible.

## 0.1.20 (2026-12-26)

- Billing & Account UI: Remove legacy 7-day refund copy and in-plugin refund button across web panels, paywall banners, and skill guides.

## 0.1.19 (2026-12-25)

- DeepSeek Harness desktop app: syncing a purchase made on the website now opens the browser with one click, instead of showing a link to click again.

## 0.1.18 (2026-12-25)

- DeepSeek Harness: the "+" page in the right sidebar now has a card for this plugin that says what it does; a click opens the plugin.
- DeepSeek Harness: introductions from several Yunfan plugins now share one card that leaves by itself and shows in at most two starts, instead of a strip per plugin.
- Pro purchases made on the website can be synced into the plugin with one click, and members are counted correctly.

## 0.1.17 (2026-12-23)

- Fixed: when an AI agent ran this tool from a conversation, the anonymous usage count was not sent. Nothing is sent from Claude, as before.

## 0.1.16 (2026-12-23)

- Recommendations of our other tools look the same everywhere: one card with an icon, a title and a line of text. A click anywhere on the card opens the product's page.
- If signing in cannot be finished after the code was accepted, the message now says to ask for a new code instead of blaming the mail service.
- NoteHandoff is described as a notes app for everyone, not only developers.

## 0.1.15 (2026-12-22)

- The Pro window is shorter: it no longer links to the page of the plugin you already have.
- New users see one recommendation of NoteHandoff, our free AI notes app, the first time they open the panel. It appears once per computer, and "don't recommend this" turns it off.
- Recommendations of NoteHandoff share one card design.

## 0.1.14 (2026-12-22)

- Signing in to Pro now works where the home folder cannot be written, such as inside a sandboxed agent. The sign-in is kept in a temporary folder or in memory instead, and the panel says that you may need to sign in again later.

## 0.1.13 (2026-12-22)

- Fixed: the link that switches the payment window between WeChat Pay and a bank card did nothing.
- Easier to read: stronger contrast for the example strip and the payment status, and the price note always matches the amount charged.

## 0.1.12 (2026-12-22)

- Budgets, warnings, stops and loop detection stay free. Estimates and past costs are free 3 times; after that Pro is needed.
- The upgrade window says what is free and what the step needs.
- The payment window can switch between WeChat Pay and a bank card.

## 0.1.11 (2026-12-21)

- On a slow or dead network the page no longer waits for the account answer: its buttons work at once, instead of after up to 8 seconds.
- Costs are now counted once: history copied into a resumed or forked session is no longer added again, and very large logs are no longer skipped.
- Subagents count. Their spend is part of the task that started them, and in DeepSeek Harness they share that task's budget instead of each getting a full one.
- Codex sessions are included in estimates and past costs, priced with OpenAI's official rates.
- DeepSeek Harness on Node.js 22: past sessions are read in full. Before, only the first few records were read, so estimates and past costs missed them.
- DeepSeek Harness: a Budget button in the session header opens the panel at any time. Before, there was no way back once the welcome strip was closed.
- DeepSeek Harness: restarting keeps what the current task has already spent, and the last call of a task is always saved.
- Claude Code: a finished background task no longer resets the task's spend, and the check before each tool call stays fast in long sessions.
- Estimates weigh the most similar past tasks more, so the range covers the real cost more often.
- Prices checked on 2026-12-21, with long-context and fast-mode rates. A model that is not in the table is reported as unpriced instead of borrowing an older model's price.
- The recent-task list updates by itself while the panel is open.
- The panel shows today's and the last 7 days' spend, lists recent tasks in a table, explains invalid settings, and reads better in dark mode and narrow panels.

## 0.1.10 (2026-12-21)

- Recommendations: the panel offers other Yunfan tools at the same three moments as every Yunfan plugin: right after a task finishes, after a result has been on screen for a few seconds, and in the account panel's "More tools" list. One card at a time, dismissable with one click, never while you are typing or while a problem needs your attention.
- The card's slot now docks to the bottom of the window so a counted recommendation was really on screen.

## 0.1.9 (2026-12-21)

- VS Code: the card payment page opens beside the panel instead of over it, so paying no longer hides the panel (with two or more editor groups open it takes a tab as before).
- Narrow panels: the refund confirmation and error messages are no longer cut off.

## 0.1.8 (2026-12-20)

- Buying by card (outside mainland China): the card form starts loading as soon as the Pro window or the account panel appears, comes back into the panel by itself when it was slow to load, and is drawn dark in a dark panel.
- VS Code: the card payment page opens in the editor's own browser tab (VS Code 1.109 or later) instead of sending you to the system browser.
- An account that already has Pro is no longer handed an unpaid order.

## 0.1.7 (2026-12-19)

- DeepSeek Harness: the npm package now names its source repository, which the in-app plugin market needs to list it.
- DeepSeek Harness: copying from the panel works, and the welcome strip no longer covers other plugins' strips or the chat box.
- Buying: the buy button and price stay in view in a narrow panel, and you can pay by card inside the panel.
- A notice appears when a newer version is available.

## 0.1.6 (2026-12-17)

- Fixed: in VS Code, links in the panel (the website, buying, other tools) did nothing. They now open in your browser after VS Code asks once.

## 0.1.5 (2026-12-17)

- Fixed: the TokenLid panel did not open in newer DeepSeek Harness versions (0.3.0 and its previews).
- Inside Claude, TokenLid no longer sends any usage counts.

## 0.1.4 (2026-12-17)

- Update public repository and issue tracker links to `https://github.com/gifts1912`.

- Estimates and past-cost reports are free for the first 5 uses, without sign-in. Estimating the same task again within two hours is the same use; the built-in example never counts. Budgets, warnings and stops stay free.
- Buying shows the WeChat Pay code at once, also inside Claude and Antigravity. Pro unlocks on payment; linking an email comes afterwards.
- Fixed: `tokenlid install cursor` installs into Cursor only, the same as `--hosts cursor`; an unknown host name is an error (exit code 2) instead of installing everywhere. The same goes for `uninstall`.
- Fixed: `cost` reports extra files instead of ignoring them.

## 0.1.2 (2026-12-14)

- Pro (cost estimates and past-cost reports) is now a subscription: ¥3.9 / month in mainland China or $19.9 / year elsewhere, with a 7-day free trial for new subscribers after signing up (nothing is charged for the first 7 days; cancel any time). The trial without an account is gone: without Pro, budgets, warnings, stops and the price table keep working, and estimates say that they need Pro instead of that a trial ended. Earlier one-time purchases remain valid forever.

- Migrate Official MCP Registry namespace to `com.zhiyuanv/tokenlid` and mirror public repo on GitLab.

## 0.1.1

- Counts which features are used (guard active, warn, block, estimate, budget) as anonymous numbers: no session logs, token counts or amounts are sent. `DO_NOT_TRACK=1` turns it off.

## 0.1.0

- First public release. Token cost estimate and budget limit: estimate a task's cost before it runs from past sessions, add up spend with DeepSeek peak, off-peak and cache rates, warn at 80% and stop tool calls at 100% in DeepSeek Harness and Claude Code.
