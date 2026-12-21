# Changelog

## Unreleased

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
