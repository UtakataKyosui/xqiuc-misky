# 開発環境

## Nix を使う場合

[Nix](https://nixos.org/download/) の flakes を有効にして、リポジトリの直下で実行します。

```sh
nix develop        # direnv を使う場合は、初回だけ direnv allow
pg-start           # 開発用の PostgreSQL を起動（データは .postgres/）
```

続けて [README のセットアップ](../README.md#セットアップ) を実行します。`pg-stop` で PostgreSQL を停止します。

| 入るもの | バージョンの決め方 |
| --- | --- |
| Rust（rustfmt、clippy、rust-src、rust-analyzer） | `rust-toolchain.toml` |
| AEL | `nix/ael.nix`（0.3.0、公式リリースのバイナリ） |
| OpenSpec | `nix/openspec/`（2.4.2、npm の公開版） |
| Node.js 24、PostgreSQL 16、protoc、buf、CMake | `flake.lock` |

- 対応環境は x86_64-linux、aarch64-linux、aarch64-darwin です。Intel Mac は、nixpkgs 26.11 でサポートが終了したため対象外です。
- `pg-start` の PostgreSQL は 127.0.0.1:5432 だけで待ち受け、パスワードなしで接続できます。開発専用です。
- `nix fmt` で Nix ファイルを整形し、`nix flake update` で `flake.lock` を更新します。

## Nix を使わない場合

1. [README の必要環境](../README.md#必要環境) にある Rust、Node.js、PostgreSQL を用意します。
2. AEL を入れます。

   ```sh
   brew install 0xff-ai/tap/ael     # または curl -fsSL https://ael.sh | sh
   ael --version                    # 0.3.0 を確認
   ```

3. OpenSpec は `npx -y @fission-ai/openspec@2.4.2 <コマンド>` で実行できます。常用する場合は `npm install -g @fission-ai/openspec@2.4.2` で入れます。
4. Protocol Buffers を扱うときは、[protoc](https://protobuf.dev/installation/) と [buf](https://buf.build/docs/cli/installation/) も入れます。

OpenSpec は利用状況を送信します。止めるには `OPENSPEC_TELEMETRY=0` を設定します（Nix の環境では設定済み）。

## OpenSpec と AEL の使い分け

| | OpenSpec | AEL |
| --- | --- | --- |
| 決めること | 何を、なぜ変えるか | コードが守る構造と契約 |
| 使う時期 | 実装の前 | 実装中とコミット前 |
| 置き場所 | `openspec/` | `.ael/` |
| 検査 | `openspec validate` が文書の形式を確認 | `ael check` が契約とコードのずれを検出 |

1. `/openspec-propose "作りたいもの"` で変更案を作り、内容を確認します。
2. `/openspec-apply-change` で実装します。コンポーネントの境界や公開する操作が変わる場合は、`.ael/` も更新します。
3. `/openspec-archive-change` で変更を完了し、`openspec/specs/` に反映します。

`ael check` はテストを実行しません。動作は `npm run check:all` で確認します。

## 日常のコマンド

| コマンド | 内容 |
| --- | --- |
| `npm run check:all` | Lint、フォーマット、型検査、Rust のテスト |
| `openspec list` | 進行中の変更の一覧 |
| `openspec validate --all` | 変更と仕様の形式を検査 |
| `ael contract <file>` | 編集前に、そのファイルの契約を表示 |
| `ael check --strict` | 契約とコードのずれを検査 |
| `ael map` | システム全体の構造を表示 |
| `ael serve` | ブラウザーで構造と契約を閲覧 |

### `.ael/` を変更したとき

コミット済みの `.ael/` を編集すると、`ael check` は終了コード 3 で止まります。人が差分を確認してから、次のように受け入れます。

```sh
git diff HEAD -- .ael/
ael pin                                   # シグネチャや検証テストを変えた場合。差分も確認する
ael check --strict --allow-spec-edit
```

## Hook

- **Claude Code**: `.claude/settings.json` に設定済みです。セッション開始時、ファイル編集後、応答終了時に AEL が動きます。`ael` がない環境では終了コード 127 のエラーが表示されますが、作業は続けられます。
- **Git の pre-commit**: `.git/hooks` は共有されないため、必要な人が `ael hook install git-pre-commit` を実行します。`.ael/` の変更を確認済みでコミットするときは、`git -c ael.allowSpecEdit=true commit` を使います。
