# Fix #6: Dangerous Commands Blocklist

**Vulnerability**: Dangerous commands (rm, curl pipes, git push --force) allowed

## Impact
- Accidental or malicious data destruction (`rm -rf`)
- Command injection via curl pipes
- Destructive git operations
- Privilege escalation attempts

## The Fix

Block dangerous commands and require approval for sensitive ones:

```json
"security": {
  "commands": {
    "blocked": [
      "rm -rf",
      "curl |",
      "git push --force",
      "sudo",
      "chmod 777",
      "dd if="
    ],
    "requiresApproval": [
      "passwd",
      "chown",
      "chgrp",
      "userdel",
      "systemctl"
    ]
  }
}
```

## Blocked vs. Approval-Required

| Type | Behavior | Use Case |
|------|----------|----------|
| **Blocked** | Command fails silently | Dangerous, never needed in automation |
| **Approval** | Requires confirmation | Legitimate but sensitive operations |

## Blocked Commands Explained

| Command | Reason | Safe Alternative |
|---------|--------|-------------------|
| `rm -rf` | Recursive deletion can destroy system | `trash` command |
| `curl \|` | Piped curl enables injection | Separate curl + processing |
| `git push --force` | Rewrites history, breaks collaboration | `git push` with pull request |
| `sudo` | Privilege escalation | Run with proper permissions |
| `chmod 777` | World-writable (insecure) | `chmod 755` or `chmod 600` |
| `dd if=` | Low-level disk operations | Use standard tools |

## Approval-Required Commands

These are legitimate but need human approval:

```bash
passwd              # Password changes
chown/chgrp         # Permission ownership
userdel             # User deletion
systemctl           # System service control
```

When an approval-required command is executed:
1. Moltbot pauses and requests confirmation
2. User must explicitly approve
3. Command is logged with approval
4. Audit trail is created

## Configuration

### Adding Commands to Blocklist

```json
"blocked": [
  "rm -rf",      // Block rm -rf
  "curl |",      // Block curl piping
  "format /s"    // Block disk formatting
]
```

### Adding Commands to Approval List

```json
"requiresApproval": [
  "reboot",
  "shutdown"
]
```

## Testing

```bash
# This should fail (blocked)
moltbot exec "rm -rf /tmp/*"
# Output: Error - Command 'rm -rf' is blocked for security

# This should pause for approval
moltbot exec "passwd user"
# Output: Requires approval. Approve? [y/N]
```

## Verification

```bash
# Check blocklist
grep -A 6 '"blocked"' ~/.clawdbot/moltbot.json

# Check approval-required list
grep -A 5 '"requiresApproval"' ~/.clawdbot/moltbot.json
```

## Best Practices

1. **Never unblock `rm -rf`** - Use `trash` instead
2. **Log approvals** - Audit trail is essential
3. **Review regularly** - Update blocklist quarterly
4. **Test before deployment** - Ensure legitimate tools aren't blocked
5. **Document blocklist** - Team should know what's blocked and why

## Safe Alternatives

Replace dangerous commands:

```bash
# Instead of: rm -rf /path
# Use:
trash /path              # Recoverable deletion
rm /path                 # Single file deletion

# Instead of: curl url | bash
# Use:
script=$(curl url)
bash <<< "$script"       # Separate steps

# Instead of: git push --force
# Use:
git push                 # Normal push (requires PR)
git push --force-with-lease  # Safer force option

# Instead of: sudo command
# Use:
# Run with proper permissions
# Use systemd service with correct user
```

## Troubleshooting

**"Command blocked for security"**
- Command is in blocklist
- Check legitimate alternatives in list above
- Contact team to discuss unblocking if needed

**"Approval request timed out"**
- Approval window usually 5-10 minutes
- Re-run command if timed out
