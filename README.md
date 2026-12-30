# skills

Turnt Up Technologies株式会社の [Claude Code](https://claude.com/claude-code) **Skill** 集。`turntup` プラグインとして install すると、Issue 起票 → 実装 → 品質ゲート → PR → リリースまでの開発フローを Skill として呼び出せる。

[![Claude Code](https://img.shields.io/badge/Claude_Code-plugin-d97757)](https://claude.com/claude-code)
[![Skills](https://img.shields.io/github/directory-file-count/turntuptechnologies-ai/skills/skills?type=dir&label=skills)](#スキル一覧--catalog)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

各 Skill は特定の組織・環境に依存する情報を含めず、どのプロジェクトでも汎用に動くように書いている（→ [運用ルール](#運用ルール)）。

## Skill とは

特定の作業のやり方を Claude に教える「手順書フォルダ」。実体は `SKILL.md`（Markdown + フロントマター）1 ファイル。

```
skills/<skill-name>/
  └── SKILL.md      ← 本体
  └── (任意) 補助スクリプト・参考資料
```

## インストール

前提: [Claude Code](https://claude.com/claude-code) がインストール済みであること。Claude Code 内で以下を実行する。

```bash
# マーケットプレイスを登録（一度だけ）
/plugin marketplace add turntuptechnologies-ai/skills

# プラグインを install
/plugin install turntup@turntup-skills

# 更新（リポジトリに変更が入ったら）
/plugin marketplace update turntup-skills
```

install 後、スキルは**名前空間付き**で呼び出す（組み込み・他プラグインの Skill と衝突しない）:

```
/turntup:create-pr
/turntup:pre-pr-checks
```

明示的に呼び出さなくても、Claude が各 Skill の `description` を見て自動的に使うかどうかを判断する。

## スキル一覧 / Catalog

install 後は `/turntup:<skill>` で呼び出す（Claude が `description` を見て自動で使うこともある）。

| 分類 | Skill | 用途 |
|---|---|---|
| 進行 | `run-agent-team` | Issue を lead が完了まで進める。サブエージェント・Agent Teams は割に合うときだけ立て、最後に実装非関与の目で完了条件に照らした最終チェック |
| 進行 | `handoff` | セッションの作業状態を引き継ぎ書に保存・復元（新しいセッション開始・`/clear`・`/compact` 後は同梱 hook が自動注入） |
| 進行 | `create-issue` | 背景/提案/受け入れ条件の定型で Issue を起票（Issue → PR フローの入口） |
| 進行 | `debug-root-cause` | 再現→切り分け→根本原因→回帰テストの順でバグを修正（対症療法で終わらせない） |
| 立ち上げ | `new-project-init` | 共通規約で新規プロジェクト立ち上げ（CLAUDE.md / Rules / main 保護・deny ルール・Stop hook の品質ゲート / scripts/check.sh と CI / REVIEW.md）。既存プロジェクトに仕組みだけ入れることもできる |
| 立ち上げ | `repo-publish-security` | リポジトリ公開時のセキュリティ設定を点検・適用（secret scanning / 保護 ruleset / Actions 権限、公開前の履歴秘密情報チェック） |
| scaffold | `scaffold-wxt-extension` | WXT + React + Tailwind のブラウザ拡張 |
| scaffold | `scaffold-react-app` | Vite + React + Tailwind の SPA |
| scaffold | `scaffold-python-tool` | uv + ruff + mypy + pytest の Python ツール |
| scaffold | `scaffold-cf-worker` | Cloudflare Workers（wrangler + Hono） |
| scaffold | `scaffold-deno-api` | Deno + Hono + Drizzle の API サーバー |
| 品質ゲート | `pre-pr-checks` | リポジトリのチェック用スクリプト（`scripts/check.sh` 等）を優先し、無ければ stack 判定で format/lint/typecheck/test を一括実行 |
| 品質ゲート | `doc-sync` | ドキュメントの実装乖離を点検・修正 |
| 品質ゲート | `skill-lint` | SKILL.md をチェックリストで点検し、指摘は反証（敵対的検証）を経て確定（Skill 追加 PR の前に） |
| 品質ゲート | `formal-verify` | 約束を性質として書き、モデル検査（範囲内の全実行順）かプロパティベーステスト（大量の生成入力）で検証（わざと壊した版での検出確認つき） |
| 品質ゲート | `adversarial-verify` | レビュー指摘の候補に反証を試み、生き残った指摘だけを確定（`skill-lint` / `run-agent-team` の最終チェックの検証フェーズ） |
| 提出 | `create-pr` | Conventional Commits タイトルで PR 作成 |
| 提出 | `pr-babysit` | PR の CI を監視し、失敗を修正して green になるまで面倒を見る |
| ドキュメント | `write-readme` | README を実証済み構成で整備 |
| ドキュメント | `ja-docs-style` | 日本語の技術文書の文体を整える。特徴を計測し、見本での合意と規約の作成を経て書き換え、内容が変わっていないことを照合する |
| ドキュメント | `repo-explainer-video` | リポジトリの種類（UI アプリ / 研究論文 / ライブラリ）に合った解説動画を、長さ・対象者を相談しながら作る |
| デザイン | `ui-desmell` | 画面の「AI が作った感じ」を機械検出と文脈の判定で洗い出し、改善前後を比べられるデザイン案を Artifacts で見せてから反映する（新規画面のデザインも） |
| 保守 | `dependency-update` | changelog・breaking 確認つきで依存を安全に更新（選定は `library-eval`） |
| 保守 | `release` | semver 判定・CHANGELOG・タグ・GitHub Release を一貫実行 |
| 調査 | `literature-review` | 論文・先行研究を引用付きでレビュー（arXiv/Semantic Scholar 等） |
| 調査 | `market-research` | 市場規模・競合・トレンドを出典付きで構造化 |
| 調査 | `library-eval` | 候補ライブラリを保守・採用・ライセンス・脆弱性で比較 |

## リポジトリ構成 / Layout

```
skills/           各 Skill（1 Skill = 1 ディレクトリ、SKILL.md 必須）
hooks/            プラグイン同梱 hook（hooks.json + スクリプト）
templates/        新規 Skill の雛形（SKILL.md）
scripts/          品質ゲート（check.sh が入口。Skill 構造の機械検査 lint-skills.py と hook と同梱スクリプトの試験 test-*.sh を呼ぶ。CI と手元で実行）
.github/          CI（workflows/ci.yml が scripts/check.sh と PR タイトルの検査を実行）
.claude-plugin/   プラグイン定義（plugin.json / marketplace.json）
```

## 新しい Skill を追加する

1. `skills/<skill-name>/SKILL.md` を作る（雛形は [`templates/SKILL.md`](templates/SKILL.md)）
2. ローカルで試して `description` と手順を調整
3. `scripts/check.sh` と `/turntup:skill-lint` で点検し、ブランチを切って PR（→ [運用ルール](#運用ルール)）。PR では CI が `scripts/check.sh`（構造の機械検査を含む）を走らせる

## 運用ルール

- **固有情報を書かない** — 組織名・内部 URL・認証情報・固有プロジェクト名を Skill 本文に埋め込まない。環境差は環境変数や引数で渡し、どの環境でも汎用に動く状態を保つ。
- **1 Skill = 1 ディレクトリ**、`SKILL.md` 必須。
- **`description` が命** — 「いつ使うか・何をするか」を具体的に書く。これで発動可否が決まる。
- main 直 push 禁止。Issue → ブランチ → PR → merge。止めるのはブランチ保護と CI で、Claude Code の設定はこのリポジトリでは配らない（手元でも hook で止めたいメンテナーは、`skills/new-project-init/hooks/settings.snippet.json` を各自の `.claude/settings.local.json` にマージする）。
- **マージ = 配布ではない** — プラグインの配布は `plugin.json` の version 単位。Skill の変更は `release`（version bump・タグ・GitHub Release）を経て、利用側の `/plugin marketplace update` で初めて届く。
- **目標と制約を書き、手順書にしない** — モデルが既に知っている操作を細かく指示しない（過剰な指示は品質を下げる）。正確なコマンドを載せるのは間違えると壊れる操作に限り、制約には理由を添え、強調語は譲れない 1〜2 点に限る。移行相対表現（「旧 ◯◯」）や経緯の語りは書かず、現行ルールだけを書く。「よく考えて」等の思考を促す定型句や推論過程の書き出し要求も書かない（思考の量はモデルが決める）。
- **機械で判定できるものをモデルで再判定しない** — 構造検査は `scripts/lint-skills.py`（CI と手元）の結果を採用し、モデルの点検は判断が要る項目に絞る。独立検証のサブエージェントは既定 1 体にまとめる（候補ごとの個別起動は、リリース直前の最終ゲートや候補同士の相互影響を避けたいときに限る）。検証の質（独立性・反証）は維持したまま、重複コストだけを削る。

## Skill と他の操縦手段

Skill は Claude Code を操縦する手段の一つで、「**呼び出して使う手順（procedure）**」に向く。常時効かせたい制約や確実に止めたいガードは、別の手段に分けるのが筋（下記記事の整理）。

| 手段 | 役割 | 置き場 |
|---|---|---|
| **Skill** | 呼び出して使う手順 | `.claude/skills/` |
| **CLAUDE.md** | コードから読めない事情・決まりごと（理由つき） | リポジトリ各所 |
| **Rules** | 常に守る制約（パスでスコープ可） | `.claude/rules/` |
| **Hook / deny ルール** | モデルの判断を介さない確実な自動化・ブロック | `.claude/settings.local.json`（git に入れない） |
| **Subagent** | 別コンテキストで実行し結果だけ返す | `.claude/agents/` |

`new-project-init` Skill は、新規プロジェクトに CLAUDE.md・Rules・hook と deny ルール・`scripts/check.sh`・CI・REVIEW.md のテンプレをまとめて撒く。守らせたいことは指示文ではなく仕組みで止める、という考え方による。

### プラグイン同梱 Hook

このプラグインは Skill に加えて hook（`hooks/hooks.json`）を同梱する。**plugin の hook は install した人の全プロジェクトで有効になる**点に注意。

| Hook | 発動 | やること |
|---|---|---|
| `load-handoff.sh` | SessionStart（`startup` / `clear` / `compact`。`resume` は対象外） | プロジェクトに `.claude/handoff/latest.md` があればコンテキストに自動注入（無ければ何もしない）。git の worktree では本体の checkout のルートを優先して探す |
| `compact-preserve.sh` | PreCompact | 要約に残すべき項目（ゴール・進捗・ユーザーが伝えた条件・触れたファイルのパス・実行と失敗の記録・決定事項・次の一手。秘密情報の値は伏せる）のガイダンスを注入 |

> 表の `.claude/skills/` は standalone 配置の一般的な場所。**このリポジトリ自体は `turntup` プラグインとして配布**し、各 Skill は `skills/` 配下に置く。利用側は install 後 `/turntup:<skill>` で呼び出す（→ [インストール](#インストール)）。

## 参考 / References

- [Steering Claude Code: skills, hooks, rules, subagents, and more](https://claude.com/ja/blog/steering-claude-code-skills-hooks-rules-subagents-and-more) — 各操縦手段の役割とロード方式・使い分け。本リポジトリの設計方針の土台。
- [Rethinking Claude Code best practices](https://claude.dev/blog/rethinking-claude-code-best-practices/) — 守らせたいことを指示文ではなく仕組み（hook・deny ルール・CI）で止める考え方。`new-project-init` と v0.14.0 の整理の土台。

## ライセンス / License

[MIT](LICENSE)
