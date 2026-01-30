# Security Hardening Fixes - Index

Quick reference to all 10 security hardening fixes.

## Fixes Overview

| # | Vulnerability | Fix | Reference |
|---|---|---|---|
| 1 | Gateway exposed on 0.0.0.0:13789 | Auth token in environment variable | [fix-01-gateway-auth.md](fix-01-gateway-auth.md) |
| 2 | DM policy allows all users | Restrict to explicit allowlist | [fix-02-dm-policy.md](fix-02-dm-policy.md) |
| 3 | Sandbox disabled by default | Enable + Docker network isolation | [fix-03-sandbox.md](fix-03-sandbox.md) |
| 4 | Credentials in plaintext config | Move to environment variables | [fix-04-credentials.md](fix-04-credentials.md) |
| 5 | Prompt injection via web content | Wrap untrusted content in tags | [fix-05-prompt-injection.md](fix-05-prompt-injection.md) |
| 6 | Dangerous commands unblocked | Blocklist: rm -rf, curl pipes, git push --force | [fix-06-dangerous-commands.md](fix-06-dangerous-commands.md) |
| 7 | No network isolation | Docker network: none | [fix-07-network-isolation.md](fix-07-network-isolation.md) |
| 8 | Elevated tool access | Restrict MCP to safe allowlist | [fix-08-tool-access.md](fix-08-tool-access.md) |
| 9 | No audit logging | Enable session/command/tool logging | [fix-09-audit-logging.md](fix-09-audit-logging.md) |
| 10 | Weak pairing codes | Cryptographic random + rate limit | [fix-10-pairing-codes.md](fix-10-pairing-codes.md) |

## Reading Guide

- **Quick start**: See main [SKILL.md](../SKILL.md)
- **Setup help**: Run `bash scripts/setup-security.sh`
- **Individual fix details**: Select from table above
- **Verification**: Run `bash scripts/verify-security.sh`
- **Troubleshooting**: See SKILL.md → Troubleshooting section

## Implementation Status

After running setup script:
- ✅ moltbot.json updated
- ✅ .env file created
- ✅ File permissions secured
- ✅ Environment variables documented
- ⏳ User fills in actual API keys
- ⏳ User sources .env and restarts Moltbot
