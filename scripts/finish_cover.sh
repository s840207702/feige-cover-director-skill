#!/bin/zsh
# 封面定稿：换真实图标、可选局部减泛红、写实放大到 2 倍、重新贴清晰图标。
# 用法：finish_cover.sh --input <图> --out-dir <目录> --name <主题-比例> --icon <图标> --icon-box x0,y0,x1,y1 [--soften x,y,半径]
# 只输出 2 倍高清图：<目录>/<主题-比例>.png，例如 我的产品-4x3.png；不建子目录。
# 放大程序：SR_BIN 指定 realesrgan-ncnn-vulkan，默认从 PATH 查找；模型目录：SR_MODELS，默认 <SKILL_DIR>/models。
set -eu
SKILL_DIR="${0:A:h:h}"
SR_BIN="${SR_BIN:-$(command -v realesrgan-ncnn-vulkan || true)}"
SR_MODELS="${SR_MODELS:-$SKILL_DIR/models}"
input=""; out=""; name=""; icon=""; box=""; soften=""
while (( $# )); do
  case "$1" in
    --input) input="$2"; shift 2;;
    --out-dir) out="$2"; shift 2;;
    --name) name="$2"; shift 2;;
    --icon) icon="$2"; shift 2;;
    --icon-box) box="$2"; shift 2;;
    --soften) soften="$2"; shift 2;;
    *) echo "未知参数：$1" >&2; exit 2;;
  esac
done
[[ -f "$input" && -n "$out" && -n "$name" ]] || { echo "缺少参数，或输入文件不存在" >&2; exit 2; }
[[ -z "$icon" || ( -f "$icon" && -n "$box" ) ]] || { echo "图标文件不存在，或缺少 --icon-box" >&2; exit 2; }
[[ -n "$icon" || -z "$soften" ]] || { echo "--soften 目前必须和 --icon 一起用" >&2; exit 2; }
[[ -n "$SR_BIN" && -x "$SR_BIN" ]] || { echo "找不到放大程序 realesrgan-ncnn-vulkan：放进 PATH，或用 SR_BIN 环境变量指定（见 README）" >&2; exit 2; }
[[ -f "$SR_MODELS/realesrgan-x4plus.bin" ]] || { echo "找不到模型：$SR_MODELS/realesrgan-x4plus.bin（放进 models/，或用 SR_MODELS 指定，见 README）" >&2; exit 2; }
mkdir -p "$out"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
swiftc -O "$SKILL_DIR/scripts/cover_finish.swift" -o "$tmp/finish" 2>/dev/null
W=$(sips -g pixelWidth "$input" | awk '/pixelWidth/{print $2}')
H=$(sips -g pixelHeight "$input" | awk '/pixelHeight/{print $2}')
native="$tmp/native.png"; hires="$out/$name.png"
if [[ -e "$hires" ]]; then echo "目标文件已存在，换个 --name：$hires" >&2; exit 2; fi
if [[ -z "$icon" ]]; then cp "$input" "$native"; elif [[ -n "$soften" ]]; then "$tmp/finish" patch "$input" "$icon" "$box" "$native" "$soften"; else "$tmp/finish" patch "$input" "$icon" "$box" "$native"; fi
"$SR_BIN" -i "$native" -o "$tmp/up4.png" -m "$SR_MODELS" -n realesrgan-x4plus -s 4 >/dev/null 2>&1
if [[ -z "$icon" ]]; then sips -s format png --resampleWidth $((W * 2)) "$tmp/up4.png" --out "$hires" >/dev/null; else "$tmp/finish" resize "$tmp/up4.png" "$icon" "$W" "$box" "$hires"; fi
echo "$hires"
