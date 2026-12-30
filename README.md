# skills

Turnt Up Technologies株式会社の [Claude Code](https://claude.com/claude-code) 用 Skill 集です。`turntup` プラグインとしてインストールすると、Issue の起票、実装、品質ゲート、PR、リリースまでの開発フローを Skill として呼び出せます。

[![Claude Code](https://img.shields.io/badge/Claude_Code-plugin-d97757)](https://claude.com/claude-code)
[![Skills](https://img.shields.io/github/directory-file-count/turntuptechnologies-ai/skills/skills?type=dir&label=skills)](#スキル一覧--catalog)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

各 Skill は、特定の組織や環境に依存する情報を含まず、どのプロジェクトでも使えるように作成しています。詳細は[運用ルール](#運用ルール)を参照してください。

## Skill とは

Skill は、特定の作業の手順を Claude に与えるためのディレクトリです。本体は `SKILL.md`（Markdown + フロントマター）1 ファイルです。

```
skills/<skill-name>/
  └── SKILL.md      ← 本体
  └── (任意) 補助スクリプト・参考資料
```

## インストール

[Claude Code](https://claude.com/claude-code) がインストールされていることが前提です。Claude Code で次のコマンドを実行します。

```bash
# マーケットプレイスを登録（一度だけ）
/plugin marketplace add turntuptechnologies-ai/skills

# プラグインをインストール
/plugin install turntup@turntup-skills

# 更新（リポジトリに変更が入ったら）
/plugin marketplace update turntup-skills
```

インストール後は、名前空間を付けて Skill を呼び出します。名前空間があるため、組み込みの Skill や他のプラグインの Skill と名前が衝突しません。

```
/turntup:create-pr
/turntup:pre-pr-checks
```

明示的に呼び出さない場合も、Claude が各 Skill の `description` を参照し、使用するかどうかを自動的に判断します。

## スキル一覧 / Catalog

各 Skill は `/turntup:<skill>` で呼び出します。

| 分類 | Skill | 用途 |
|---|---|---|
| 進行 | `run-agent-team` | Issue を lead が完了まで進める。サブエージェントと Agent Teams は、委任の効果が見込める場合だけ使う。最後に、実装に関わっていないエージェントが完了条件に照らして確認する |
| 進行 | `handoff` | セッションの作業状態を引き継ぎ書に保存・復元する。新しいセッションの開始時と `/clear`・`/compact` の後は、同梱の hook が自動的に読み込む |
| 進行 | `create-issue` | 背景・提案・受け入れ条件の定型で Issue を起票する。Issue から PR までのフローの最初に使う |
| 進行 | `debug-root-cause` | 再現、切り分け、根本原因の特定、回帰テストの順でバグを修正する。対症療法で終わらせない |
| 立ち上げ | `new-project-init` | 共通規約で新規プロジェクトを立ち上げる。CLAUDE.md、Rules、main 保護・deny ルール・Stop hook の品質ゲート、scripts/check.sh と CI、REVIEW.md を用意する。既存のプロジェクトに、制約を強制する設定だけを追加することもできる |
| 立ち上げ | `repo-publish-security` | リポジトリ公開時のセキュリティ設定（secret scanning / 保護 ruleset / Actions 権限）を点検・適用する。公開前に、履歴に秘密情報がないかも確認する |
| scaffold | `scaffold-wxt-extension` | WXT + React + Tailwind のブラウザ拡張 |
| scaffold | `scaffold-react-app` | Vite + React + Tailwind の SPA |
| scaffold | `scaffold-python-tool` | uv + ruff + mypy + pytest の Python ツール |
| scaffold | `scaffold-cf-worker` | Cloudflare Workers（wrangler + Hono） |
| scaffold | `scaffold-deno-api` | Deno + Hono + Drizzle の API サーバー |
| 品質ゲート | `pre-pr-checks` | リポジトリのチェック用スクリプト（`scripts/check.sh` 等）を優先して実行する。ない場合は stack を判定し、format/lint/typecheck/test を一括で実行する |
| 品質ゲート | `doc-sync` | ドキュメントと実装の食い違いを点検・修正する |
| 品質ゲート | `skill-lint` | SKILL.md をチェックリストで点検する。指摘は、反証（敵対的検証）を経て確定する。Skill を追加する PR の前に使う |
| 品質ゲート | `formal-verify` | コードが守るべき約束を性質として記述し、モデル検査（範囲内の全実行順）またはプロパティベーステスト（大量の生成入力）で検証する。意図的に壊した版を検出できることも確認する |
| 品質ゲート | `adversarial-verify` | レビューの指摘に反証を試み、反証できなかった指摘だけを確定する。`skill-lint` と、`run-agent-team` の最終チェックの検証でも使う |
| 提出 | `create-pr` | Conventional Commits 形式のタイトルで PR を作成する |
| 提出 | `pr-babysit` | PR の CI を監視し、すべて成功するまで失敗を修正する |
| ドキュメント | `write-readme` | README を、実績のある構成で整備する |
| ドキュメント | `ja-docs-style` | 日本語の技術文書の文体を整える。特徴を計測し、見本での合意と規約の作成を経て書き換え、内容が変わっていないことを照合する |
| ドキュメント | `repo-explainer-video` | リポジトリの種類（UI アプリ / 研究論文 / ライブラリ）に合わせた解説動画を、長さと対象者を相談しながら作成する |
| デザイン | `ui-desmell` | AI が生成したように見える画面の特徴を、機械検出と文脈の判定で洗い出す。改善前後を比較できるデザイン案を Artifacts で提示してから反映する。新規画面のデザインにも使える |
| 保守 | `dependency-update` | changelog と破壊的変更を確認し、依存を安全に更新する。新しい依存の選定には `library-eval` を使う |
| 保守 | `release` | semver の判定、CHANGELOG、タグ、GitHub Release の作成を一貫して行う |
| 調査 | `literature-review` | 論文・先行研究（arXiv/Semantic Scholar 等）を調査し、引用付きでまとめる |
| 調査 | `market-research` | 市場規模・競合・トレンドを調査し、出典付きでまとめる |
| 調査 | `library-eval` | 候補のライブラリを、保守状況・採用度・ライセンス・脆弱性で比較する |

## リポジトリ構成 / Layout

```
skills/           各 Skill（1 Skill = 1 ディレクトリ、SKILL.md 必須）
hooks/            プラグイン同梱 hook（hooks.json + スクリプト）
templates/        新規 Skill の雛形（SKILL.md）
scripts/          品質ゲート（check.sh から、Skill の構造を検査する lint-skills.py と、hook・同梱スクリプトの試験 test-*.sh を実行。CI とローカルで共通）
.github/          CI（workflows/ci.yml が scripts/check.sh と PR タイトルの検査を実行）
docs/             文書の規約（STYLE.md）
.claude/rules/    このリポジトリで作業するときのルール（文書の文体）
.claude-plugin/   プラグイン定義（plugin.json / marketplace.json）
```

## 新しい Skill の追加手順

1. [`templates/SKILL.md`](templates/SKILL.md) をテンプレートとして、`skills/<skill-name>/SKILL.md` を作成します。
2. ローカルで動作を確認し、`description` と手順を調整します。
3. `scripts/check.sh` と `/turntup:skill-lint` で点検します。
4. ブランチを作成し、PR を提出します。PR では、CI が `scripts/check.sh` を実行し、Skill の構造も検査します。

PR を提出する前に、[運用ルール](#運用ルール)を確認してください。

## 運用ルール

### 変更と配布

- main への直接 push は禁止です。Issue、ブランチ、PR、マージの順に進めます。この制約は、ブランチ保護と CI で強制します。
- このリポジトリでは、Claude Code の設定を配布しません。ローカルでも hook で直接 push を防ぎたいメンテナーは、`skills/new-project-init/hooks/settings.snippet.json` を各自の `.claude/settings.local.json` にマージしてください。
- マージしただけでは、変更は利用者に配布されません。プラグインは `plugin.json` の version 単位で配布されます。`release` で version の更新、タグ、GitHub Release の作成を行い、利用者が `/plugin marketplace update` を実行した時点で反映されます。

### Skill の書き方

- 日本語の文体は [`docs/STYLE.md`](docs/STYLE.md) に従います。
- 1 つの Skill に 1 つのディレクトリを使います。`SKILL.md` は必須です。
- 組織名、内部 URL、認証情報、固有のプロジェクト名を本文に書きません。環境による違いは環境変数や引数で渡し、どの環境でも動作する状態を保ちます。
- `description` には、いつ使うか、何をするかを具体的に書きます。Claude が Skill を使うかどうかは、この記述で決まります。
- 細かい手順ではなく、目標と制約を書きます。モデルがすでに知っている操作まで指示すると、品質が下がるためです。
  - 正確なコマンドは、間違えると壊れる操作にだけ記載します。
  - 制約には理由を添えます。強調語は、譲れない 1〜2 点に限ります。
  - 現行のルールだけを書きます。「旧 ◯◯」のような移行に関する表現や、経緯の説明は書きません。
  - 「よく考えて」のように思考を促す定型句や、推論過程を出力させる指示は書きません。思考の量はモデルが決めるためです。

### 検査と検証

- 機械で判定できる項目は、モデルで再判定しません。構造の検査には `scripts/lint-skills.py` の結果を使い、モデルによる点検は判断が必要な項目に限ります。このスクリプトは CI とローカルの両方で実行します。
- 独立検証のサブエージェントは、既定で 1 体にまとめます。候補ごとに起動するのは、リリース直前の最終確認の場合と、候補同士の相互影響を避けたい場合に限ります。検証の独立性と反証は維持し、重複するコストだけを減らします。

## Skill と他の操縦手段

Skill は、Claude Code の動作を制御する手段の 1 つで、呼び出して使う手順（procedure）に適しています。常に適用する制約や、確実に防ぎたい操作には、別の手段を使います。この分類は、[参考](#参考--references)の 1 つ目の記事に基づいています。

| 手段 | 役割 | 配置場所 |
|---|---|---|
| **Skill** | 呼び出して使う手順 | `.claude/skills/` |
| **CLAUDE.md** | コードから読み取れない事情とルール、およびその理由 | リポジトリ各所 |
| **Rules** | 常に守る制約。パスで適用範囲を限定できる | `.claude/rules/` |
| **Hook / deny ルール** | モデルの判断を介さない、確実な自動化・ブロック | `.claude/settings.local.json`（git にコミットしない） |
| **Subagent** | 別のコンテキストで実行し、結果だけを返す | `.claude/agents/` |

`new-project-init` は、CLAUDE.md、Rules、hook と deny ルール、`scripts/check.sh`、CI、REVIEW.md のテンプレートを新規プロジェクトにまとめて配置します。守る必要があるルールは、指示文ではなく、hook・deny ルール・CI で強制するという方針に基づいています。

### プラグイン同梱 Hook

このプラグインには、Skill のほかに hook（`hooks/hooks.json`）が含まれています。**プラグインの hook は、インストールした人のすべてのプロジェクトで有効になります。**

| Hook | 実行のタイミング | 動作 |
|---|---|---|
| `load-handoff.sh` | SessionStart（`startup` / `clear` / `compact`。`resume` は対象外） | プロジェクトに `.claude/handoff/latest.md` があれば、内容をコンテキストに追加する。なければ何もしない。git の worktree では、本体の checkout のルートを優先して探す |
| `compact-preserve.sh` | PreCompact | 要約に残す項目（ゴール・進捗・ユーザーが伝えた条件・触れたファイルのパス・実行と失敗の記録・決定事項・次の一手）をコンテキストに追加する。秘密情報の値は伏せるように指示する |

### このリポジトリでの Skill の配置

「[Skill と他の操縦手段](#skill-と他の操縦手段)」の表にある `.claude/skills/` は、プラグインを使わずに Skill を配置する場合の一般的な場所です。このリポジトリは `turntup` プラグインとして配布するため、各 Skill を `skills/` に配置しています。呼び出し方は[インストール](#インストール)を参照してください。

## 参考 / References

- [Steering Claude Code: skills, hooks, rules, subagents, and more](https://claude.com/ja/blog/steering-claude-code-skills-hooks-rules-subagents-and-more): 各手段の役割、読み込み方式、使い分けの解説です。このリポジトリの設計方針の基になっています。
- [Rethinking Claude Code best practices](https://claude.dev/blog/rethinking-claude-code-best-practices/): 守る必要があるルールを、指示文ではなく hook・deny ルール・CI で強制する考え方の解説です。`new-project-init` と v0.14.0 の変更の基になっています。

## ライセンス / License

[MIT](LICENSE)
