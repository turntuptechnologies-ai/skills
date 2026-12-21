---
name: scaffold-react-app
description: React のフロントエンド/SPA Web アプリを新規に作るとき。「React アプリを作る」「Vite でフロントを立ち上げ」等で使う。Vite + React + TypeScript + Tailwind v4 + Vitest の構成で雛形を用意する（API 連携なら TanStack Query）。土台は new-project-init を先に使う。
---

# React Web アプリ scaffold（Vite + React + TS + Tailwind）

Vite ベースの React 19 + TypeScript SPA を雛形生成する。

## stack

- パッケージマネージャ: **pnpm**（Node 22+）
- ビルド: **Vite** + `@vitejs/plugin-react`
- UI: **React 19** + **react-router-dom**
- スタイル: **Tailwind CSS v4**（`@tailwindcss/vite`）
- テスト: **Vitest** + **@testing-library/react** + `jsdom`
- lint/format: **Biome**（既定）/ 型: `tsc -b`
- 任意: **TanStack Query**（API データ取得）, **Recharts**（グラフ）, SSE は `EventSource`

## 手順

1. **初期化** — 空の一時ディレクトリで作り、プロジェクトのルートへ移す（new-project-init の土台がある場所で直接初期化すると、何も作られずに終わるか、選ぶ項目によって土台のファイルが消える・上書きされるため）。
   ```bash
   tmp=$(mktemp -d)
   (cd "$tmp" && pnpm create vite@latest . --template react-ts --no-interactive)
   touch .gitignore
   [ -z "$(tail -c1 .gitignore)" ] || echo >> .gitignore    # 末尾に改行が無いと、最後の行とつながる
   grep -vxFf .gitignore "$tmp/.gitignore" >> .gitignore || true   # 土台に無い行だけ足す
   rm "$tmp/.gitignore"
   [ -e README.md ] && rm "$tmp/README.md"                 # 土台の README を残す
   cp -Ri "$tmp"/. .                                       # 同名のファイルは確認なしに上書きしない
   pnpm install
   ```
   `cp` が上書きしなかった同名のファイルがあれば、中身を見比べて必要な分だけ取り込む。`package.json` の `name` と `index.html` の `<title>` は一時ディレクトリの名前などになっているので、プロジェクト名に直す。lint は Biome に揃えるので、雛形に別の linter（`oxlint` と `.oxlintrc.json` 等）が入っていれば外す。
2. **Tailwind v4 を追加**
   ```bash
   pnpm add tailwindcss @tailwindcss/vite
   ```
   `vite.config.ts` の plugins に `tailwindcss()` を足し、エントリ CSS に `@import "tailwindcss";`。
3. **ルーティング / データ取得（必要に応じて）**
   ```bash
   pnpm add react-router-dom
   pnpm add @tanstack/react-query     # API 連携するなら
   ```
4. **テストと lint を追加**
   ```bash
   pnpm add -D vitest jsdom @testing-library/react @testing-library/jest-dom @testing-library/user-event @vitest/coverage-v8
   pnpm add -D @biomejs/biome
   ```
   `pnpm exec biome init` で `biome.json` を作り、次の設定を足す（.gitignore にある生成物と、new-project-init が置く `.claude/` と Markdown を検査から外す。外さないと check が落ち、`--write` が `.claude/settings.local.json` まで書き換えうるため）。
   ```json
   {
     "vcs": { "enabled": true, "clientKind": "git", "useIgnoreFile": true },
     "files": { "includes": ["**", "!.claude", "!**/*.md"] }
   }
   ```
5. **package.json の scripts を揃える**
   ```jsonc
   {
     "dev": "vite",
     "build": "tsc -b && vite build",
     "preview": "vite preview",
     "typecheck": "tsc -b",
     "test": "vitest run",
     "test:watch": "vitest",
     "check": "biome check",
     "check:fix": "biome check --write"
   }
   ```
6. **`vite.config.ts` の骨子**
   ```ts
   import { defineConfig } from 'vitest/config'; // 'vite' から読むと test が型エラーになる
   import react from '@vitejs/plugin-react';
   import tailwindcss from '@tailwindcss/vite';

   export default defineConfig({
     plugins: [react(), tailwindcss()],
     test: { environment: 'jsdom', setupFiles: ['./src/test/setup.ts'] },
   });
   ```
   `src/test/setup.ts` に `import '@testing-library/jest-dom/vitest';` を置く（`setupFiles` が指すファイルが無いとテストが起動しないため）。
7. **品質ゲートを埋める** — テストのコマンドはテストが 1 本も無いと失敗で終わるので、先に雛形が動くことを確かめる最小のテストを 1 本置く。new-project-init が置いた `scripts/check.sh` の例の行を、次のコマンドに置き換えて実行し、通ることを確かめる（CI・Stop hook・`pre-pr-checks` が同じものを呼ぶため。ファイルを書き換える format や終わらない watch を入れると、チェックのたびに変更が混ざったり止まったりする）。`scripts/check.sh` が無ければ、同じコマンドを直接実行して確かめる。（new-project-init の設定では、`scripts/check.sh` の編集に毎回確認が出る）（`biome check` は書き換えずに lint と format を確かめる）先に `pnpm check:fix` を一度実行して雛形の書式を揃える。雛形のサンプルの画面・画像が lint に掛かったら、使わないものは消し、使うものは直す（ルールを緩めて通さない）。
   ```bash
   run check pnpm check
   run typecheck pnpm typecheck
   run test pnpm test
   ```
8. **動作確認** — `pnpm dev` でアプリが起動することを確かめる。

## ルール・コツ

- **API 連携は TanStack Query** に寄せる（キャッシュ・再取得・ローディング状態を一元管理）。リアルタイム更新は `EventSource`(SSE)。
- ルーティングは `react-router-dom`。型安全なローダ/アクションを活用する。
- テストは Testing Library で**ユーザー視点**（role/label で取得、実装詳細に依存しない）。
- 環境変数は Vite の `import.meta.env.VITE_*`。秘密情報をフロントに埋め込まない（公開される）。
- グラフが必要なら Recharts。

## 完了条件

以下を全て満たしたら完了。**満たせない項目があれば、黙って省略せず理由を報告する。**

- [ ] `pnpm install` が通り、`pnpm dev` でアプリが起動する
- [ ] scripts（dev/build/preview/typecheck/test/test:watch/check/check:fix）が揃っている
- [ ] `scripts/check.sh` をこの stack のコマンドで埋め、実行して通った（無い場合は同じコマンドを直接実行して通った）
- [ ] Tailwind / Vitest(jsdom + setup) / Biome が設定済み
- [ ] API 連携がある場合 TanStack Query を使っている
- [ ] 秘密情報（`VITE_*` を含む）をフロントに埋め込んでいない

## 補足

- 記載のバージョン・パッケージ構成は Skill 作成時点の目安。初期化時に最新安定版を確認して読み替える。
