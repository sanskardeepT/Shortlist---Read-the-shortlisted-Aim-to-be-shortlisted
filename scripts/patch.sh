#!/usr/bin/env bash
set -euo pipefail

# One-command Shorebird Dart code push (no native changes).
# Applies on next app restart. Check free-plan monthly patch-install limits in Shorebird console.
cd "$(dirname "$0")/../app"
shorebird patch android --release-version=1.0.0+1
