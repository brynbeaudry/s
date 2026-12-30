#!/usr/bin/env bash
# install.sh — add a line to your zsh startup file that sources s.zsh from this folder.
# Usage:  ./install.sh [rc_file]   (default: ${ZDOTDIR:-$HOME}/.zshrc)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
RC="${1:-${ZDOTDIR:-$HOME}/.zshrc}"
SRC="$HERE/s.zsh"

if [[ -f "$RC" ]] && grep -Eq "^[[:space:]]*(source|\.)[[:space:]].*/s\.zsh" "$RC"; then
  echo "✓ $RC already sources s.zsh"
else
  printf '\nsource "%s"\n' "$SRC" >> "$RC"
  echo "✓ added to $RC: source \"$SRC\""
fi

if command -v zsh >/dev/null 2>&1; then
  echo "✓ found: zsh"
else
  echo "⚠ missing: zsh — s is a zsh function and needs zsh as your shell"
fi
if grep -Eq "^[[:space:]]*(source|\.)[[:space:]].*/r\.zsh" "$RC"; then
  echo "✓ found: r (s draws its list with r's menu)"
else
  echo "⚠ missing: r — s draws its list with r's menu. Install https://github.com/brynbeaudry/r"
fi

echo "Open a new shell, or run: source \"$SRC\""
