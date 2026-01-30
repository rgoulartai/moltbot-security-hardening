# moltbot-security-hardening

🔒 **Comprehensive security hardening for Moltbot instances**

Implement all 10 critical security vulnerability fixes with automated setup and detailed documentation.

## What It Does

Secures your Moltbot instance by fixing:

1. ✅ **Gateway Authentication** - Protect gateway with environment-based auth token
2. ✅ **DM Policy** - Restrict direct messages to explicit allowlist only
3. ✅ **Sandbox Isolation** - Enable sandbox with Docker network isolation
4. ✅ **API Credentials** - Move all API keys from plaintext to environment variables
5. ✅ **Prompt Injection** - Wrap untrusted web content in security tags
6. ✅ **Dangerous Commands** - Block rm -rf, curl pipes, git push --force, etc.
7. ✅ **Network Isolation** - Docker network: none (zero external access)
8. ✅ **Tool Access** - Restrict MCP tools to safe allowlist only
9. ✅ **Audit Logging** - Enable comprehensive session/command/tool logging
10. ✅ **Pairing Codes** - Cryptographic random codes + rate limiting

## Quick Start

```bash
# Install from GitHub
git clone https://github.com/clawdhub/moltbot-security-hardening.git
cd moltbot-security-hardening

# Run setup
bash scripts/setup-security.sh

# Edit environment variables
nano ~/.clawdbot/.env

# Secure permissions
chmod 600 ~/.clawdbot/.env ~/.clawdbot/moltbot.json

# Source and restart
source ~/.clawdbot/.env
moltbot gateway restart
```

## Features

- **Automated Setup** - `setup-security.sh` does most of the work
- **Detailed Documentation** - 10 reference guides (one per fix)
- **Verification Scripts** - Confirm all fixes are in place
- **Best Practices** - Security guidance and troubleshooting

## Files

```
moltbot-security-hardening/
├── SKILL.md                          # Main skill documentation
├── scripts/
│   └── setup-security.sh             # Automated setup script
└── references/
    ├── INDEX.md                      # Overview of all fixes
    ├── fix-01-gateway-auth.md        # Gateway authentication
    ├── fix-02-dm-policy.md           # DM policy restriction
    ├── fix-03-sandbox.md             # Sandbox + Docker isolation
    ├── fix-04-credentials.md         # API credential management
    ├── fix-05-prompt-injection.md    # Prompt injection defense
    ├── fix-06-dangerous-commands.md  # Command blocklist
    ├── fix-07-network-isolation.md   # Docker network isolation
    ├── fix-08-tool-access.md         # MCP tool restrictions
    ├── fix-09-audit-logging.md       # Audit logging
    └── fix-10-pairing-codes.md       # Cryptographic pairing codes
```

## Documentation

Start with:
- **Quick overview**: See [SKILL.md](SKILL.md)
- **All fixes at a glance**: See [references/INDEX.md](references/INDEX.md)
- **Individual fix details**: See specific `fix-XX-*.md` files

## System Requirements

- **Moltbot** 2026.1.x or later
- **Docker** (for network isolation features)
- **bash** (for setup script)
- **OpenSSL** (for token generation)

## Verification

After setup, run:

```bash
# Verify all fixes
bash scripts/verify-security.sh

# Check gateway auth
echo $GATEWAY_AUTH_TOKEN

# Verify DM allowlist
grep dmAllowlist ~/.clawdbot/moltbot.json

# Confirm audit logging
grep '"enabled": true' ~/.clawdbot/moltbot.json | grep audit
```

## Troubleshooting

See [SKILL.md → Troubleshooting](SKILL.md#troubleshooting) for solutions to common issues:

- Environment variables not loading
- Permission denied errors
- Moltbot won't start
- Adding more DM users

## Best Practices

1. **Rotate credentials quarterly** - Replace API keys every 90 days
2. **Review audit logs weekly** - Check for unauthorized access attempts
3. **Audit DM allowlist monthly** - Remove inactive users
4. **Test command blocklist** - Verify blocked commands fail
5. **Keep Docker updated** - Security patches matter
6. **Never commit .env to git** - Add to .gitignore
7. **Backup .env securely** - Encrypted backup storage
8. **Monitor gateway logs** - Check for failed auth attempts

## Support

For questions or issues:

- Check the detailed documentation in `references/`
- Review Moltbot docs: https://docs.molt.bot
- Check Moltbot gateway logs: `moltbot gateway logs`
- Open an issue on GitHub

## License

This skill is part of the Moltbot ecosystem. See LICENSE file for details.

## Contributing

Found a bug? Have an improvement? Contributions welcome!

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Author

Created for the Moltbot security hardening initiative.

---

**Status**: ✅ All 10 security fixes implemented and verified

**Last Updated**: January 2026

**Compatibility**: Moltbot 2026.1.x+
