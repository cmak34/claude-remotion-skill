#!/usr/bin/env bash
# cleanup.sh — delete rendered video outputs (prefix-scoped glob)
set -euo pipefail

OUTPUT_DIR="./output"
OLDER_THAN_DAYS=""
DRY_RUN=0

usage() {
  cat <<EOF
Usage: bash cleanup.sh [--dry-run] [--older-than-days N] [--output-dir PATH]

Deletes files matching "video_*.mp4" in the output directory.
Only files with the video_ prefix are touched — other files are safe.

Options:
  --dry-run              Preview without deleting
  --older-than-days N    Only delete files older than N days
  --output-dir PATH      Override output directory (default: ./output)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --older-than-days) OLDER_THAN_DAYS="$2"; shift 2 ;;
    --output-dir) OUTPUT_DIR="$2"; shift 2 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ ! -d "$OUTPUT_DIR" ]]; then
  echo "Output directory $OUTPUT_DIR does not exist. Nothing to clean."
  exit 0
fi

find_args=("$OUTPUT_DIR" -maxdepth 1 -type f -name "video_*.mp4")
if [[ -n "$OLDER_THAN_DAYS" ]]; then
  find_args+=(-mtime "+$OLDER_THAN_DAYS")
fi

matches=()
while IFS= read -r -d '' f; do
  matches+=("$f")
done < <(find "${find_args[@]}" -print0)

if [[ ${#matches[@]} -eq 0 ]]; then
  echo "No matching files in $OUTPUT_DIR"
  exit 0
fi

for f in "${matches[@]}"; do
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "Would delete: $f"
  else
    rm -v "$f"
  fi
done

if [[ $DRY_RUN -eq 1 ]]; then
  echo ""
  echo "Dry run — no files deleted. Run without --dry-run to delete."
fi
