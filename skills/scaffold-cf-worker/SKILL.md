---
name: scaffold-cf-worker
description: Cloudflare Workers のサーバレスアプリ/API を新規に作るとき。「Workers でアプリを作る」「Cloudflare で API を立ち上げ」等で使う。wrangler + Hono + TypeScript + Vitest(workers pool) + Biome の構成で雛形を用意する。土台は new-project-init を先に使う。
---

# Cloudflare Workers scaffold（wrangler + Hono + TS）

Cloudflare Workers 上のアプリ/API を雛形生成する。

> **詳細とベストプラクティスは組み込み Skill に委ねる。** ルーティング設計やバインディングの作法、wrangler のサブコマンド、アンチパターン回避は `cloudflare` / `workers-best-practices` / `wrangler` Skill を併用する。本 Skill は「最初の雛形を組む手順」に集中する。

## stack

- パッケージマネージャ: **pnpm**、CLI: **wrangler 4**
- ルーティング: **Hono**
- 言語: **TypeScript**（`wrangler types` で型生成）
- テスト: **Vitest** + **`@cloudflare/vitest-plugin`**（Workers ランタイム上で実行）
- lint/format: **Biome**
- 設定: **`wrangler.jsonc`**

## 手順

1. **初期化。** プロジェクトのルートで、ファイルを個別に作成する。`pnpm create cloudflare` は使わない。サブディレクトリに作成されるため、ルートで実行する `scripts/check.sh` の対象にならない。Hono のテンプレートも `wrangler.jsonc` を使わない構成で、この Skill の手順と合わない。
   ```bash
   [ -e package.json ] || pnpm init
   pnpm pkg set type=module      # 無いと vitest.config.ts の読み込みに失敗する
   pnpm add hono
   pnpm add -D wrangler typescript
   ```
   - `src/index.ts` に、Hono の app を `export default` する最小の Worker を置く（`new Hono<{ Bindings: Env }>()`）。
   - `tsconfig.json` は `strict`・`noEmit`・`skipLibCheck`、`module: ESNext`、`moduleResolution: bundler` とし、`types` に `./worker-configuration.d.ts`（`pnpm types` が作る型）を入れる。
   - `.gitignore` に `node_modules/`・`.wrangler/`・`.dev.vars*`・`worker-configuration.d.ts` のうち無いものを追加する。
2. **lint/test を追加**
   ```bash
   pnpm add -D @biomejs/biome vitest @cloudflare/vitest-plugin
   ```
   `pnpm exec biome init` で `biome.json` を作成し、次の設定を追加する。.gitignore にある生成物と、new-project-init が配置する `.claude/` と Markdown を検査から除外するためである。除外しないと check が失敗し、`--write` が `.claude/settings.local.json` まで書き換える可能性がある。
   ```json
   {
     "vcs": { "enabled": true, "clientKind": "git", "useIgnoreFile": true },
     "files": { "includes": ["**", "!.claude", "!**/*.md"] }
   }
   ```
3. **`package.json` の scripts を揃える**
   ```jsonc
   {
     "dev": "wrangler dev",
     "deploy": "wrangler deploy",
     "test": "vitest run",
     "types": "wrangler types --strict-vars=false",
     "typecheck": "tsc --noEmit",
     "lint": "biome check .",
     "format": "biome check --write ."
   }
   ```
4. **`wrangler.jsonc` の骨子**
   ```jsonc
   {
     "$schema": "node_modules/wrangler/config-schema.json",
     "name": "<name>",
     "main": "src/index.ts",
     "compatibility_date": "{{ 最新の日付 }}",
     "compatibility_flags": ["nodejs_compat"],
     "observability": { "enabled": true }
     // バインディングは必要に応じて追加（下記）
   }
   ```
5. **バインディングを追加する（使うものだけ）。** D1・R2・KV・Cron 等の作成方法と `wrangler.jsonc` への記述は、`wrangler` / `workers-best-practices` Skill に従う。
   - 非機密の設定は `vars` に書く。機密は `wrangler secret put <KEY>` で登録し、`vars` には書かない。
   - 必須の機密は、名前だけを `wrangler.jsonc` の `secrets.required` に書く。`.dev.vars` のない CI でも型を生成できるようにするためである。
   - `database_id` 等の実値はプレースホルダにし、コミットしない。
   - 追加したら `pnpm types` で env の型を再生成する。
6. **品質ゲートを設定する。**
   - 最初に、雛形が動作することを確認する最小のテストを 1 本追加する。テストが 1 本もないと、テストのコマンドが失敗で終了するためである。
   - バインディングの有無にかかわらず、先に `pnpm types` を一度実行する。env とランタイムの型がないと typecheck が失敗するためである。
   - `scripts/check.sh` がない場合は、下のコマンドを直接実行して確認する。
   - `biome check` は、ファイルを書き換えずに lint と format を検査する。先に `pnpm format` を一度実行し、書式を揃える。
   - `types` は先頭に置く。`worker-configuration.d.ts` を git にコミットしないため、新しい clone や CI では、型を生成してからでないと typecheck が失敗する。
   - new-project-init が配置した `scripts/check.sh` の例の行を、次のコマンドに置き換えて実行し、合格することを確認する。new-project-init の設定がある場合は、`scripts/check.sh` を編集するたびに確認が表示される。CI・Stop hook・`pre-pr-checks` も同じスクリプトを実行する。ファイルを書き換える format や終了しない watch は含めない。チェックのたびに変更が混ざったり、処理が止まったりするためである。
   ```bash
   run types pnpm types
   run lint pnpm lint
   run typecheck pnpm typecheck
   run test pnpm test
   ```
7. **動作確認。** `pnpm dev`（wrangler dev）で起動することを確認する。デプロイは `wrangler deploy`。

## ルール・コツ

- `compatibility_date` は新規作成時点の日付にする（古い日付のままだと、新しいランタイムの挙動が有効にならないため）。Node 互換が要るなら `nodejs_compat`。
- テストは `@cloudflare/vitest-plugin` を使い、Workers ランタイム上で実行する。Node 上では、バインディングやランタイムの API の挙動が本番と異なるためである。`vitest.config.ts` は、インストールした版の `@cloudflare/vitest-plugin` のドキュメント（または `workers-best-practices` Skill）に従って書き、`wrangler.jsonc` を指定する。設定の書き方は版によって変わる。

## 完了条件

以下を全て満たしたら完了。**満たせない項目があれば、黙って省略せず理由を報告する。**

- [ ] `pnpm install` が通り、`pnpm dev`（wrangler dev）で起動する
- [ ] scripts（dev/deploy/test/types/typecheck/lint/format）が揃っている
- [ ] wrangler.jsonc に compatibility_date（作成時点の日付）/ nodejs_compat / observability がある
- [ ] バインディング追加後に `pnpm types` を実行し型を更新した
- [ ] `scripts/check.sh` をこの stack のコマンドで埋め、実行して通った（無い場合は同じコマンドを直接実行して通った）
- [ ] 機密を vars に書いていない（wrangler secret を案内）/ database_id 等の実値をコミットしていない

## 補足

- 記載のバージョン・パッケージ構成は Skill 作成時点の目安。初期化時に最新安定版を確認して読み替える。
