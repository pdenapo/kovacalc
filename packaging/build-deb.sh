#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VERSION="$(grep '^version' kova.toml | head -1 | sed 's/.*"\(.*\)".*/\1/')"
ARCH="${ARCH:-amd64}"
PKGNAME="kova-calc"
OUTDIR="$ROOT/packaging/dist"
STAGE="$OUTDIR/${PKGNAME}_${VERSION}_${ARCH}"

rm -rf "$STAGE"
mkdir -p "$STAGE/DEBIAN" "$STAGE/usr/bin" "$OUTDIR"

echo "==> Building kova_calc"
kova build

echo "==> Staging package"
install -m 0755 "$ROOT/kova-out/dev/kova_calc" "$STAGE/usr/bin/kova-calc"
sed \
  -e "s/^Version:.*/Version: ${VERSION}/" \
  -e "s/^Architecture:.*/Architecture: ${ARCH}/" \
  "$ROOT/packaging/debian/control" > "$STAGE/DEBIAN/control"
chmod 0644 "$STAGE/DEBIAN/control"

echo "==> Building .deb"
dpkg-deb --build --root-owner-group "$STAGE"

echo "Built: ${STAGE}.deb"
