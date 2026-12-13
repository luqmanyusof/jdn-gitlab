#!/usr/bin/env bash
# Usage: scripts/deploy.sh <staging|production> <version>
# Copies the build/ folder to $DEPLOY_BASE/<env>/releases/<version>
# and switches the "current" link to it in one step.
set -euo pipefail

persekitaran="${1:-}"
versi="${2:-}"
DEPLOY_BASE="${DEPLOY_BASE:-/srv/sistem-aduan}"
BUILD_DIR="${BUILD_DIR:-build}"

case "$persekitaran" in
  staging)    port=8081 ;;
  production) port=8082 ;;
  *) echo "Guna: $0 <staging|production> <versi>"; exit 1 ;;
esac

if [ -z "$versi" ]; then
  echo "Versi tidak diberi. Guna: $0 $persekitaran <versi>"
  exit 1
fi

if [ ! -f "$BUILD_DIR/index.html" ]; then
  echo "Folder $BUILD_DIR tiada index.html. Jalankan job build dahulu."
  exit 1
fi

sasaran="$DEPLOY_BASE/$persekitaran/releases/$versi"
echo "Deploy versi $versi ke $persekitaran: $sasaran"

rm -rf "$sasaran"
mkdir -p "$sasaran"
cp -r "$BUILD_DIR"/. "$sasaran"/

# Switch the link atomically: make a new link, then rename it over "current".
ln -sfn "$sasaran" "$DEPLOY_BASE/$persekitaran/current.baru"
mv -T "$DEPLOY_BASE/$persekitaran/current.baru" "$DEPLOY_BASE/$persekitaran/current"

echo "Siap. Buka http://192.168.56.10:$port"
