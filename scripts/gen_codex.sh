#!/bin/zsh
# 用 Codex 内置 image_gen 按提示词批量出图。
# 用法：gen_codex.sh <本轮目录> <提示词目录> <参考图1> [参考图2 ...]
# 每个 .txt 生成一张，保存为 <本轮目录>/<提示词名>-vN.png；日志在 raw/。
set -u
if (( $# < 3 )); then
  echo "用法：gen_codex.sh <本轮目录> <提示词目录> <参考图1> [参考图2 ...]" >&2
  exit 2
fi
OUT="${1:A}"; PROMPTS="${2:A}"; shift 2
REFS=("${@:A}")
for r in "${REFS[@]}"; do [[ -f "$r" ]] || { echo "找不到参考图：$r" >&2; exit 2; }; done
mkdir -p "$OUT/raw"
ARGS=(); for r in "${REFS[@]}"; do ARGS+=(--image "$r"); done

run_one() {
  local f="$1" n="${1:t:r}" p t d g i=0
  p="$(cat "$f")

Use the built-in image_gen tool exactly once with all attached images as references. Do not run shell commands, write scripts or edit files. Reply only with done after the image is generated."
  codex exec "$p" "${ARGS[@]}" --skip-git-repo-check --json -s read-only -C "$OUT" < /dev/null > "$OUT/raw/$n.jsonl" 2> "$OUT/raw/$n.err"
  t=$(grep -m1 -o '"thread_id":"[^"]*"' "$OUT/raw/$n.jsonl" | cut -d'"' -f4)
  d="$HOME/.codex/generated_images/$t"
  for g in "$d"/*.png(N); do i=$((i+1)); cp "$g" "$OUT/$n-v$i.png"; done
  echo "$n 张数=$i"
}

files=("$PROMPTS"/*.txt(N))
(( ${#files} )) || { echo "提示词目录里没有 .txt：$PROMPTS" >&2; exit 2; }
for f in "${files[@]}"; do
  run_one "$f" &
  sleep 5   # 错开启动，避免多个 Codex 同时安装系统组件时互相冲突
done
wait
echo "完成：$OUT"
