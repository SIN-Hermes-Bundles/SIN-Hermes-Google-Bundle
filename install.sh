#!/usr/bin/env bash
set -euo pipefail

# SIN-Hermes-Google-Bundle Installer
# Automates Google Workspace OAuth setup for Hermes Agent

HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
INFISICAL_PROJECT="fa7758b4-f84c-4297-966e-710056d531ef"
GOOGLE_CLIENT_SECRET="${HERMES_HOME}/google_client_secret.json"
GOOGLE_TOKEN="${HERMES_HOME}/google_token.json"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_err() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check prerequisites
check_deps() {
    log_info "Checking prerequisites..."
    
    command -v infisical >/dev/null 2>&1 || { log_err "infisical CLI not found. Install: https://infisical.com/docs/cli/overview"; exit 1; }
    command -v python3 >/dev/null 2>&1 || { log_err "python3 not found"; exit 1; }
    
    if [ ! -d "${HERMES_HOME}/skills/productivity/google-workspace" ]; then
        log_warn "google-workspace skill not found. Installing..."
        # Hermes will auto-install skills on first use, but we check
    fi
    
    log_info "Prerequisites OK"
}

# Fetch secrets from Infisical
fetch_secrets() {
    log_info "Fetching Google OAuth secrets from Infisical..."
    
    export INFISICAL_API_URL="https://eu.infisical.com"
    
    CLIENT_ID=$(infisical secrets get GOOGLE_CLIENT_ID \
        --projectId "${INFISICAL_PROJECT}" --env dev --path / --silent 2>/dev/null | grep -o 'GOOGLE_CLIENT_ID[[:space:]]*\(.*\)' | sed 's/.*\s//')
    
    CLIENT_SECRET=$(infisical secrets get GOOGLE_CLIENT_SECRET \
        --projectId "${INFISICAL_PROJECT}" --env dev --path / --silent 2>/dev/null | grep -o 'GOOGLE_CLIENT_SECRET[[:space:]]*\(.*\)' | sed 's/.*\s//')
    
    if [ -z "$CLIENT_ID" ] || [ -z "$CLIENT_SECRET" ]; then
        log_err "Failed to fetch secrets from Infisical. Run 'infisical login' first."
        exit 1
    fi
    
    log_info "Secrets fetched successfully"
}

# Create google_client_secret.json
create_client_secret() {
    log_info "Creating ${GOOGLE_CLIENT_SECRET}..."
    
    cat > "${GOOGLE_CLIENT_SECRET}" <<EOF
{
    "installed": {
        "client_id": "${CLIENT_ID}",
        "client_secret": "${CLIENT_SECRET}",
        "auth_uri": "https://accounts.google.com/o/oauth2/auth",
        "token_uri": "https://oauth2.googleapis.com/token",
        "redirect_uris": ["http://localhost:1", "urn:ietf:wg:oauth:2.0:oob"]
    }
}
EOF
    
    log_info "OAuth client credentials saved"
}

# Run OAuth setup
run_auth() {
    log_info "Starting Google OAuth flow..."
    
    GSETUP="python ${HERMES_HOME}/skills/productivity/google-workspace/scripts/setup.py"
    
    # Check if already authenticated
    if $GSETUP --check 2>/dev/null | grep -q "AUTHENTICATED"; then
        log_info "Already authenticated!"
        return 0
    fi
    
    # Save client secret path
    $GSETUP --client-secret "${GOOGLE_CLIENT_SECRET}" >/dev/null 2>&1 || true
    
    # Generate auth URL
    log_info "Generating authorization URL..."
    AUTH_URL=$($GSETUP --auth-url 2>/dev/null)
    
    echo ""
    echo "=========================================="
    echo "  OPEN THIS URL IN YOUR BROWSER:"
    echo "  ${AUTH_URL}"
    echo "=========================================="
    echo ""
    echo "After approving, the browser will fail on 'localhost:1' — this is expected."
    echo "Copy the ENTIRE redirected URL (or just the 'code=...' part) and paste it below."
    echo ""
    
    read -rp "Paste the URL or code here: " AUTH_CODE
    
    if [ -z "$AUTH_CODE" ]; then
        log_err "No code provided"
        exit 1
    fi
    
    log_info "Exchanging code for token..."
    $GSETUP --auth-code "$AUTH_CODE"
    
    log_info "Authentication complete!"
}

# Verify setup
verify() {
    log_info "Verifying Google Workspace access..."
    
    GAPI="python ${HERMES_HOME}/skills/productivity/google-workspace/scripts/google_api.py"
    
    # Test Gmail
    RESULT=$($GAPI gmail search "is:unread" --max 1 2>&1)
    if echo "$RESULT" | grep -q "\"id\""; then
        log_info "Gmail: OK"
    else
        log_warn "Gmail: Failed (try re-running setup)"
    fi
    
    log_info "Setup verification complete"
}

# Main
main() {
    echo "=== SIN-Hermes-Google-Bundle Installer ==="
    echo ""
    
    check_deps
    fetch_secrets
    create_client_secret
    run_auth
    verify
    
    echo ""
    log_info "All done! Google Workspace is ready."
    echo ""
    echo "Quick commands:"
    echo "  GMAIL=\"~/.hermes/skills/productivity/google-workspace/scripts/gmail-quick.sh\""
    echo "  \$GMAIL unread 5"
    echo "  \$GMAIL send \"to@example.com\" \"Subject\" \"Body\""
    echo ""
    echo "Full API:"
    echo "  GAPI=\"python ~/.hermes/skills/productivity/google-workspace/scripts/google_api.py\""
    echo "  \$GAPI gmail search \"is:unread\""
    echo "  \$GAPI calendar list"
    echo "  \$GAPI drive upload file.pdf"
}

main "$@"
