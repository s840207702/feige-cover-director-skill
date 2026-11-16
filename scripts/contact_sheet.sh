#!/bin/zsh
# 拼总览图。用法：contact_sheet.sh <输出.jpg> <每行列数> <图片...>
set -u
if (( $# < 3 )); then
  echo "用法：contact_sheet.sh <输出.jpg> <每行列数> <图片...>" >&2
  exit 2
fi
OUT="$1"; COLS="$2"; shift 2
W=420; H=560; GAP=16
inputs=(); scales=""; pads=""; layout=""; i=0
for f in "$@"; do
  inputs+=(-i "$f")
  scales+="[${i}:v]scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2:black[s${i}];"
  pads+="[s$i]"
  x=$(( (i % COLS) * (W + GAP) )); y=$(( (i / COLS) * (H + GAP) ))
  layout+="${x}_${y}|"
  i=$((i+1))
done
ffmpeg -v error -y "${inputs[@]}" -filter_complex "${scales}${pads}xstack=inputs=${i}:layout=${layout%|}:fill=black" -frames:v 1 "$OUT"
echo "$OUT"
