# verification

TLA+ による形式検証用のツールを、アプリ本体から独立したパッケージとして置いています。

| ツール | 用途 |
|---|---|
| [`tla`(tla-ts)](https://github.com/aidenybai/tla-ts) 0.0.24 | TypeScript のロジックや `.tla` 仕様を、有限の範囲で全状態探索する |
| [`@0no-co/react-tla`](https://github.com/kitten/react-tla) 0.0.1 | React の挙動(ストア購読、Suspense など)の検証済みモデルを調べ、実行する |

## 使い方

```sh
cd verification
npm ci
npm run verify                            # 動作確認
npx tla ../path/to/logic.ts               # TypeScript を検証
npx tla specs/Delivery.tla                # TLA+ 仕様を検証(同じ場所に .cfg が必要)
npx react-tla explain useSyncExternalStore --walk
```

検証専用のモデルは `名前.tla.ts` とします。

## 注意

- Rust のコードは直接検証できません。配送・再送・重複排除などの設計を `.tla` か `.tla.ts` でモデル化して確かめます。実装がモデルどおりかは、Rust のテストで別に確認します。
- 検証は、モデルで設定した範囲の中でだけ成り立ちます。
- どちらも 0.0.x のため、バージョンを固定しています。
- react-tla は TypeScript 6 と React 19.3.1 を要求するため、アプリ本体の依存とは分けています。
- react-tla が使う jsdom 26 経由の parse5 に、DoS の脆弱性(GHSA-wp8c-jm64-5g84)が報告されています。修正版はまだありません。開発専用とし、信頼できない HTML を入力しないでください。
