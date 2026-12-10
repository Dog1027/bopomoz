#!/usr/bin/env bash
# 從字詞來源整理出所有存在的讀音，寫進 lua/zhuyin_valid.lua，讓注音槽擋掉不存在的讀音。
# 換了字詞檔、或改了 bopomoz.schema.yaml 的按鍵轉換規則後，重新執行一次，再重新部署。
set -euo pipefail

RIME_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cd "$RIME_DIR"
rime_deployer --compile bopomoz.schema.yaml . /nonexistent "$TMP" >/dev/null 2>&1
PRISM="$TMP/bopomoz.prism.txt"
[ -s "$PRISM" ] || { echo "整理失敗：請確認 bopomoz.dict.yaml 和 dicts/ 裡的檔案" >&2; exit 1; }

OUT="$RIME_DIR/lua/zhuyin_valid.lua"
{
  echo "return {"
  cut -f1 "$PRISM" | grep -v "^$" | sort -u | sed 's/\\/\\\\/g; s/"/\\"/g; s/.*/  "&",/'
  echo "}"
} > "$OUT"
echo "已產生 $OUT"
