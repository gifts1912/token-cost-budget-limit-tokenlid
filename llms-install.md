# Token Cost Estimate & Budget Limit · TokenLid

Token cost estimate and budget limit: estimate a task's cost before it runs from past sessions, add up spend with DeepSeek peak, off-peak and cache rates, warn at 80% and stop tool calls at 100% in DeepSeek Harness and Claude Code.

## MCP configuration

```json
{
  "mcpServers": {
    "tokenlid": {
      "command": "npx",
      "args": ["-y", "token-cost-budget-limit-tokenlid-mcp@latest", "mcp"]
    }
  }
}
```

Node.js 24 or newer is required. The server runs on this computer and does not upload the files it reads.
