---
name: moltbot-security-hardening
description: Implement all 10 critical security hardening fixes for Moltbot. Use when setting up or securing a Moltbot instance to prevent gateway exposure, restrict DM access, enable sandboxing, protect API credentials, defend against prompt injection, block dangerous commands, isolate networks, restrict tool access, enable audit logging, and secure pairing codes.
---

# Moltbot Security Hardening

Comprehensive security hardening for Moltbot instances. Implements all 10 critical vulnerability fixes with automated setup.

## Quick Start

```bash
# 1. Run the setup script
bash scripts/setup-security.sh

# 2. Edit environment variables with your API keys
nano ~/.clawdbot/.env

# 3. Secure file permissions
chmod 600 ~/.clawdbot/.env
chmod 600 ~/.clawdbot/moltbot.json

# 4. Source environment and restart
source ~/.clawdbot/.env
moltbot gateway restart

# 5. Verify all fixes
bash scripts/verify-security.sh
```

## What Gets Fixed

All 10 critical vulnerabilities are addressed:

1. **Gateway Authentication** - Move auth token to environment variable
2. **DM Policy** - Restrict direct messages to allowlist only
3. **Sandbox Isolation** - Enable sandbox with Docker network isolation
4. **API Credentials** - Move all API keys from plaintext to environment variables
5. **Prompt Injection** - Wrap untrusted web content in security tags
6. **Dangerous Commands** - Block rm, curl pipes, git push --force, etc.
7. **Network Isolation** - Docker network: none (no external access)
8. **Tool Access** - Restrict MCP tools to safe allowlist only
9. **Audit Logging** - Enable comprehensive session/command/tool logging
10. **Pairing Codes** - Cryptographic random + rate limiting (5 attempts/5min)

## Implementation Details

### Configuration Changes

All changes are made to `~/.clawdbot/moltbot.json`:

- **dmPolicy**: Changed from `"pairing"` to `"allowlist"`
- **botToken**: Moved to `${TELEGRAM_BOT_TOKEN}` (env variable)
- **sandbox**: Enabled with `docker.network: "none"`
- **security.commands**: Blocklist dangerous commands
- **security.audit**: Full logging enabled
- **security.pairingCodes**: Cryptographic random setup

### Environment Variables

Required environment variables (moved from plaintext config):

```bash
GATEWAY_AUTH_TOKEN=          # 32-char hex token (auto-generated)
TELEGRAM_BOT_TOKEN=          # Your Telegram bot token
OPENAI_API_KEY=              # OpenAI API key (if used)
GOOGLE_API_KEY=              # Google API key (if used)
```

All stored in `~/.clawdbot/.env` with `chmod 600` permissions.

### File Permissions

After setup, verify secure permissions:

```bash
chmod 600 ~/.clawdbot/.env          # Environment file
chmod 600 ~/.clawdbot/moltbot.json  # Config file
```

Only the user running Moltbot can read these files.

## Detailed Docs

For detailed information on each fix, see:

- **Fix #1**: See [references/fix-01-gateway-auth.md](references/fix-01-gateway-auth.md)
- **Fix #2**: See [references/fix-02-dm-policy.md](references/fix-02-dm-policy.md)
- **Fix #3**: See [references/fix-03-sandbox.md](references/fix-03-sandbox.md)
- **Fix #4**: See [references/fix-04-credentials.md](references/fix-04-credentials.md)
- **Fix #5**: See [references/fix-05-prompt-injection.md](references/fix-05-prompt-injection.md)
- **Fix #6**: See [references/fix-06-dangerous-commands.md](references/fix-06-dangerous-commands.md)
- **Fix #7**: See [references/fix-07-network-isolation.md](references/fix-07-network-isolation.md)
- **Fix #8**: See [references/fix-08-tool-access.md](references/fix-08-tool-access.md)
- **Fix #9**: See [references/fix-09-audit-logging.md](references/fix-09-audit-logging.md)
- **Fix #10**: See [references/fix-10-pairing-codes.md](references/fix-10-pairing-codes.md)

## Scripts

**`setup-security.sh`** - Automated setup and validation
- Generates secure gateway token
- Creates environment file from template
- Sets correct file permissions
- Verifies all fixes are in place

**`verify-security.sh`** - Post-setup verification
- Validates config against security baseline
- Checks file permissions
- Tests environment variables
- Reports any misconfigurations

## Verification Checklist

After running setup, verify all fixes:

```bash
# Gateway auth token in environment
env | grep GATEWAY_AUTH_TOKEN

# DM allowlist configured
grep dmAllowlist ~/.clawdbot/moltbot.json

# Sandbox enabled
grep '"enabled": true' ~/.clawdbot/moltbot.json | grep sandbox

# API keys in env variables (not plaintext)
grep -v '${' ~/.clawdbot/moltbot.json | grep -i "apikey\|bottoken" || echo "✓ No plaintext credentials"

# Command blocklist active
grep '"blocked"' ~/.clawdbot/moltbot.json

# Audit logging enabled
grep '"enabled": true' ~/.clawdbot/moltbot.json | grep audit

# File permissions correct
ls -la ~/.clawdbot/.env ~/.clawdbot/moltbot.json | grep "600"
```

## Troubleshooting

**Environment variables not loading?**
```bash
source ~/.clawdbot/.env
echo $GATEWAY_AUTH_TOKEN  # Should print 32-char hex string
```

**Permission denied on .env?**
```bash
chmod 600 ~/.clawdbot/.env
ls -la ~/.clawdbot/.env  # Should show: -rw------- 
```

**Moltbot won't start after hardening?**
- Verify all env variables are set: `env | grep GATEWAY`
- Check Moltbot logs: `moltbot gateway logs`
- Ensure .env file is properly sourced before starting

**Need to add more DM users?**
Edit `~/.clawdbot/moltbot.json` and update:
```json
"dmAllowlist": ["USER_ID_1", "USER_ID_2"]
```

## Best Practices

1. **Rotate credentials quarterly** - Replace API keys every 90 days
2. **Review audit logs weekly** - Check for unauthorized access attempts
3. **Audit allowlist monthly** - Remove inactive users from DM allowlist
4. **Test command blocklist** - Verify blocked commands fail as expected
5. **Keep Docker updated** - Run `docker pull` regularly for security patches
6. **Monitor gateway auth** - Check logs for failed auth attempts
7. **Backup .env file** - Store backup securely (encrypted)
8. **Never commit .env to git** - Add to .gitignore

## Support

For issues or questions:
- Check the detailed fix documentation in `references/`
- Review Moltbot docs: https://docs.molt.bot
- Check gateway logs: `moltbot gateway logs`
