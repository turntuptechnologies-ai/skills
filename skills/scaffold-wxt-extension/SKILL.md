---
name: scaffold-wxt-extension
description: ブラウザ拡張機能を新規に作るとき。「拡張機能を作る」「WXT で拡張を立ち上げ」等で使う。WXT + React + TypeScript + Tailwind CSS v4 + Vitest の構成で雛形を用意する。土台（CLAUDE.md・git）は new-project-init を先に使う。
---

# ブラウザ拡張 scaffold（WXT + React + TS + Tailwind）

[WXT](https://wxt.dev) ベースで、Chrome / Firefox 両対応の拡張を雛形生成する。

## stack

- パッケージマネージャ: **pnpm**
- フレームワーク: **WXT** + **React 19**（`@wxt-dev/module-react`）
- スタイル: **Tailwind CSS v4**（`@tailwindcss/vite`）
- テスト: **Vitest**（`jsdom`）
- lint/format: **Biome**、型チェック: `tsc --noEmit`
- アイコン: `@wxt-dev/auto-icons`（任意）

## 手順

1. **初期化** — 空の一時ディレクトリで React テンプレートを作り、プロジェクトのルートへ移す（new-project-init の土台がある場所で直接初期化すると、「not empty」で中止されるため）。
   ```bash
   tmp=$(mktemp -d)
   (cd "$tmp" && pnpm dlx wxt@latest init . --template react --pm pnpm)
   touch .gitignore
   [ -z "$(tail -c1 .gitignore)" ] || echo >> .gitignore    # 末尾に改行が無いと、最後の行とつながる
   grep -vxFf .gitignore "$tmp/.gitignore" >> .gitignore || true   # 土台に無い行だけ足す
   rm "$tmp/.gitignore"
   [ -e README.md ] && rm "$tmp/README.md"                 # 土台の README を残す
   cp -Ri "$tmp"/. .                                       # 同名のファイルは確認なしに上書きしない
   pnpm install
   ```
   `cp` が上書きしなかった同名のファイルがあれば、中身を見比べて必要な分だけ取り込む。`package.json` の `name` はテンプレート名になっているので、プロジェクト名に直す。
2. **Tailwind v4 を追加**
   ```bash
   pnpm add tailwindcss @tailwindcss/vite
   ```
   `wxt.config.ts` の vite plugins に `tailwindcss()` を足し、エントリ CSS に `@import "tailwindcss";` を書く。
3. **Vitest と Biome を追加**
   ```bash
   pnpm add -D vitest jsdom @biomejs/biome
   ```
   `pnpm exec biome init` で `biome.json` を作り、次の設定を足す（.gitignore にある生成物と、new-project-init が置く `.claude/` と Markdown を検査から外す。外さないと check が落ち、`--write` が `.claude/settings.local.json` まで書き換えうるため）。
   ```json
   {
     "vcs": { "enabled": true, "clientKind": "git", "useIgnoreFile": true },
     "files": { "includes": ["**", "!.claude", "!**/*.md"] }
   }
   ```
4. **package.json の scripts を揃える**
   ```jsonc
   {
     "dev": "wxt",
     "dev:firefox": "wxt -b firefox",
     "build": "wxt build",
     "build:firefox": "wxt build -b firefox",
     "zip": "wxt zip",
     "compile": "tsc --noEmit",
     "test": "vitest run",
     "lint": "biome check .",
     "format": "biome check --write .",
     "postinstall": "wxt prepare"
   }
   ```
5. **`wxt.config.ts` の骨子**
   ```ts
   import { defineConfig } from 'wxt';
   import tailwindcss from '@tailwindcss/vite';

   export default defineConfig({
     modules: ['@wxt-dev/module-react'],
     vite: () => ({ plugins: [tailwindcss()] }),
     manifest: {
       name: '{{ 拡張名 }}',
       description: '{{ 説明 }}',
       permissions: [/* 例: 'activeTab', 'storage' */],
       host_permissions: [/* 必要な対象オリジンのみ。広すぎる権限を避ける */],
     },
   });
   ```
6. **品質ゲートを埋める** — テストのコマンドはテストが 1 本も無いと失敗で終わるので、先に雛形が動くことを確かめる最小のテストを 1 本置く。new-project-init が置いた `scripts/check.sh` の例の行を、次のコマンドに置き換えて実行し、通ることを確かめる（CI・Stop hook・`pre-pr-checks` が同じものを呼ぶため。ファイルを書き換える format や終わらない watch を入れると、チェックのたびに変更が混ざったり止まったりする）。`scripts/check.sh` が無ければ、同じコマンドを直接実行して確かめる。（new-project-init の設定では、`scripts/check.sh` の編集に毎回確認が出る）（`biome check` は書き換えずに lint と format を確かめる）先に `pnpm format` を一度実行して雛形の書式を揃える。雛形のサンプルの画面・画像が lint に掛かったら、使わないものは消し、使うものは直す（ルールを緩めて通さない）。
   ```bash
   run lint pnpm lint
   run typecheck pnpm compile
   run test pnpm test
   ```
7. **動作確認** — `pnpm dev`（Chrome）/ `pnpm dev:firefox` で拡張が起動することを確かめる。

## ルール・コツ

- **権限は最小限に。** `permissions` / `host_permissions` は必要なものだけ。`<all_urls>` は避ける。
- エントリポイントは `entrypoints/`（`popup`, `content`, `background` 等）。UI は React コンポーネントで作る。
- `postinstall: wxt prepare` を入れると型生成が走り、初回 clone 後の型エラーを防げる。
- Firefox 配布も視野なら `build:firefox` / `zip:firefox` も用意する。

## 完了条件

以下を全て満たしたら完了。**満たせない項目があれば、黙って省略せず理由を報告する。**

- [ ] `pnpm install` が通り、`pnpm dev` で拡張が起動する
- [ ] scripts（dev/build/zip/compile/test/lint/format/postinstall）が揃っている
- [ ] `scripts/check.sh` をこの stack のコマンドで埋め、実行して通った（無い場合は同じコマンドを直接実行して通った）
- [ ] Tailwind が vite plugin + エントリ CSS で有効になっている
- [ ] manifest の permissions / host_permissions が必要最小限（`<all_urls>` を使っていない）
- [ ] 機密値をコードに埋め込んでいない

## 補足

- 機密値（API キー等）はコードに埋め込まない。設定 UI かビルド時の環境変数で扱う。
- 記載のバージョン・パッケージ構成は Skill 作成時点の目安。初期化時に最新安定版を確認して読み替える。
