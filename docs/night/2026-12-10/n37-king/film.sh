#!/usr/bin/env bash
# n37 king: one filmed take of the King's fight (dev entry project/dev/n37_king/king_film.gd).
#   film.sh <name> <ticks> [--movie] [--cam=king|mid|off] [--ppm=32] [--stills=a,b,c-d] [--seed=1] [--phase=N] [--bot="--bot-human --bot-style=duel"] [-- extra game flags]
# Writes build/n37/<name>/{probe.json,t*.png,take.mp4,film.log}. The raw .avi is deleted after encoding.
set -u
ROOT="C:/Users/kazda/kiro/gtai-wt/n37-king"
GODOT="${GODOT_BIN:-C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe}"
name="$1"; ticks="$2"; shift 2
movie=0; cam=king; ppm=32; stills=""; seed=1; phase=1; bot="--bot-human --bot-style=duel"; extra=()
while [ $# -gt 0 ]; do
  case "$1" in
    --movie) movie=1;; --cam=*) cam="${1#*=}";; --ppm=*) ppm="${1#*=}";; --stills=*) stills="${1#*=}";;
    --seed=*) seed="${1#*=}";; --phase=*) phase="${1#*=}";; --bot=*) bot="${1#*=}";;
    --) shift; extra=("$@"); break;; *) echo "film.sh: bad argument $1"; exit 2;;
  esac; shift
done
out="$ROOT/build/n37/$name"; mkdir -p "$out"
source C:/Users/kazda/kiro/gtai-cap/gov/env.sh
mv=(); [ $movie = 1 ] && mv=(--write-movie "$out/take.avi")
head=(--headless); [ $movie = 1 ] || [ -n "$stills" ] && head=(--rendering-driver d3d12 --position 0,1440 --resolution 1280x800)
KING_OUT="$out" KING_STILLS="$stills" KING_CAM="$cam" timeout 1500 "$GODOT" "${head[@]}" --path "${KING_TREE:-$ROOT}/project" \
  -s res://dev/n37_king/king_film.gd "${mv[@]}" --fixed-fps 60 --quit-after "$ticks" -- \
  --boss=king --bot=boss $bot --rigs --clean --silent --seed="$seed" --phase="$phase" --ppm="$ppm" \
  --boss-brain=on --duel-kit=on --stance=on "${extra[@]}" > "$out/film.log" 2>&1
code=$?
if [ $movie = 1 ] && [ -f "$out/take.avi" ]; then
  [ -n "${KING_WAV:-}" ] && /c/ffmpeg/bin/ffmpeg -y -loglevel error -i "$out/take.avi" -vn -ac 1 -ar 8000 "$out/take.wav"
  /c/ffmpeg/bin/ffmpeg -y -loglevel error -i "$out/take.avi" -an -c:v libx264 -pix_fmt yuv420p -crf 24 "$out/take.mp4" && rm -f "$out/take.avi"
fi
grep -c "SCRIPT ERROR" "$out/film.log" | sed 's/^/script errors: /'
echo "film $name: exit $code, $(ls "$out" | wc -l) files in $out"
