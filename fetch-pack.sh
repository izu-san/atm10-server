#!/usr/bin/env bash
# ATM10 公式サーバーパックを ./packs に取得し、.env の ATM10_VERSION / NEOFORGE_VERSION を更新する
# 使い方: ./fetch-pack.sh [バージョン]   （省略時は最新）
set -euo pipefail
cd "$(dirname "$0")"
PROJECT_ID=925200   # All the Mods 10

KEY=$(sed -nE "s/^CF_API_KEY='?([^']*)'?\s*$/\1/p" .env)
[ -n "$KEY" ] || { echo ".env に CF_API_KEY がありません" >&2; exit 1; }
api() { curl -fsS -H "x-api-key: $KEY" "https://api.curseforge.com/v1/$1"; }

WANT=${1:-}
read -r VER SERVER_ID < <(api "mods/$PROJECT_ID/files?pageSize=50" | python3 -c '
import json, re, sys
want = sys.argv[1]
for f in json.load(sys.stdin)["data"]:            # 新しい順
    m = re.search(r"-(\d+(?:\.\d+)+)\.zip$", f["fileName"])
    if not m or not f.get("serverPackFileId") or f["releaseType"] != 1:
        continue
    if not want or m.group(1) == want:
        print(m.group(1), f["serverPackFileId"]); break
else:
    sys.exit("指定のバージョンが見つかりません: " + want)
' "$WANT")

ZIP="packs/ServerFiles-$VER.zip"
mkdir -p packs
if [ ! -f "$ZIP" ]; then
  URL=$(api "mods/$PROJECT_ID/files/$SERVER_ID" | python3 -c 'import json,sys;print(json.load(sys.stdin)["data"]["downloadUrl"])')
  echo "ダウンロード: $URL"
  curl -fSL -o "$ZIP.part" "$URL" && mv "$ZIP.part" "$ZIP"
fi

NEO=$(unzip -p "$ZIP" startserver.sh | sed -nE 's/^NEOFORGE_VERSION=([0-9.]+).*/\1/p')
[ -n "$NEO" ] || { echo "NeoForge のバージョンを読み取れません" >&2; exit 1; }

for kv in "ATM10_VERSION=$VER" "NEOFORGE_VERSION=$NEO"; do
  k=${kv%%=*}
  if grep -q "^$k=" .env; then sed -i "s/^$k=.*/$kv/" .env; else echo "$kv" >> .env; fi
done
echo "ATM10 $VER (NeoForge $NEO) → $ZIP"
echo "反映: docker compose up -d"
