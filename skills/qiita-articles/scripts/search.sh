#!/usr/bin/env bash
set -euo pipefail

docs="$(cd "$(dirname "$0")/../../../docs" && pwd)"

if [ "${1:-}" = "--list" ]; then
  for f in "$docs"/[0-9]*_*.md; do
    b=$(basename "$f" .md)
    printf '%s\t%s\n' "${b%%_*}" "$(sed -n 's/^title: //p' "$f" | head -1)"
  done
  exit 0
fi

if [ "${1:-}" = "--tags" ]; then
  sed -n 's/^tags: //p' "$docs"/[0-9]*_*.md | tr ' ' '\n' | awk 'NF{c[tolower($0)]++} END{for(k in c) print c[k]"\t"k}' | sort -rn
  exit 0
fi

tag_only=0
if [ "${1:-}" = "--tag" ]; then tag_only=1; shift; fi

[ $# -gt 0 ] || { echo "usage: search.sh [--tag] <keyword>... | --list | --tags" >&2; exit 1; }

args=()
for k in "$@"; do args+=(-e "$k"); done

for f in "$docs"/[0-9]*_*.md; do
  if [ $tag_only = 1 ]; then
    n=$(sed -n 's/^tags: //p' "$f" | grep -ciF "${args[@]}" || true)
  else
    n=$(grep -ciF "${args[@]}" "$f" || true)
  fi
  [ "$n" -gt 0 ] || continue
  b=$(basename "$f" .md)
  printf '%s\t%s\t%s\t%s\thttps://qiita.com/nakamasato/items/%s\n' "$n" "${b%%_*}" \
    "$(sed -n 's/^title: //p' "$f" | head -1)" "$(sed -n 's/^tags: //p' "$f" | head -1)" "${b#*_}"
done | sort -rn | head -10
