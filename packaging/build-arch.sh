#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(grep '^version' "$ROOT/kova.toml" | head -1 | sed 's/.*"\(.*\)".*/\1/')"

cd "$ROOT/packaging/arch"
sed -i "s/^pkgver=.*/pkgver=${VERSION}/" PKGBUILD

run_makepkg() {
  cd "$ROOT/packaging/arch"
  makepkg -f --noextract --nodeps --noconfirm
}

if [[ "${EUID}" -eq 0 ]]; then
  if ! id builder &>/dev/null; then
    useradd -m builder
  fi
  # makepkg refuses to run as root; builder needs write access to build outputs
  chown -R builder:builder "$ROOT"
  chmod -R a+rwX "$ROOT"
  su builder -c "export PATH='$PATH'; cd '$ROOT/packaging/arch' && makepkg -f --noextract --nodeps --noconfirm"
else
  run_makepkg
fi

mkdir -p "$ROOT/packaging/dist"
cp -f "$ROOT"/packaging/arch/*.pkg.tar.* "$ROOT/packaging/dist/"
echo "Built package in packaging/dist/"
