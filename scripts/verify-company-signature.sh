#!/bin/bash
# Verify the actual signed bundle before any direct release is published.
set -euo pipefail
app="${1:?expected an app bundle}"
team="${APPLE_TEAM_ID:?missing company team ID}"
codesign --verify --strict --deep "$app"
details=$(codesign -dv --verbose=4 "$app" 2>&1)
if [[ ! "$team" =~ ^[A-Z0-9]{10}$ ]] ||
   ! grep -Fxq "TeamIdentifier=$team" <<<"$details" ||
   ! grep -Fixq "Authority=Developer ID Application: Edamame Labs LLC ($team)" <<<"$details" ||
   ! grep -Fxq 'Identifier=com.holdtotalk.app' <<<"$details"; then
    echo "Release blocked. Expected Hold To Talk signed by Edamame Labs LLC with the configured Apple team." >&2
    exit 1
fi
spctl --assess --type execute --verbose "$app"
