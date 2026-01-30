# Fix #3: Sandbox + Docker Network Isolation

**Vulnerability**: Sandbox disabled by default; no network isolation

## Impact
- Untrusted operations run without containment
- Containers can access external network
- Container-to-container communication possible
- Potential for lateral movement and data exfiltration

## The Fix

Enable sandbox with Docker network isolation:

```json
"sandbox": {
  "enabled": true,
  "mode": "all",
  "docker": {
    "enabled": true,
    "network": "none",
    "capabilities": ["NET_BIND_SERVICE"],
    "privileged": false,
    "readOnlyRootFilesystem": true
  }
}
```

## What This Does

| Setting | Effect |
|---------|--------|
| `sandbox.enabled: true` | All operations are sandboxed |
| `sandbox.mode: "all"` | Sandbox untrusted operations |
| `docker.network: "none"` | Containers cannot access network |
| `capabilities: ["NET_BIND_SERVICE"]` | Only needed capability for port binding |
| `privileged: false` | Containers run without elevated privileges |
| `readOnlyRootFilesystem: true` | Filesystem is read-only (safer) |

## How Network Isolation Works

With `network: "none"`:
- ❌ Container cannot access internet
- ❌ Container cannot reach external services
- ❌ Container cannot access other containers
- ✅ Container can still read from mounted volumes
- ✅ Container can still write to temporary directories

This prevents:
- Data exfiltration via network requests
- Command & control communication
- SSRF attacks (Server-Side Request Forgery)

## Verification

```bash
# Verify sandbox is enabled
grep '"enabled": true' ~/.clawdbot/moltbot.json | grep -A 2 sandbox

# Check network isolation
grep '"network": "none"' ~/.clawdbot/moltbot.json

# Check read-only filesystem
grep '"readOnlyRootFilesystem": true' ~/.clawdbot/moltbot.json
```

## Testing

After enabling sandbox, test that:

1. **Local operations work**: File reading/writing, computation
2. **Network is blocked**: `curl`, `wget`, DNS queries fail
3. **Containers are isolated**: Cannot communicate with host or other containers

```bash
# This should fail (network blocked)
moltbot exec "curl https://example.com"  # ❌ Connection refused

# This should work (local operations)
moltbot exec "echo 'hello'"  # ✅ hello
```

## Troubleshooting

**"No such device or address"**
- Docker daemon not running
- Run: `docker ps` to verify Docker works
- Restart Docker: `systemctl restart docker`

**"Cannot connect to network"**
- This is expected with `network: "none"`
- Use local file operations instead

**"Permission denied"**
- Ensure `privileged: false`
- Check file permissions on mounted volumes

## Docker Capabilities

The `NET_BIND_SERVICE` capability allows binding to ports < 1024. Remove if not needed:

```json
"capabilities": []
```

For Moltbot (which uses ports > 1024), this is optional.

## Best Practices

1. **Keep sandbox.mode: "all"** - Maximize coverage
2. **Don't disable network isolation** - It's a core security boundary
3. **Monitor sandbox violations** - Check logs for attempted network access
4. **Test thoroughly** - Ensure your tools work with network isolation
