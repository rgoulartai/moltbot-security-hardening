# Fix #10: Cryptographic Pairing Codes + Rate Limiting

**Vulnerability**: Weak/default pairing codes; no rate limiting

## Impact
- Brute force attacks possible
- Weak codes easy to guess
- No protection against repeated failed attempts
- Attackers can try unlimited combinations

## The Fix

Use cryptographically secure random codes with rate limiting:

```json
"security": {
  "pairingCodes": {
    "algorithm": "crypto.random",
    "length": 32,
    "format": "hex",
    "rateLimit": {
      "maxAttempts": 5,
      "windowSeconds": 300,
      "blockDurationMinutes": 15
    }
  }
}
```

## How It Works

**Pairing Code Generation**:
- Algorithm: Cryptographically secure random (not predictable)
- Length: 32 hexadecimal characters
- Entropy: 128 bits (2^128 = 3.4 × 10^38 possibilities)
- Example: `a7f3c8e2b1d9f4a6c5e8b2d1f9a3c7e5`

**Rate Limiting**:
- Max 5 incorrect attempts
- In 5-minute window (300 seconds)
- After 5 failures: 15-minute lockout
- Prevents brute force attacks

## Example Attack Scenarios

### Weak Code (Before)
```
Attacker tries: "0000", "0001", "0002"...
In 1 second, tries 100 codes
After ~100 seconds, gains access ❌
```

### Cryptographic Code (After)
```
Attacker tries: "abcdef...", "123456..."...
Only 5 attempts allowed per 5 minutes
After 5 failures: locked out for 15 minutes
Would need millions of years to brute force ✅
```

## Security Mathematics

**Code strength**:
- 32 hex characters = 128 bits of entropy
- Possible combinations: 2^128 ≈ 3.4 × 10^38
- At 1 billion guesses/second: would take 10^22 years

**Rate limit protection**:
- 5 attempts per 300 seconds = ~1200 attempts per day
- After 5 failures × ~700 lockouts = weeks to exhaust
- In practice: attacker gives up after first lockout

## Verification

```bash
# Check algorithm is crypto.random
grep '"algorithm": "crypto.random"' ~/.clawdbot/moltbot.json

# Check length is 32
grep '"length": 32' ~/.clawdbot/moltbot.json

# Check rate limiting is configured
grep -A 3 '"rateLimit"' ~/.clawdbot/moltbot.json

# View generated pairing code (in logs)
grep "pairing" ~/.clawdbot/logs/audit.log | tail -5
```

## Testing Rate Limiting

Simulate failed pairing attempts:

```bash
# After 5 failed attempts in 5 minutes:
# User is locked out for 15 minutes
# Attempting 6th pairing fails immediately
```

## Recovery from Lockout

If user gets locked out:

```bash
# Wait 15 minutes for automatic unlock

# Or: regenerate pairing code
# (requires access to Moltbot console)
moltbot pairing regenerate
```

## Pairing Code Rotation

For sensitive deployments, rotate codes weekly:

```bash
# Generate new pairing code
moltbot pairing new

# Old code invalidated
# Users must pair again with new code
```

## Shared Secrets

For multi-user deployments, consider:

1. **One-time codes**: Generate unique code per user
2. **Time-based codes**: TOTP (like 2FA) for pairing
3. **Hardware tokens**: Physical security keys

Example with TOTP:
```bash
moltbot pairing --method totp
# User scans QR code in authenticator app
# Pairing requires TOTP code (changes every 30s)
```

## Best Practices

1. **Never reuse codes** - Generate new for each user
2. **Log all attempts** - Audit trail of pairing activity
3. **Revoke old codes** - Remove unused pairing codes
4. **Educate users** - Explain rate limiting during lockout
5. **Monitor lockouts** - Alert on suspicious pairing activity

## Troubleshooting

**"Pairing attempt locked out"**
- Wait 15 minutes for automatic unlock
- Or contact admin to regenerate code
- Check rate limit: `grep rateLimit ~/.clawdbot/moltbot.json`

**"Code rejected despite correct entry"**
- Verify code hasn't expired (if time-based)
- Check whitespace/formatting
- Request new pairing code

**"Rate limiting too strict"**
- Adjust maxAttempts (default: 5)
- Increase windowSeconds (default: 300)
- Reduce blockDurationMinutes (default: 15)

Example: Allow 10 attempts per 10 minutes:
```json
"rateLimit": {
  "maxAttempts": 10,
  "windowSeconds": 600,
  "blockDurationMinutes": 10
}
```
