#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
IMG1="$ROOT_DIR/assets/images/culture_intro_1.jpg"
IMG2="$ROOT_DIR/assets/images/culture_intro_2.jpg"
IMG3="$ROOT_DIR/assets/images/culture_intro_3.jpg"
OUT_DIR="$ROOT_DIR/assets/videos"
OUT_FILE="$OUT_DIR/cultural_intro.mp4"

for f in "$IMG1" "$IMG2" "$IMG3"; do
  if [[ ! -f "$f" ]]; then
    echo "Missing required image: $f"
    exit 1
  fi
done

mkdir -p "$OUT_DIR"

ffmpeg -y \
  -loop 1 -t 2.6 -i "$IMG1" \
  -loop 1 -t 2.6 -i "$IMG2" \
  -loop 1 -t 2.6 -i "$IMG3" \
  -filter_complex "\
[0:v]scale=1280:720:force_original_aspect_ratio=increase,crop=1280:720,format=yuv420p,setsar=1[v0];\
[1:v]scale=1280:720:force_original_aspect_ratio=increase,crop=1280:720,format=yuv420p,setsar=1[v1];\
[2:v]scale=1280:720:force_original_aspect_ratio=increase,crop=1280:720,format=yuv420p,setsar=1[v2];\
[v0][v1]xfade=transition=fade:duration=0.7:offset=1.9[x1];\
[x1][v2]xfade=transition=fade:duration=0.7:offset=3.8,format=yuv420p[v]" \
  -map "[v]" \
  -r 30 \
  -movflags +faststart \
  "$OUT_FILE"

echo "Video generated: $OUT_FILE"
