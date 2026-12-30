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

1. **初期化。** 空の一時ディレクトリで React テンプレートを作成し、プロジェクトのルートへ移動する。new-project-init のファイルがある場所で直接初期化すると、「not empty」で中止されるためである。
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
   `cp` が上書きしなかった同名のファイルがあれば、中身を見比べて必要な分だけ取り込む。`package.json` の `name` はテンプレート名になっているので、プロジェクト名に変更する。
2. **Tailwind v4 を追加**
   ```bash
   pnpm add tailwindcss @tailwindcss/vite
   ```
   `wxt.config.ts` の vite plugins に `tailwindcss()` を追加し、エントリ CSS に `@import "tailwindcss";` を書く。
3. **Vitest と Biome を追加**
   ```bash
   pnpm add -D vitest jsdom @biomejs/biome
   ```
   `pnpm exec biome init` で `biome.json` を作成し、次の設定を追加する。.gitignore にある生成物と、new-project-init が配置する `.claude/` と Markdown を検査から除外するためである。除外しないと check が失敗し、`--write` が `.claude/settings.local.json` まで書き換える可能性がある。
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
6. **品質ゲートを設定する。**
   - 最初に、雛形が動作することを確認する最小のテストを 1 本追加する。テストが 1 本もないと、テストのコマンドが失敗で終了するためである。
   - `scripts/check.sh` がない場合は、下のコマンドを直接実行して確認する。
   - `biome check` は、ファイルを書き換えずに lint と format を検査する。先に `pnpm format` を一度実行し、雛形の書式を揃える。
   - 雛形のサンプルの画面・画像が lint に違反した場合は、使わないものを削除し、使うものを修正する。ルールを緩めて合格させない。
   - new-project-init が配置した `scripts/check.sh` の例の行を、次のコマンドに置き換えて実行し、合格することを確認する。new-project-init の設定がある場合は、`scripts/check.sh` を編集するたびに確認が表示される。CI・Stop hook・`pre-pr-checks` も同じスクリプトを実行する。ファイルを書き換える format や終了しない watch は含めない。チェックのたびに変更が混ざったり、処理が止まったりするためである。
   ```bash
   run lint pnpm lint
   run typecheck pnpm compile
   run test pnpm test
   ```
7. **動作確認。** `pnpm dev`（Chrome）/ `pnpm dev:firefox` で拡張が起動することを確認する。

## ルール・コツ

- **権限は最小限に。** `permissions` / `host_permissions` は必要なものだけ。`<all_urls>` は避ける。
- エントリポイントは `entrypoints/`（`popup`, `content`, `background` 等）。UI は React コンポーネントで作る。
- `postinstall: wxt prepare` を追加すると型生成が実行され、初回 clone 後の型エラーを防げる。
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
