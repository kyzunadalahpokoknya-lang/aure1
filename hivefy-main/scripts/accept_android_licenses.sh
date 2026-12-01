#!/usr/bin/env bash
set -euo pipefail

ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}"
if [[ -z "$ANDROID_SDK_ROOT" ]]; then
  echo "ANDROID_SDK_ROOT or ANDROID_HOME must point to the Android SDK." >&2
  exit 1
fi

SDKMANAGER="${SDKMANAGER:-}"
if [[ -z "$SDKMANAGER" ]] && command -v sdkmanager >/dev/null 2>&1; then
  SDKMANAGER="$(command -v sdkmanager)"
fi
if [[ -z "$SDKMANAGER" ]]; then
  for candidate in \
    "$ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager" \
    "$ANDROID_SDK_ROOT/cmdline-tools/bin/sdkmanager" \
    "$ANDROID_SDK_ROOT/tools/bin/sdkmanager"; do
    if [[ -x "$candidate" ]]; then SDKMANAGER="$candidate"; break; fi
  done
fi

if [[ -z "$SDKMANAGER" || ! -x "$SDKMANAGER" ]]; then
  echo "sdkmanager not found. Install Android SDK Command-line Tools first." >&2
  exit 1
fi

echo "Accepting Android SDK licenses..."
yes | "$SDKMANAGER" --sdk_root="$ANDROID_SDK_ROOT" --licenses >/dev/null

echo "Installing required NDK 29.0.13113456..."
"$SDKMANAGER" --sdk_root="$ANDROID_SDK_ROOT" "ndk;29.0.13113456"
echo "Android SDK licenses accepted and required NDK installed."
