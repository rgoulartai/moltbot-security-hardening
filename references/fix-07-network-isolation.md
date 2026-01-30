# Fix #7: Docker Network Isolation

**Vulnerability**: No network isolation; containers can access external network

## Impact
- Data exfiltration via HTTP requests
- Command & control communication to attacker servers
- SSRF attacks (Server-Side Request Forgery)
- Lateral movement to other systems

## The Fix

Enable Docker network isolation:

```json
"sandbox": {
  "docker": {
    "enabled": true,
    "network": "none"
  }
}
```

With `network: "none"`:
- ✅ Container runs in isolation
- ✅ No external network access
- ✅ No container-to-container communication
- ✅ Files can still be read/written locally
- ❌ Cannot curl, wget, SSH, etc.

## Architecture

```
┌─────────────────────────────────┐
│ Moltbot Host (loopback)         │
│                                 │
│  ┌──────────────────────────┐   │ ← Can communicate
│  │ Main Process             │   │
│  │ (trusted)                │   │
│  └──────────────────────────┘   │
│                                 │
│  ┌──────────────────────────┐   │
│  │ Sandbox Container        │   │
│  │ network: none ❌         │   │
│  │ (cannot exit)            │   │
│  └──────────────────────────┘   │
│                                 │
└─────────────────────────────────┘
         ❌ External Network
    (No access from container)
```

## Network Modes Comparison

| Mode | External Access | Container-to-Container | Use Case |
|------|---|---|---|
| **none** | ❌ No | ❌ No | Sandboxed tools |
| **bridge** | ✅ Yes | ✅ Yes | Network services |
| **host** | ✅ Yes | ✅ Yes | No isolation |

Moltbot uses **none** for maximum security.

## What Still Works

With `network: "none"`:

```bash
✅ Read local files
✅ Write local files
✅ CPU computations
✅ Text processing
✅ File compression
✅ Image manipulation (local)

❌ Fetch URLs (curl, wget)
❌ Make API calls
❌ SSH to remote host
❌ Communicate with external services
```

## Handling Network Requests

For legitimate network operations:

### Option 1: Run in Main Process (Trusted)
```bash
# Instead of running in sandbox:
# Run in main trusted process
exec curl "https://api.example.com"  # Trusted operation
```

### Option 2: Proxy Through Main Process
```bash
# Sandbox makes request to local proxy
# Proxy forwards to external service
curl http://localhost:8080/fetch?url=example.com
```

### Option 3: Pre-fetch Data
```bash
# Main process fetches data
# Pass data to sandbox
DATA=$(curl api.example.com)
moltbot sandbox --input "$DATA" script.py
```

## Verification

```bash
# Confirm network: none
grep '"network": "none"' ~/.clawdbot/moltbot.json

# Test network isolation
moltbot exec "curl https://example.com"
# Should fail: cannot reach network
```

## Testing Isolation

```bash
# This should work (local file)
moltbot exec "cat /tmp/test.txt"  # ✅

# This should fail (network access)
moltbot exec "curl https://google.com"  # ❌
moltbot exec "wget file.zip"  # ❌
moltbot exec "ssh user@host"  # ❌
```

## Troubleshooting

**"Cannot reach external service"**
- This is expected with `network: "none"`
- Use proxy approach if needed
- Contact team if legitimate requirement

**"Connection refused"**
- Normal with network isolation
- Ensure network: "none" is configured
- Cannot be disabled for security

**"Docker not running"**
- Verify Docker daemon: `docker ps`
- May need: `sudo systemctl start docker`

## Security Benefits

Network isolation prevents:
1. **Data exfiltration** - Malicious code cannot send data out
2. **Command & Control** - Attacker cannot communicate with sandbox
3. **Lateral movement** - Cannot attack other systems on network
4. **SSRF attacks** - Cannot access internal services
5. **Supply chain attacks** - Cannot fetch malicious dependencies

## Best Practices

1. **Keep network: none enabled** - No exceptions
2. **Use trusted proxy** - If network access absolutely needed
3. **Monitor attempts** - Log blocked network requests
4. **Test regularly** - Verify isolation still works
5. **Update Docker** - Security patches for network stack

## Further Reading

- Docker network security: https://docs.docker.com/engine/security/#linux-kernel-security
- Sandbox best practices: Moltbot docs → Security
