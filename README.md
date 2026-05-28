# SIN-Hermes-Google-Bundle

One-command Google Workspace setup for Hermes Agent. Automates OAuth2 client creation, token generation, and Gmail/Drive/Calendar/Sheets/Docs access.

## Quick Start

```bash
# Install and setup everything
bash <(curl -s https://raw.githubusercontent.com/SIN-Hermes-Bundles/SIN-Hermes-Google-Bundle/main/install.sh)

# Or clone and run
gh repo clone SIN-Hermes-Bundles/SIN-Hermes-Google-Bundle
cd SIN-Hermes-Google-Bundle
./install.sh
```

## What It Does

1. **Fetches secrets** from Infisical (GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET)
2. **Creates OAuth credentials** `google_client_secret.json` in `~/.hermes/`
3. **Generates auth URL** for Google OAuth consent screen
4. **Exchanges auth code** for access token (`~/.hermes/google_token.json`)
5. **Verifies** Gmail/Drive/Calendar access works

## Prerequisites

- Hermes Agent installed
- Infisical CLI authenticated (with access to workspace `fa7758b4-f84c-4297-966e-710056d531ef`)
- Google account (zukunftsorientierte.energie@gmail.com)

## Manual Steps (One-Time)

The installer automates everything except the browser approval:

1. Run `./install.sh`
2. Open the printed Google OAuth URL in your browser
3. Approve the permissions
4. Copy the redirected URL (or just the `code=...` part)
5. Paste it back into the terminal
6. Done — token auto-refreshes forever

## Files

| File | Purpose |
|------|---------|
| `install.sh` | Main installer — downloads secrets, creates OAuth config, runs auth flow |
| `setup-google.sh` | Quick re-auth if token expires or scopes change |
| `google_client_secret.json` | OAuth Desktop app credentials (auto-generated from Infisical) |

## Usage After Setup

```bash
# Quick Gmail actions
GMAIL="~/.hermes/skills/productivity/google-workspace/scripts/gmail-quick.sh"
$GMAIL unread 5
$GMAIL read <id>
$GMAIL send "to@example.com" "Subject" "Body"

# Full Google API
GAPI="python ~/.hermes/skills/productivity/google-workspace/scripts/google_api.py"
$GAPI gmail search "is:unread"
$GAPI calendar list
$GAPI drive upload file.pdf
```

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `infisical login required` | Run `infisical login` first |
| `403: access_denied` | Add your Google account as test user in [Google Cloud Console](https://console.cloud.google.com/auth/audience) |
| `Token expired` | Run `./setup-google.sh` to refresh |
| `Missing scopes` | Run `./setup-google.sh --revoke` then re-auth |

## Related

- [SIN-Hermes-Complete](https://github.com/SIN-Hermes-Bundles/SIN-Hermes-Complete) — Meta-installer for all bundles
- [SIN-Hermes-Provider-Bundle](https://github.com/SIN-Hermes-Bundles/SIN-Hermes-Provider-Bundle) — AI provider config

---

Maintained by SIN-Hermes-Bundles.
