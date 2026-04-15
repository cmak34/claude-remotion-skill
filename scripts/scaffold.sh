#!/usr/bin/env bash
# scaffold.sh — copy template/ into a target directory for a new Remotion video project
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE_DIR="$SKILL_DIR/template"

usage() {
  cat <<EOF
Usage: bash scaffold.sh <target-dir> [--force]

Copies the Remotion template into <target-dir>. Refuses to overwrite a
non-empty directory unless --force is passed.

After scaffolding:
  cd <target-dir>
  npm install
  # drop assets into assets/, edit manifest.json
  npx remotion preview
EOF
}

if [[ $# -lt 1 || "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

TARGET="$1"
FORCE="${2:-}"

if [[ ! -d "$TEMPLATE_DIR" ]]; then
  echo "Error: template directory not found at $TEMPLATE_DIR" >&2
  exit 1
fi

if [[ -e "$TARGET" && -n "$(ls -A "$TARGET" 2>/dev/null)" && "$FORCE" != "--force" ]]; then
  echo "Error: $TARGET is non-empty. Pass --force to overwrite." >&2
  exit 1
fi

mkdir -p "$TARGET"
cp -R "$TEMPLATE_DIR/." "$TARGET/"

# Rename manifest.example.json → manifest.json if the target doesn't already have one
if [[ -f "$TARGET/manifest.example.json" && ! -f "$TARGET/manifest.json" ]]; then
  cp "$TARGET/manifest.example.json" "$TARGET/manifest.json"
fi

echo "Scaffolded Remotion project at: $TARGET"
echo ""
echo "Next steps:"
echo "  cd $TARGET"
echo "  npm install"
echo "  # drop assets into assets/{screenshots,recordings,audio}"
echo "  # edit manifest.json"
echo "  npx remotion preview"
