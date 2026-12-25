#!/usr/bin/env bash
set -euo pipefail

# One-command signed release APK + version.json + GitHub Release.
# Usage: ./scripts/release.sh v1.0.1 2 1.0.1 "Bug fixes"
TAG="${1:?Usage: ./scripts/release.sh <tag> <versionCode> <versionName> [notes]}"
CODE="${2:?Provide integer versionCode}"
NAME="${3:?Provide versionName}"
NOTES="${4:-New Shortlist release}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/app"

flutter test
flutter build apk --release --build-number="$CODE" --build-name="$NAME"

APK="$ROOT/app/build/app/outputs/flutter-apk/app-release.apk"
VER_JSON="$ROOT/app/build/app/outputs/flutter-apk/version.json"
REPO="sanskardeepT/Shortlist---Read-the-shortlisted-Aim-to-be-shortlisted"

cat > "$VER_JSON" <<EOF
{
  "versionCode": $CODE,
  "versionName": "$NAME",
  "apkUrl": "https://github.com/$REPO/releases/download/$TAG/app-release.apk",
  "notes": "$NOTES"
}
EOF

gh release create "$TAG" "$APK" "$VER_JSON" --title "Shortlist $NAME" --notes "$NOTES"
echo "Released $TAG ($NAME+$CODE)"
