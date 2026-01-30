# Fix #9: Comprehensive Audit Logging

**Vulnerability**: No audit logging enabled; no activity trail

## Impact
- No visibility into what Moltbot did
- Cannot detect unauthorized access or abuse
- No forensic trail for incidents
- Compliance violations (SOC 2, HIPAA, etc.)

## The Fix

Enable comprehensive audit logging:

```json
"security": {
  "audit": {
    "enabled": true,
    "logSessions": true,
    "logCommands": true,
    "logToolCalls": true,
    "retentionDays": 90
  }
}
```

## What Gets Logged

| Log Type | Captures | Use Case |
|----------|----------|----------|
| **Sessions** | User login, start time, end time, IP | Track who accessed Moltbot |
| **Commands** | Command executed, user, timestamp, result | Audit shell commands |
| **Tool Calls** | Tool invoked, parameters, output | Track tool usage |
| **Errors** | Failures, warnings, security events | Detect attacks/issues |

## Log Locations

```bash
# Audit logs
~/.clawdbot/logs/audit.log

# Session logs
~/.clawdbot/logs/sessions.log

# Command logs
~/.clawdbot/logs/commands.log

# Tool call logs
~/.clawdbot/logs/tools.log
```

## Viewing Logs

```bash
# Recent audit events
tail -f ~/.clawdbot/logs/audit.log

# Search for specific command
grep "rm" ~/.clawdbot/logs/commands.log

# Failed authentication attempts
grep "unauthorized\|denied" ~/.clawdbot/logs/audit.log

# Tool usage analysis
jq '.tool' ~/.clawdbot/logs/tools.log | sort | uniq -c
```

## Log Rotation

Logs auto-rotate daily:

```bash
# View rotated logs
ls ~/.clawdbot/logs/
# audit.log.2026-01-29
# audit.log.2026-01-28
# ...
```

Retention policy:
- Keep logs for 90 days
- Older logs are automatically deleted
- Archive important logs manually if needed

## Forensic Analysis

After a security incident:

```bash
# Timeline of all events
grep "2026-01-30" ~/.clawdbot/logs/audit.log | sort

# Suspicious tool calls
grep -v "memory\|filesystem:read" ~/.clawdbot/logs/tools.log

# Failed attempts
grep "error\|failed" ~/.clawdbot/logs/* | head -20
```

## Exporting Logs

```bash
# Export to JSON for analysis
cat ~/.clawdbot/logs/audit.log | jq . > audit-export.json

# Export with date range
grep "2026-01-30" ~/.clawdbot/logs/audit.log > today-events.log

# Create archive for storage
tar czf audit-2026-01.tar.gz ~/.clawdbot/logs/audit.log.*
```

## Compliance

Audit logging helps with:
- **SOC 2 Type II** - Demonstrate activity monitoring
- **HIPAA** - Required for healthcare data access
- **PCI DSS** - Payment card processing audit trail
- **GDPR** - Activity logging for data access

## Best Practices

1. **Review logs weekly** - Check for anomalies
2. **Archive logs monthly** - Backup important logs
3. **Set up alerts** - Notify on suspicious activity
4. **Rotate securely** - Encrypted backup storage
5. **Document policies** - Clear logging retention policy
6. **Monitor disk space** - Logs consume storage over time

## Troubleshooting

**"Log directory not found"**
- Create it: `mkdir -p ~/.clawdbot/logs`
- Check permissions: `chmod 700 ~/.clawdbot/logs`

**"Logs too large"**
- Check retention: `du -sh ~/.clawdbot/logs/`
- Consider archiving old logs manually
- Adjust `retentionDays` if needed

**"Cannot read logs"**
- Check file permissions: `ls -la ~/.clawdbot/logs/`
- May need: `sudo` to access other user's logs
