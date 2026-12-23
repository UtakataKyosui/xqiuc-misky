# Agent Skills

Claude Code と、`.agents/skills` を読むエージェント（Codex など）で使う外部スキルの一覧です。
実体は `.agents/skills/<name>`、`.claude/skills/<name>` はそこへの相対シンボリックリンクです。
`.agents/skills` には Laravel Rust 付属のスキルも入るので、フォルダごと消したり置き換えたりしないでください。

## 導入済み

| スキル | 取得元 / コミット | ライセンス | 使う場面 | 前提 |
|---|---|---|---|---|
| `design-taste-frontend` | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) `v2.6.0` (`7de35f0`) の軽量版 | MIT（同梱フォントは OFL） | 画面の新規デザイン、作り直し、レビュー | Node 22 以上。ブラウザー確認には Chrome / Edge / Chromium |
| `rust-best-practices` | [morganlinton/BeautifulRust](https://github.com/morganlinton/BeautifulRust) `3557764` | MIT | Rust を書く、直す | cargo、rustfmt、clippy |
| `rust-review` | 同上 | MIT | Rust のコードや差分のレビュー | 同上 |
| `beautiful-mermaid` | [intellectronica/agent-skills](https://github.com/intellectronica/agent-skills) `9b0e00a` | CC0-1.0 | Mermaid 図を SVG / PNG に書き出す | Bun か `npx tsx`、npm の `beautiful-mermaid`。PNG は `agent-browser` も必要（未導入） |
| `beautiful-article` | [ConardLi/garden-skills](https://github.com/ConardLi/garden-skills) `bd5d426` | MIT | 資料を 1 ファイルの HTML 記事にする | Node / npm、bash、perl。PDF 出力には Chrome 系ブラウザー |

コミットの完全な値は `skills-lock.json` にあります（taste-skill は下記）。
MIT の全文は `docs/third-party-licenses/`、taste-skill の分はスキル内の `LICENSE` と各 `OFL.txt` です。

## 優先順位

1. 依頼内容、プロジェクトの仕様、既存のデザイン。
2. フレームワークの書き方は Laravel Rust 付属のスキル（Inertia や Rust アプリの規約）。
   `rust-best-practices` と食い違うときも付属スキルに従います。
3. UI の見た目と構成は `design-taste-frontend`。

`beautiful-article` は記事専用で、アプリの画面には使いません。

## 注意

- `beautiful-mermaid` の `render.ts` は、ライブラリがないと**実行したフォルダーで** `npm install`（Bun なら `bun add`）します。
  リポジトリの `package.json` を変えないよう、作業用フォルダーで実行してください。
- `beautiful-article` は npm から `reacticle` の最新版を入れます。版は固定されません。
  記事の末尾にスキル名とリンクが入り、本文は中国語の指示で書かれています。雛形は Google Fonts を参照します。
- `design-taste-frontend` は `.taste-skill/` に画像やレポートを書き出します。コミットしないでください。
- `rust-best-practices` からは、CC BY-NC-ND 4.0 の書籍の要約である `effective-rust.md` と、その参照を外しています。
  `skills-lock.json` から復元や更新をすると戻るため、コミット前にもう一度外してください。

## 復元と更新

`skills` CLI には Node 22.20 以上が必要です。

```bash
export DISABLE_TELEMETRY=1

# taste-skill 以外を skills-lock.json のとおりに戻す
npx skills@1.12.2 install

# 更新: 差分を読んでから、新しいコミットを指定して入れ直す
npx skills@1.12.2 add ConardLi/garden-skills#<commit> --skill beautiful-article \
  -a claude-code -a universal -p -y --symlink
```

コミットを固定しているため、`skills update` では新しい版に進みません。

### taste-skill

`npx skills add` で入る完全版は約 122 MB で、Claude Code の Stop フックも付きます。
そのため公式の軽量版（約 2 MB、フックなし）を入れています。軽量版は `skills-lock.json` の対象外です。

```bash
# 取得した ZIP の SHA-256:
# 9b7262eb51a2d6c08e924ccf037743f3dc72870dd9405ddf4d73c56a29e67c02
tmp=$(mktemp -d)
curl -fL -o "$tmp/taste.zip" https://github.com/Leonxlnx/taste-skill/releases/download/v2.6.0/design-taste-frontend-2.6.0.zip
sha256sum "$tmp/taste.zip"
unzip -q "$tmp/taste.zip" -d "$tmp"
npx skills@1.12.2 add "$tmp/design-taste-frontend" --no-lockfile \
  -a claude-code -a universal -p -y --symlink
```

## 見送ったもの

「Beautiful⚪︎⚪︎系」は特定のスキル名ではないため、知名度、ライセンス、用途で選びました。Star 数は 2026-12-24 時点です。

| 候補 | Star | 理由 |
|---|---|---|
| [beautiful-ui](https://github.com/Kainiko943/beautiful-ui) | 15 | taste-skill と役割が重なる。参照先の `docs/` などがスキル本体に含まれない |
| [beautiful-html](https://github.com/cozybear-dev/beautiful-html) | 1 | 出力に Hunt & Hackett 社のロゴと配色が入る。ロゴは MIT の対象外 |
| [beautiful-html-templates](https://github.com/zarazhangrui/beautiful-html-templates) | 5,239 | スライド用テンプレート集で `SKILL.md` がない。約 100 MB |
| [beautiful-feishu-whiteboard](https://github.com/zarazhangrui/beautiful-feishu-whiteboard) | 820 | Feishu / Lark 専用 |
| [pretty-mermaid](https://github.com/imxv/Pretty-mermaid-skills) | 1,623 | `beautiful-mermaid` と同じライブラリを使う。`agent-browser` なしで PNG が必要になったら乗り換え候補 |
| `rust-port`（BeautifulRust） | 2,385 | 他言語からの移植用で、今は使わない |
| `taste-copywriting`（taste-skill） | 132,760 | 同じ文章ガイドが `design-taste-frontend` に入っている |
