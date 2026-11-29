#!/bin/bash
# docs/ の年別記事数とタグ分布を README.md の stats マーカー間に書き込む
set -euo pipefail
cd "$(dirname "$0")"

tmp=$(mktemp)
{
  echo "### 年別の記事数"
  echo
  echo "| 年 | 記事数 |"
  echo "| --- | ---: |"
  ls docs | grep -E '^[0-9]{8}_' | cut -c1-4 | sort | uniq -c | awk '{print "| "$2" | "$1" |"}'
  echo
  echo "### タグ分布 (上位 20)"
  echo
  echo "| タグ | 記事数 |"
  echo "| --- | ---: |"
  # タグは大文字小文字を区別せず集計する
  sed -n 's/^tags: //p' docs/[0-9]*_*.md | tr ' ' '\n' | awk 'NF{c[tolower($0)]++} END{for(k in c) print c[k]"\t"k}' \
    | sort -t$'\t' -k1,1nr -k2,2 | head -20 | awk -F'\t' '{print "| "$2" | "$1" |"}'
} > "$tmp"

awk -v f="$tmp" '
  /<!-- stats:end -->/ {skip=0}
  !skip {print}
  /<!-- stats:start -->/ {skip=1; while ((getline l < f) > 0) print l}
' README.md > README.md.new
mv README.md.new README.md
rm "$tmp"
