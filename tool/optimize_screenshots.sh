#!/usr/bin/env bash
# Converts the PNGs written by example/test/screenshots into the WebP files
# used by the README and pub.dev, and assembles the animated demo.
#
# Needs cwebp, img2webp and ffmpeg (brew install webp ffmpeg).
set -euo pipefail
shopt -s nullglob

root="$(cd "$(dirname "$0")/.." && pwd)"
shots="$root/screenshots"
frames="$root/example/build/demo_frames"

for png in "$shots"/*.png; do
  # Pub.dev and GitHub scale them down anyway: 1600px wide is plenty.
  cwebp -quiet -q 82 -resize 1600 0 "$png" -o "${png%.png}.webp"
  rm "$png"
done

if [ -d "$frames" ]; then
  scaled="$(mktemp -d)"
  ffmpeg -loglevel error -y -i "$frames/%04d.png" \
    -vf "scale=960:-1:flags=lanczos" "$scaled/%04d.png"
  img2webp -loop 0 -lossy -q 70 -m 6 -d 33 "$scaled"/*.png \
    -o "$shots/demo.webp" >/dev/null
  rm -rf "$scaled"
fi

ls -lh "$shots"
