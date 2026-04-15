#!/usr/bin/env bash
# measure-audio.sh — report duration (seconds + frames) for audio files in a directory
set -euo pipefail

FPS="${FPS:-30}"

usage() {
  cat <<EOF
Usage: bash measure-audio.sh <dir> [--json]
       FPS=60 bash measure-audio.sh <dir>

Walks <dir> recursively for *.mp3 and *.wav, runs ffprobe on each, and
prints {file, seconds, frames@FPS} as a table (default) or JSON (--json).

FPS defaults to 30. Override via FPS env var.
EOF
}

if [[ $# -lt 1 || "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

DIR="$1"
FORMAT="${2:-table}"

if ! command -v ffprobe >/dev/null 2>&1; then
  echo "Error: ffprobe not found. Install ffmpeg: brew install ffmpeg" >&2
  exit 1
fi

if [[ ! -d "$DIR" ]]; then
  echo "Error: $DIR is not a directory" >&2
  exit 1
fi

files=()
while IFS= read -r -d '' f; do
  files+=("$f")
done < <(find "$DIR" \( -name "*.mp3" -o -name "*.wav" \) -type f -print0 | sort -z)

if [[ ${#files[@]} -eq 0 ]]; then
  if [[ "$FORMAT" == "--json" ]]; then
    echo "[]"
  else
    echo "No audio files found in $DIR" >&2
  fi
  exit 0
fi

if [[ "$FORMAT" == "--json" ]]; then
  echo "["
  first=1
  for f in "${files[@]}"; do
    dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
    frames=$(awk -v d="$dur" -v fps="$FPS" 'BEGIN { printf "%d", d * fps }')
    [[ $first -eq 0 ]] && echo ","
    first=0
    printf '  {"file": "%s", "seconds": %s, "frames": %s}' "$f" "$dur" "$frames"
  done
  echo ""
  echo "]"
else
  printf "%-60s %10s %10s\n" "FILE" "SECONDS" "FRAMES@${FPS}"
  printf "%-60s %10s %10s\n" "----" "-------" "------"
  for f in "${files[@]}"; do
    dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
    frames=$(awk -v d="$dur" -v fps="$FPS" 'BEGIN { printf "%d", d * fps }')
    printf "%-60s %10.3f %10d\n" "${f#$DIR/}" "$dur" "$frames"
  done
fi
