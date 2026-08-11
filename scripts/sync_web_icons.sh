#!/usr/bin/env bash
# Generate favicon + PWA icons from a single master logo.
# Usage: ./scripts/sync_web_icons.sh [path/to/logo.png]
# Default source: web/logo.png

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="${1:-$ROOT/web/logo.png}"

if [[ ! -f "$SOURCE" ]]; then
  echo "Logo not found: $SOURCE"
  echo "Add your logo as web/logo.png (512x512 or larger), then run this script."
  exit 1
fi

mkdir -p "$ROOT/web/icons"

echo "Generating web icons from: $SOURCE"

# Favicon sizes
sips -z 32 32 "$SOURCE" --out "$ROOT/web/favicon.png" >/dev/null
sips -z 16 16 "$SOURCE" --out "$ROOT/web/favicon-16.png" >/dev/null
sips -z 32 32 "$SOURCE" --out "$ROOT/web/favicon-32.png" >/dev/null
sips -z 48 48 "$SOURCE" --out "$ROOT/web/favicon-48.png" >/dev/null

# PWA / social preview icons
sips -z 192 192 "$SOURCE" --out "$ROOT/web/icons/Icon-192.png" >/dev/null
sips -z 512 512 "$SOURCE" --out "$ROOT/web/icons/Icon-512.png" >/dev/null
cp "$ROOT/web/icons/Icon-192.png" "$ROOT/web/icons/Icon-maskable-192.png"
cp "$ROOT/web/icons/Icon-512.png" "$ROOT/web/icons/Icon-maskable-512.png"

# Open Graph preview (square; platforms crop as needed)
sips -z 512 512 "$SOURCE" --out "$ROOT/web/og-image.png" >/dev/null

echo "Done. Rebuild and redeploy:"
echo "  flutter build web --release"
