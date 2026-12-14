# atm10-server

[All the Mods 10](https://www.curseforge.com/minecraft/modpacks/all-the-mods-10)（Minecraft 1.21.1 / NeoForge）をソロで遊ぶためのローカルサーバー。すべて Docker 内で完結します。

- サーバー: [itzg/minecraft-server](https://github.com/itzg/docker-minecraft-server)（`AUTO_CURSEFORGE` で Modpack を自動取得）
- バックアップ: [itzg/mc-backup](https://github.com/itzg/docker-mc-backup)（RCON で save-off → tar.zst → 再開）
- 公開ポートは `127.0.0.1:25565` のみ。コンテナは UID 1000・全 capability 削除で動作

## 使い方

```sh
cp .env.example .env    # EULA / CF_API_KEY / MC_PLAYER / RCON_PASSWORD を設定
docker compose up -d
docker compose logs -f mc       # 初回は Modpack のダウンロードで数分かかる
```

クライアントは Prism Launcher などで同じバージョンの ATM10 を入れ、`localhost` に接続します。

| 操作 | コマンド |
|---|---|
| 停止 | `docker compose down` |
| コンソール | `docker attach atm10`（抜けるときは Ctrl-p Ctrl-q） |
| RCON | `docker exec -i atm10 rcon-cli` |
| 手動バックアップ | `docker exec atm10-backup backup now` |

## リポジトリに入れないもの

- `data/` — ワールドと MOD 本体（MOD は再配布不可のものが多いため、起動時に取得）
- `.env` — API キー・パスワード
- バックアップ — `BACKUP_DIR`（別ディスク推奨）

MOD の設定を変えたいときは `config/` に置きます（起動時に `/data/config` へコピー）。

## アップデート

`.env` の `ATM10_VERSION` を変えて `docker compose up -d`。その前にバックアップを取ってください。
