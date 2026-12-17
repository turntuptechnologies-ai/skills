---
name: scaffold-deno-api
description: Deno で型付きの API サーバー（REST/JSON）を新規に作るとき。「Deno で API を作る」「Hono+Drizzle でバックエンドを立ち上げ」等で使う。Deno + Hono + Drizzle ORM + PostgreSQL の構成で雛形を用意する。土台は new-project-init を先に使う。
---

# Deno API サーバー scaffold（Deno + Hono + Drizzle + PostgreSQL）

Deno ランタイム上に、型付きの REST/JSON API サーバーを雛形生成する。

## stack

- ランタイム: **Deno**（依存は `deno.json` の `imports`、npm/jsr を直接参照）
- ルーティング: **Hono**（OpenAPI を出すなら `@hono/zod-openapi` + `@hono/swagger-ui`）
- ORM: **Drizzle ORM** + **drizzle-kit**、ドライバ **postgres-js**、DB **PostgreSQL**
- バリデーション: **Zod**
- テスト: `deno test`（標準 `@std/assert` / `@std/testing`）
- lint/format: `deno lint` / `deno fmt`、型: `deno check`

## 手順

1. **初期化** — 空ディレクトリで `deno init` するか手で `deno.json` を作る。
2. **依存を入れる** — `deno add` で入れると、その時点の最新安定版が `deno.json` の `imports` に入る（版をここに書かないのは、古い major に固定されるのを防ぐため）。
   ```bash
   deno add npm:hono npm:drizzle-orm npm:drizzle-kit npm:postgres npm:zod jsr:@std/assert jsr:@std/testing
   deno add npm:@hono/zod-openapi npm:@hono/swagger-ui   # OpenAPI を出すなら
   ```
   サブパス（`drizzle-orm/pg-core`・`drizzle-orm/postgres-js`）の import が解決できなければ、`imports` にそのサブパスの行を同じ版で足す。
   入れ終えてから `deno.json` に次を足す（`lock.frozen` を先に入れると、`deno add` が lockfile を更新できないため。後から依存を足すときは `deno add --frozen=false`）。`fmt.exclude` は、new-project-init が置く Markdown と `.claude/` を整形の検査から外すため。
   ```jsonc
   {
     "compilerOptions": { "strict": true, "noUncheckedIndexedAccess": true },
     "lock": { "frozen": true },
     "nodeModulesDir": "auto",
     "fmt": { "exclude": ["**/*.md", ".claude/"] },
     "exclude": ["node_modules/", "drizzle/"]
   }
   ```
3. **`deno.json` の `tasks` を揃える**（権限は最小限で明示）
   ```jsonc
   {
     "tasks": {
       "dev": "deno run --watch --env --allow-env --allow-net --allow-read src/main.ts",
       "start": "deno run --env --allow-env --allow-net --allow-read src/main.ts",
       "test": "deno test --env --allow-env --allow-net --allow-read --ignore=src/**/*_integration_test.ts",
       "test:integration": "deno test --env --allow-env --allow-net --allow-read src/**/*_integration_test.ts",
       "lint": "deno lint",
       "fmt": "deno fmt",
       "fmt:check": "deno fmt --check",
       "check": "deno check --frozen src/**/*.ts",
       "db:generate": "deno run --env --allow-env --allow-sys=homedir --allow-run --allow-net --allow-read --allow-write --node-modules-dir npm:drizzle-kit generate",
       "db:migrate": "deno run --env --allow-env --allow-sys=homedir --allow-run --allow-net --allow-read --allow-write --node-modules-dir npm:drizzle-kit migrate",
       "db:studio": "deno run --env --allow-env --allow-sys=homedir --allow-run --allow-net --allow-read --node-modules-dir npm:drizzle-kit studio"
     }
   }
   ```
4. **`drizzle.config.ts`**
   ```ts
   import { defineConfig } from "drizzle-kit";
   const url = Deno.env.get("DATABASE_URL");
   if (!url) throw new Error("DATABASE_URL が設定されていません");
   export default defineConfig({
     out: "./drizzle",
     schema: "./src/db/schema/index.ts",
     dialect: "postgresql",
     dbCredentials: { url },
   });
   ```
5. **ディレクトリ構成**（目安）
   ```
   src/
     main.ts            # エントリ（サーバ起動）
     app.ts             # Hono アプリ組み立て
     routes/            # ルートハンドラ
     services/          # ビジネスロジック
     db/
       schema/index.ts  # Drizzle スキーマ
       client.ts        # postgres-js 接続
     middleware/        # 認証・エラー処理等
     validators/        # Zod スキーマ
   ```
6. **PostgreSQL を起動**（Docker） → `deno task db:generate` → `db:migrate`。
7. **品質ゲートを埋める** — テストのコマンドはテストが 1 本も無いと失敗で終わるので、先に雛形が動くことを確かめる最小のテストを 1 本置く。new-project-init が置いた `scripts/check.sh` の例の行を、次のコマンドに置き換えて実行し、通ることを確かめる（CI・Stop hook・`pre-pr-checks` が同じものを呼ぶため。ファイルを書き換える format や終わらない watch を入れると、チェックのたびに変更が混ざったり止まったりする）。`scripts/check.sh` が無ければ、同じコマンドを直接実行して確かめる。（new-project-init の設定では、`scripts/check.sh` の編集に毎回確認が出る）
   ```bash
   run fmt deno task fmt:check
   run lint deno task lint
   run check deno task check
   run test deno task test
   ```
8. **動作確認** — `deno task dev` で起動することを確かめる。

## ルール・コツ

- **Deno の permissions は最小限を明示する**（`--allow-net --allow-env --allow-read` など）。広い権限を避ける。
- **`strict` + `noUncheckedIndexedAccess`** を有効に。型を最初から付ける。
- **テスト規約**: 単体は `*_test.ts`、DB/外部を含む統合は `*_integration_test.ts`。task で切り分ける。
- DB スキーマ変更は `db:generate`（マイグレーション生成）→ レビュー → `db:migrate`。`db:push` は開発時のみ。
- 機密（`DATABASE_URL` 等）は環境変数（`.env`＋`--env`）。コミットは `.env.example` のみ（→ no-secrets ルール）。
- OpenAPI ドキュメントが要るなら `@hono/zod-openapi` でスキーマ駆動にし、`@hono/swagger-ui` で配信する。

## 完了条件

以下を全て満たしたら完了。**満たせない項目があれば、黙って省略せず理由を報告する。**

- [ ] deno.json の tasks / imports が揃い、`deno task check` と `deno task lint` が通る
- [ ] compilerOptions が strict + noUncheckedIndexedAccess、lock frozen
- [ ] tasks の permissions が最小限で明示されている（広い権限を使っていない）
- [ ] drizzle.config.ts が DATABASE_URL（環境変数）を参照し、実値をコミットしていない
- [ ] テストが `_test.ts` / `_integration_test.ts` 規約で task 分離されている
- [ ] `scripts/check.sh` をこの stack のコマンドで埋め、実行して通った（無い場合は同じコマンドを直接実行して通った）

## 補足

- 命名は runtime（Deno）で識別。Cloudflare Workers なら `scaffold-cf-worker` を使う。
- 記載のバージョン・パッケージ構成は Skill 作成時点の目安。初期化時に最新安定版を確認して読み替える。
