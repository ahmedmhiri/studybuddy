---
trigger: always_on
description: "Never let API keys, tokens or MCP credential files reach the repository, a log or a screenshot"
---

# Rule — Secrets and MCP configuration

- Never write an API key, token, password or service-account JSON into any tracked file, including docs, tests, comments and examples. Use a placeholder such as `YOUR_STITCH_API_KEY`.
- MCP credential files (`mcp_config.json`, `.mcp.json`, `.cursor/mcp.json`, `.vscode/mcp.json`, `.env*`, `google-services.json`, `GoogleService-Info.plist`) must be listed in `.gitignore` before they are created.
- Prefer environment variables or the tool's secret prompt for credentials. Never echo a credential back in chat, a command, a log or a screenshot.
- Before any `git add` or archive (`.zip`) of the project, search the staged files for key-like strings (`AIza`, `sk-`, `ghp_`, `-----BEGIN`) and stop if one is found.
- If a key was exposed, say so immediately and tell the developer to revoke it. Do not try to hide it with a later commit.
- Use the official MCP servers only (Stitch, Dart and Flutter, Firebase). No community packages.
