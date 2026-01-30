# Fix #2: DM Policy Restriction

**Vulnerability**: DM policy allows all users to message the bot

## Impact
- Anyone with Telegram account can DM the bot
- No user validation or authorization
- Potential for abuse, spam, or social engineering

## The Fix

Change DM policy from `"pairing"` to `"allowlist"`:

**Before**:
```json
"channels": {
  "telegram": {
    "dmPolicy": "pairing"
  }
}
```

**After**:
```json
"channels": {
  "telegram": {
    "dmPolicy": "allowlist",
    "dmAllowlist": ["1626939313"]
  }
}
```

## How It Works

- **allowlist**: Only users in `dmAllowlist` can start DMs
- **pairing**: Any user can pair with the bot (less secure)
- **disabled**: No DMs allowed at all

## Adding Users

Add user IDs to `dmAllowlist`:

```json
"dmAllowlist": [
  "1626939313",  // Renato
  "YOUR_USER_ID"
]
```

To find your Telegram user ID:
1. Message @userinfobot on Telegram
2. It responds with your user ID

## Verification

```bash
# Check allowlist is configured
grep -A 2 "dmAllowlist" ~/.clawdbot/moltbot.json

# Check policy is set to allowlist
grep "dmPolicy" ~/.clawdbot/moltbot.json
```

## Managing the Allowlist

Add a new user:
```bash
# Edit config
nano ~/.clawdbot/moltbot.json

# Find "dmAllowlist" and add their ID
# Then restart Moltbot
moltbot gateway restart
```

Remove a user:
```bash
# Same process - remove their ID from the list
# Restart Moltbot
```

## Testing

**Allowed user**: Message the bot → works ✅

**Blocked user**: Message the bot → no response (silently rejected)

## Best Practices

1. **Audit regularly** - Review who's on the allowlist monthly
2. **Remove inactive users** - Keep allowlist minimal
3. **Log DM attempts** - Check audit logs for unauthorized access
4. **Use separate accounts** - Don't share user IDs across systems
