#!/usr/bin/env bash

set -euo pipefail

PROFILE="$HOME/.config/vivaldi-snapshot"
out="$(realpath -m "${1:-$PWD/vivaldi-snapshot.zip}")"

paths=(
  "First Run"
  "Local State"
  "NativeMessagingHosts"
  "Default/AdBlockState"
  "Default/Bookmarks"
  "Default/ClientCertificates"
  "Default/Cookies"
  "Default/DNR Extension Rules"
  "Default/EncryptedBookmarks2"
  "Default/Extension Cookies"
  "Default/Extension Rules"
  "Default/Extensions"
  "Default/Extension Scripts"
  "Default/Extension State"
  "Default/Favicons"
  "Default/File System"
  "Default/GCM Store"
  "Default/History"
  "Default/IndexedDB"
  "Default/Local App Settings"
  "Default/Local Extension Settings"
  "Default/Local Storage"
  "Default/Login Data"
  "Default/Network Action Predictor"
  "Default/Preferences"
  "Default/PreferredApps"
  "Default/Secure Preferences"
  "Default/ServerCertificate"
  "Default/Service Worker/Database"
  "Default/Sessions"
  "Default/Sessions_Encrypted"
  "Default/Session Storage"
  "Default/Shortcuts"
  "Default/Storage"
  "Default/Sync App Settings"
  "Default/Sync Data"
  "Default/Sync Extension Settings"
  "Default/Top Sites"
  "Default/Web Applications"
  "Default/Web Data"
  "Default/WebStorage"
)

[[ -d "$PROFILE" ]] || { echo "Profile not found: $PROFILE" >&2; exit 1; }

# Databases must not be copied while Vivaldi writes to them
if pgrep -f '/opt/vivaldi-snapshot/vivaldi-bin' >/dev/null; then
  echo "Vivaldi Snapshot is running, close it first." >&2
  exit 1
fi

existing=()
for p in "${paths[@]}"; do
  if [[ -e "$PROFILE/$p" ]]; then
    existing+=("vivaldi-snapshot/$p")
  else
    echo "Not in the profile, skipped: $p" >&2
  fi
done

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

# Build into a fresh archive, so entries removed from the profile don't linger
(cd "$HOME/.config" && zip -r -y -q "$tmpdir/out.zip" "${existing[@]}")
mv "$tmpdir/out.zip" "$out"

echo "Created $out ($(du -h "$out" | cut -f1), ${#existing[@]} entries)"
