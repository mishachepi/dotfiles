#!/bin/bash
# Blur rectangles in an image (hide a label, a name, a caption).
# Usage: blur_regions.sh in.jpg out.jpg "x1 y1 x2 y2" ["x1 y1 x2 y2" ...]   (pixels of the source image)
# Output is scaled to width <= 900. Find coordinates on an xstack contact sheet, then check the result visually.
set -euo pipefail
src=$1; out=$2; shift 2; f="[0]null[s0]"; i=0
for b in "$@"; do
  read -r x1 y1 x2 y2 <<<"$b"
  f="$f;[s$i]split[m$i][c$i];[c$i]crop=$((x2-x1)):$((y2-y1)):$x1:$y1,gblur=sigma=45[b$i];[m$i][b$i]overlay=$x1:$y1[s$((i+1))]"
  i=$((i+1))
done
ffmpeg -loglevel error -y -i "$src" -filter_complex "$f;[s$i]scale='min(900,iw)':-2" -frames:v 1 -update 1 -q:v 3 "$out"
