#!/usr/bin/env bash
# Crea build/altra-riva.apk. Uso: CHIAVE=/percorso/altra-riva.keystore PASSWORD_CHIAVE=... strumenti/apk.sh
# Java e SDK Android si impostano nelle impostazioni dell'editor (export/android/...).
set -euo pipefail
cd "$(dirname "$0")/.."
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${CHIAVE:?manca CHIAVE}" GODOT_ANDROID_KEYSTORE_RELEASE_USER=altrariva GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="${PASSWORD_CHIAVE:?manca PASSWORD_CHIAVE}"
mkdir -p build
godot --headless --path . --import
godot --headless --path . --export-release Android build/altra-riva.apk
apksigner verify build/altra-riva.apk
ls -la build/altra-riva.apk
