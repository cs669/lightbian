#!/usr/bin/env bash
# Downloads the Tailscale repo signing key into the image.
# Keys aren't committed so they can't go stale. Compare the printed
# fingerprints against each vendor's website the first time you build.
set -euo pipefail

DEST="$(cd "$(dirname "$0")/.." && pwd)/config/includes.chroot_before_packages/usr/share/keyrings"
mkdir -p "$DEST"

fetch() {
  echo "Fetching $2"
  curl -fsSL --retry 3 -o "$DEST/$1" "$2"
}

fetch tailscale-archive-keyring.gpg https://pkgs.tailscale.com/stable/debian/trixie.noarmor.gpg

echo
echo "Key fingerprint, check it against tailscale.com:"
for k in "$DEST"/*; do
  echo "== $(basename "$k")"
  gpg --show-keys --with-fingerprint "$k" 2>/dev/null | grep -E '^ +[0-9A-F ]{40,}' || true
done
