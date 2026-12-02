#!/bin/sh
# Build this branch and install it over the Homebrew yabai (Apple Silicon, macOS 27).
# Run it from a real terminal: it asks for sudo to rewrite the --load-sa sudoers entry.
# Afterwards remove and re-add yabai in Accessibility (the ad-hoc signature changes),
# then run `yabai --restart-service`.
set -eu
cd "$(dirname "$0")/.."

yabai_link="$(command -v yabai)"
cellar_bin="$(dirname "$(readlink -f "$yabai_link")")"

make install
lipo -thin arm64 bin/yabai -output bin/yabai-arm64
codesign -fs - -i com.asmvik.yabai bin/yabai-arm64

backup="$cellar_bin/yabai.bak-$(date +%Y%m%d-%H%M%S)"
cp "$cellar_bin/yabai" "$backup"
cp bin/yabai-arm64 "$cellar_bin/yabai"

sha="$(shasum -a 256 "$cellar_bin/yabai" | cut -d ' ' -f 1)"
echo "$(whoami) ALL=(root) NOPASSWD: sha256:$sha $yabai_link --load-sa" | sudo tee /private/etc/sudoers.d/yabai > /dev/null
sudo visudo -cf /private/etc/sudoers.d/yabai

echo "Installed $(git rev-parse --short HEAD) (sha256 $(echo "$sha" | cut -c1-16)...). Previous binary: $backup"
echo "Next: remove and re-add yabai in System Settings > Privacy & Security > Accessibility, then: yabai --restart-service"
