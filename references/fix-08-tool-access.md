# Fix #8: Restrict MCP Tool Access

**Vulnerability**: All MCP tools available; dangerous tools not restricted

## Impact
- Shell execution can run any command
- System control tools can reboot/shutdown
- Unlimited filesystem access
- Privilege escalation possibilities

## The Fix

Restrict MCP tools to safe allowlist:

```json
"security": {
  "tools": {
    "mcp": {
      "allowlist": ["memory", "filesystem:read", "web:fetch"],
      "denylist": ["shell:exec", "system:reboot"]
    }
  }
}
```

## Tool Categories

### Allowed (Safe)
| Tool | Purpose | Risk |
|------|---------|------|
| `memory` | Access local memory/notes | Low - read-only |
| `filesystem:read` | Read local files | Low - read-only |
| `web:fetch` | Fetch external pages | Medium - content validation required |

### Denied (Dangerous)
| Tool | Purpose | Risk |
|------|---------|------|
| `shell:exec` | Run arbitrary shell commands | Critical |
| `system:reboot` | Reboot system | Critical |
| `system:shutdown` | Shutdown system | Critical |
| `docker:exec` | Run Docker commands | Critical |

## Available Tools (Reference)

Common Moltbot tools:

```
✅ SAFE (Enabled by default)
  - memory                 # Local memory access
  - filesystem:read        # Read files
  - filesystem:stat        # Check file info
  - web:fetch              # Fetch URLs
  - session:history        # Read session logs

⚠️  MEDIUM (Use with caution)
  - filesystem:write       # Write files
  - filesystem:mkdir       # Create directories
  - filesystem:delete      # Delete files
  - process:exec          # Run local process
  - git:*                 # Git operations

❌ DANGEROUS (Block by default)
  - shell:exec             # Arbitrary shell commands
  - sudo:*                 # Privilege escalation
  - system:reboot          # System reboot
  - system:shutdown        # System shutdown
  - docker:*              # Docker control
```

## Allowlist vs Denylist

**Allowlist** (Recommended):
```json
"allowlist": ["memory", "filesystem:read", "web:fetch"]
```
- Only listed tools available
- Safer default
- Requires explicit opt-in

**Denylist** (Less Safe):
```json
"denylist": ["shell:exec", "system:reboot"]
```
- All tools except listed are available
- More permissive
- Safer for new tools added later, but riskier overall

**Best practice**: Use allowlist for security-sensitive deployments.

## Configuration Examples

### Minimal (Most Secure)
```json
"allowlist": ["memory", "filesystem:read", "web:fetch"]
```
- Only essentials
- No write access
- No shell execution

### Conservative (Recommended)
```json
"allowlist": [
  "memory",
  "filesystem:read",
  "filesystem:write",
  "web:fetch",
  "process:exec"
],
"denylist": ["shell:exec", "system:reboot", "docker"]
```
- Write access for files
- Process execution allowed
- Dangerous tools blocked

### Permissive (Less Secure)
```json
"allowlist": ["*"],
"denylist": ["system:reboot", "system:shutdown"]
```
- Most tools available
- Only system-critical operations blocked
- Higher risk

## Verification

```bash
# Check allowlist
grep -A 2 '"allowlist"' ~/.clawdbot/moltbot.json

# Check denylist
grep -A 2 '"denylist"' ~/.clawdbot/moltbot.json

# List available tools
moltbot tools list

# Check if tool is enabled
moltbot tools check shell:exec
# Output: Tool blocked (not in allowlist)
```

## Adding/Removing Tools

To add a tool to allowlist:

```json
"allowlist": [
  "memory",
  "filesystem:read",
  "web:fetch",
  "new-tool"  // Add here
]
```

Then restart:
```bash
moltbot gateway restart
```

## Testing Tool Restrictions

```bash
# This should work (memory is allowed)
moltbot tool memory read MEMORY.md
# Output: [content]

# This should fail (shell:exec is blocked)
moltbot tool shell:exec "rm -rf /"
# Output: Error - Tool 'shell:exec' is not available
```

## Safe Alternatives

Instead of blocked tools, use safe alternatives:

```bash
# Instead of: shell:exec (BLOCKED)
# Use: process:exec (SAFE)
# Runs specific binary, not arbitrary shell

# Instead of: system:reboot (BLOCKED)
# Use: admin interface or manual reboot

# Instead of: sudo:* (BLOCKED)
# Use: proper service permissions
```

## Audit Tool Usage

Monitor tool usage:

```bash
# Check tool call logs
grep "tool:" ~/.clawdbot/logs/tools.log | head -20

# Find blocked tool attempts
grep "not available\|denied" ~/.clawdbot/logs/audit.log

# Analysis: which tools most used
jq '.tool' ~/.clawdbot/logs/tools.log | sort | uniq -c | sort -rn
```

## Best Practices

1. **Use allowlist, not denylist** - More secure
2. **Start minimal** - Add tools as needed
3. **Audit usage** - Check logs weekly
4. **Document changes** - Why tool was added/removed
5. **Regular review** - Quarterly audit of active tools
6. **Test after changes** - Verify intended tools work

## Compliance & Security

Tool restrictions help with:
- **Least Privilege** - Only tools needed
- **Defense in Depth** - Layered security
- **Compliance** - SOC 2, ISO 27001 requirements
- **Audit Trail** - Track tool usage

## Troubleshooting

**"Tool not available"**
- Tool not in allowlist
- Check: `moltbot tools check <tool>`
- Add to allowlist if needed

**"Cannot write files"**
- `filesystem:write` not in allowlist
- Add if legitimate need
- Consider: use read-only instead

**"Shell not working"**
- `shell:exec` is blocked (by design)
- Use `process:exec` with specific binary
- Or request temporary exception
