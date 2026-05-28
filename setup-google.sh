#!/usr/bin/env bash
set -euo pipefail

# SIN-Hermes-Google-Bundle — Quick re-auth or fresh setup

HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
GSETUP="python ${HERMES_HOME}/skills/productivity/google-workspace/scripts/setup.py"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

# Check current status
status() {
    log_info "Checking auth status..."
    $GSETUP --check 2>/dev/null || true
}

# Revoke current token
revoke() {
    log_warn "Revoking current token..."
    $GSETUP --revoke 2>/dev/null || true
    rm -f "${HERMES_HOME}/google_token.json"
    log_info "Token revoked. Re-run this script to re-authenticate."
}

# Re-authenticate (uses existing client_secret.json)
reauth() {
    log_info "Re-authenticating..."
    
    if [ ! -f "${HERMES_HOME}/google_client_secret.json" ]; then
        echo "No client_secret.json found. Run install.sh first."
        exit 1
    fi
    
    AUTH_URL=*** --auth-url 2>/dev/null)
    
    echo ""
    echo "=========================================="
    echo "  OPEN THIS URL IN YOUR BROWSER:"
    echo "  ${AUTH_URL}"
    echo "=========================================="
    echo ""
    echo "After approving, copy the 'code=...' from the failed redirect URL."
    echo ""
    
    read -rp "Paste the code here: " AUTH_CODE
    
    if [ -z "$AUTH_CODE" ]; then
        echo "No code provided. Aborting."
        exit 1
    fi
    
    $GSETUP --auth-code "$AUTH_CODE"
    log_info "Re-authenticated successfully!"
}

# Main
cmd="${1:-reauth}"

case "$cmd" in
    status)
        status
        ;;
    revoke)
        revoke
        ;;
    reauth|*)
        reauth
        ;;
esac
