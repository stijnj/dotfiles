#!/bin/bash
# Installs OpenMono (https://openmono.com) -- the one monospace font used
# everywhere: "OpenMono" in editors, "OpenMono Nerd" (same face + Nerd Font
# icons, which starship needs) in terminals.
#
# There is no Homebrew cask yet (upstream README, v1.001), so this downloads
# the two release zips, verifies them against pinned checksums and copies the
# TTFs into ~/Library/Fonts/OpenMono. When a cask appears, delete this script
# and add the cask to the Brewfile.
#
# To upgrade: bump VERSION and both checksums (they are listed per asset at
# https://github.com/anomalyco/openmono/releases). chezmoi re-runs this script
# whenever its content changes.
set -euo pipefail

VERSION="1.001"
SHA_OpenMono="9432b508cb1e7a839262616e6967c58cdafcf18d1ef6dba46d11ac3695637477"
SHA_OpenMonoNerd="1ce41fc09ec180244ecc1c15d01da2b755fe49128c47964b8a23e7631dc0e667"

dest="$HOME/Library/Fonts/OpenMono"
if [ "$(cat "$dest/.version" 2>/dev/null)" = "$VERSION" ]; then
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

for family in OpenMono OpenMonoNerd; do
  zip="$tmp/$family.zip"
  echo "openmono: downloading $family $VERSION"
  curl -fsSL --retry 3 -o "$zip" \
    "https://github.com/anomalyco/openmono/releases/download/v$VERSION/$family-$VERSION.zip"
  want_var="SHA_$family"
  got="$(shasum -a 256 "$zip" | awk '{print $1}')"
  if [ "$got" != "${!want_var}" ]; then
    echo "openmono: checksum mismatch for $family (got $got) -- not installing" >&2
    exit 1
  fi
  unzip -q "$zip" -d "$tmp/$family"
done

# Replace wholesale so a style dropped upstream does not linger.
rm -rf "$dest"
mkdir -p "$dest"
find "$tmp/OpenMono" "$tmp/OpenMonoNerd" -name '*.ttf' -exec cp {} "$dest/" \;
count="$(find "$dest" -name '*.ttf' | wc -l | tr -d ' ')"
if [ "$count" -eq 0 ]; then
  echo "openmono: the zips contained no .ttf files -- layout changed upstream?" >&2
  exit 1
fi
echo "$VERSION" > "$dest/.version"
echo "openmono: installed $count font files into $dest"
