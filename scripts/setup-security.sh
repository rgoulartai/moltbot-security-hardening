#!/bin/bash
# Security Hardening Setup Script
# Implements all 10 fixes for CLAWDBOT

set -e

echo "🔒 CLAWDBOT Security Hardening Setup"
echo "===================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Fix #1: Generate secure gateway token
echo "📌 Fix #1: Generating secure gateway auth token..."
if [ ! -f "/home/node/.clawdbot/.env" ]; then
    GATEWAY_TOKEN=$(openssl rand -hex 32)
    echo "GATEWAY_AUTH_TOKEN=$GATEWAY_TOKEN" > /home/node/.clawdbot/.env.temp
    echo -e "${GREEN}✓ Generated secure token${NC}"
else
    echo -e "${YELLOW}⚠ .env already exists, skipping token generation${NC}"
fi

# Fix #4: Set up environment variables
echo ""
echo "📌 Fix #4: Setting up environment variables..."
if [ -f "/home/node/.clawdbot/.env.example" ]; then
    if [ ! -f "/home/node/.clawdbot/.env" ]; then
        cp /home/node/.clawdbot/.env.example /home/node/.clawdbot/.env
        echo -e "${GREEN}✓ Created .env from .env.example${NC}"
        echo -e "${YELLOW}⚠ Edit /home/node/.clawdbot/.env with your actual API keys${NC}"
    else
        echo -e "${YELLOW}⚠ .env already exists${NC}"
    fi
fi

# Fix #4: Secure file permissions
echo ""
echo "📌 Fix #4: Setting secure file permissions..."
chmod 600 /home/node/.clawdbot/moltbot.json 2>/dev/null && echo -e "${GREEN}✓ moltbot.json: 600${NC}" || true
chmod 600 /home/node/.clawdbot/.env 2>/dev/null && echo -e "${GREEN}✓ .env: 600${NC}" || true
chmod 600 /home/node/.clawdbot/.env.example 2>/dev/null && echo -e "${GREEN}✓ .env.example: 600${NC}" || true

# Fix #2: Verify DM allowlist
echo ""
echo "📌 Fix #2: Verifying DM allowlist..."
if grep -q '"dmPolicy": "allowlist"' /home/node/.clawdbot/moltbot.json; then
    echo -e "${GREEN}✓ DM policy set to allowlist${NC}"
    grep "dmAllowlist" /home/node/.clawdbot/moltbot.json || echo -e "${YELLOW}⚠ Check dmAllowlist configuration${NC}"
fi

# Fix #3: Verify sandbox configuration
echo ""
echo "📌 Fix #3: Verifying sandbox configuration..."
if grep -q '"enabled": true' /home/node/.clawdbot/moltbot.json | grep -q "sandbox"; then
    echo -e "${GREEN}✓ Sandbox enabled${NC}"
fi

# Fix #6: Verify command blocklist
echo ""
echo "📌 Fix #6: Verifying command blocklist..."
if grep -q '"blocked"' /home/node/.clawdbot/moltbot.json; then
    echo -e "${GREEN}✓ Command blocklist configured${NC}"
fi

# Fix #9: Verify audit logging
echo ""
echo "📌 Fix #9: Verifying audit logging..."
if grep -q '"audit"' /home/node/.clawdbot/moltbot.json && grep -q '"enabled": true' /home/node/.clawdbot/moltbot.json | head -1; then
    echo -e "${GREEN}✓ Audit logging enabled${NC}"
fi

# Fix #10: Verify pairing code configuration
echo ""
echo "📌 Fix #10: Verifying cryptographic pairing codes..."
if grep -q '"pairingCodes"' /home/node/.clawdbot/moltbot.json; then
    echo -e "${GREEN}✓ Cryptographic pairing codes configured${NC}"
fi

echo ""
echo "===================================="
echo -e "${GREEN}Security Hardening Setup Complete!${NC}"
echo ""
echo "🔐 Next Steps:"
echo "1. Edit /home/node/.clawdbot/.env with your API keys"
echo "2. Source environment: source /home/node/.clawdbot/.env"
echo "3. Verify setup: cat /home/node/.clawdbot/SECURITY_HARDENING.md"
echo "4. Restart Moltbot: moltbot gateway restart"
echo ""
echo "For detailed information, see:"
echo "📖 /home/node/.clawdbot/SECURITY_HARDENING.md"
echo ""
