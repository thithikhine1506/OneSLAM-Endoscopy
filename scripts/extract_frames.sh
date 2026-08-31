#!/usr/bin/env bash
# Extract OneSLAM input frames from a source video.
#
#   ./extract_frames.sh watermelon.mp4 /path/to/data/watermelon
#
# Writes 8-digit zero-padded PNGs to <outdir>/images/ and a placeholder
# poses_gt.txt. Copy the matching calibration.json in separately.

set -euo pipefail

SRC="${1:?usage: extract_frames.sh <video> <outdir> [fps]}"
OUT="${2:?usage: extract_frames.sh <video> <outdir> [fps]}"
FPS="${3:-30}"

mkdir -p "$OUT/images"

ffmpeg -i "$SRC" -vf "fps=$FPS" -start_number 0 "$OUT/images/%08d.png"

N=$(find "$OUT/images" -name '*.png' | wc -l)
echo "extracted $N frames at ${FPS}fps"

# OneSLAM's loader requires poses_gt.txt. There is no ground truth for this
# sequence, so identity poses are written. Any ATE/RPE computed against this
# file is meaningless.
{
  echo "# frame_index tx ty tz qx qy qz qw"
  for ((i = 0; i < N; i++)); do
    echo "$i 0 0 0 0 0 0 1"
  done
} > "$OUT/poses_gt.txt"

echo "wrote placeholder poses_gt.txt ($N identity poses)"
