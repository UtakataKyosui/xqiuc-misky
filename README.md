# xqiuc-misky
MisskeyのActivity Pubの改良版、XQの自前実装をしてみる

[Laravel for Rust](https://laravel.com/rust/docs) の公式スターター（[laravel/rust](https://github.com/laravel/rust) v0.5.0）をもとに、Inertia + React + TypeScript + Tailwind CSS で構成しています。XQの機能はまだ実装していません。

## 必要環境

- Rust 1.99以上（`rust-toolchain.toml` で1.99.1に固定。rustupを使っていれば自動で導入されます）
- Node.js 22.18以上の22系、24.11以上の24系、または26以上
- PostgreSQL（既定の接続先は `postgres://postgres@127.0.0.1/laravel`。`.env` の `DATABASE_URL` で変更できます）
- 任意: [Laravel CLI](https://laravel.com/rust/docs/installation)。`cargo run -- <command>` の代わりに `laravel <command>` を使えます

## セットアップ

```sh
npm ci
cp .env.example .env
cargo run -- key:generate
cargo run -- migrate --force   # データベースがなければ作成して、マイグレーションを実行
```

## 開発コマンド

| コマンド | 内容 |
| --- | --- |
| `npm run dev` | サーバー、キューワーカー、Viteをまとめて起動（http://127.0.0.1:8000 ） |
| `npm run build` | フロントエンドの本番ビルド |
| `cargo run -- list` | アプリのコマンド一覧 |
| `cargo run -- route:list` | ルート一覧 |

## チェック

| コマンド | 内容 |
| --- | --- |
| `npm run check:all` | 下記のチェックをすべて実行 |
| `npm run types:check` | TypeScriptの型検査 |
| `npm run check` | フロントエンドのlintとフォーマット確認（`check:fix` で自動修正） |
| `npm run rust:check` | 下の3つを順に実行 |
| `npm run rust:fmt` | `cargo fmt --check` |
| `npm run rust:lint` | `cargo clippy --all-targets -- -D warnings` |
| `npm run rust:test` | `cargo test`（PostgreSQLの起動が必要） |

## ドキュメント

- [開発環境（Nix、OpenSpec、AEL）](docs/development.md)
- [導入済みのAgent Skill](docs/skills.md)
- [TLA+による形式検証](verification/README.md)

## ライセンス

[MIT License](LICENSE)。スターター由来のコードには [Laravelのライセンス表記](LICENSE-laravel.md) が適用されます。
