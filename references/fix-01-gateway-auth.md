# Fix #1: Gateway Authentication Token

**Vulnerability**: Gateway exposed on 0.0.0.0:13789 without authentication

## Impact
- Unauthorized users can access gateway endpoints
- No authentication required for connections
- Potential for command injection or data exfiltration

## The Fix

Move gateway auth token from plaintext config to environment variable:

**Before (Insecure)**:
```json
"gateway": {
  "auth": {
    "token": "17b6fa0fa4c9275600949fda9c8429f620f033a036cc5cd2"
  }
}
```

**After (Secure)**:
```json
"gateway": {
  "auth": {
    "token": "${GATEWAY_AUTH_TOKEN}"
  }
}
```

Environment variable:
```bash
export GATEWAY_AUTH_TOKEN=a7f3c8e2b1d9f4a6c5e8b2d1f9a3c7e5
```

## Implementation

The setup script:
1. Generates a secure 32-character hexadecimal token
2. Stores it in `~/.clawdbot/.env`
3. Updates config to reference `${GATEWAY_AUTH_TOKEN}`
4. Sets `chmod 600` permissions on .env file

## Verification

```bash
# Check token is in environment
echo $GATEWAY_AUTH_TOKEN

# Verify config references env variable
grep 'GATEWAY_AUTH_TOKEN' ~/.clawdbot/moltbot.json

# Test gateway authentication
curl -H "Authorization: Bearer $GATEWAY_AUTH_TOKEN" http://127.0.0.1:18789/status
```

## Additional Security Measures

The gateway also:
- Runs on **loopback (127.0.0.1)** - local only, not exposed to network
- Validates token on **every request**
- Logs failed authentication attempts

## Rotation

Rotate the token quarterly:

```bash
# Generate new token
NEW_TOKEN=$(openssl rand -hex 32)

# Update .env
sed -i "s/GATEWAY_AUTH_TOKEN=.*/GATEWAY_AUTH_TOKEN=$NEW_TOKEN/" ~/.clawdbot/.env

# Restart Moltbot
source ~/.clawdbot/.env
moltbot gateway restart
```

## Troubleshooting

**"gateway closed (1008): unauthorized"**
- Missing or incorrect GATEWAY_AUTH_TOKEN
- Run: `source ~/.clawdbot/.env && echo $GATEWAY_AUTH_TOKEN`
- Verify token in config matches env variable

**Token not persisting**
- Ensure .env is sourced before starting Moltbot
- Add to systemd service: `EnvironmentFile=~/.clawdbot/.env`
