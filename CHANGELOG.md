# Changelog

このリポジトリの主な変更を記録する。形式は [Keep a Changelog](https://keepachangelog.com/ja/1.1.0/) に従い、バージョンは [Semantic Versioning](https://semver.org/lang/ja/) に従う。

## [0.16.4] - 2026-12-30

### Fixed

- `new-project-init` — `.gitignore` に必ず入れる項目と、言語に合わせて入れる項目を分けて書き、Node と Python の例を追加した。`scaffold-*` Skill を続けて使う場合は、言語ごとの項目は最小限でよい (#177, #178)
- `new-project-init` — README のセットアップと使い方には、実在するコマンドだけを書く。コードがまだない場合は、見出しを残して「未定」と書く (#177, #178)

## [0.16.3] - 2026-12-30

`new-project-init` が作成する CLAUDE.md から、特定のツールの利用を前提にした記述をなくした。

### Changed

- `new-project-init` — CLAUDE.md の環境の規則を変更した。固定文は「sudo は使わず、apt などでシステムにインストールしない。ユーザー権限で用意できない場合は確認する」とした。mise と Docker は用意の仕方の例とし、ユーザーが指定した場合だけ書く。以前は、mise と Docker の利用が全プロジェクトの CLAUDE.md に入っていた (#174, #175)

### Fixed

- `new-project-init` — 受け入れテストの記述を「ある場合は、それにも合格する」という条件付きの文にした。受け入れテストがないプロジェクトでも、CLAUDE.md が実態と合う (#174, #175)
- `new-project-init` — リモートを作成しない場合は、ブランチ保護が未設定であることを完了の報告に書く。CLAUDE.md の記述も「リモートで有効にしたブランチ保護」に変更した (#174, #175)
- `new-project-init` — `tests/acceptance/` の ask ルールは残してよいこと、`mise.toml` と `docker-compose.yaml` はこの Skill では作成しないこと、`REVIEW.md` のプロジェクト固有の項目は指定がなければ削除することを明記した (#174, #175)
- `new-project-init` — LICENSE の項を箇条書きに分け、完了条件の `scripts/check.sh` の項目を 2 つに分けた。内容は変えていない (#174, #175)

## [0.16.2] - 2026-12-30

`new-project-init` を空のディレクトリで試験実行し、手順書の文面だけでは進められなかった箇所を修正した。

### Fixed

- `new-project-init` — コードがなく `scaffold-*` も使わない場合に、`scripts/check.sh` の指示を両立できなかった。例の行を削除して「すべて合格」で終了することを確認し、チェックが未設定であることを完了の報告に書く。CI の言語のセットアップも、チェックを設定するときに追加する (#169, #170)
- `new-project-init` — 実行権の確認（`git ls-files -s` で `100755`）が、`git init` より前の手順にあり実行できなかった。手順 6 の `git add` の後に移した (#169, #170)
- `new-project-init` — テンプレートのプレースホルダを、手順 1 の確認内容と既定値だけで埋められるようにした。自然言語、Issue の進め方、ライセンスや秘密情報の検査、受け入れテスト・mise・Docker の利用は、指定がなければ聞かずに既定値で進める。当てはまらないセクションや行は削除する (#169, #171, #172)
- `new-project-init` — LICENSE は private でもライセンスが決まっている場合に作成し、本文は `gh api licenses/<キー> -q .body` で取得する (#169, #171, #172)
- `new-project-init` — 設定の snippet の `//` で始まる説明用のキーはマージしない。設定ファイルがない場合の作成方法と、新しいプロジェクトでは手順 6 の中でマージすることを明記した (#169, #171, #172)
- `new-project-init` — Rules と設定の導入手順は、CLAUDE.md の「設定方法」に 1 行で書くことに統一した。完了条件に `README.md` と「設定方法」の記載を追加した (#171, #172)
- `new-project-init` — 同梱の `scripts/check.sh` と `ci/ci.yml` のコメントを、コピー先でも意味が通る文にした。`scripts/check.sh` の例の行は「例ここから」「例ここまで」で囲んだ。`CLAUDE.template.md` の秘密情報の項目に、固有情報を含めないことを追加した (#171, #172)

## [0.16.1] - 2026-12-30

Claude Code の Rules を git に含めない方針にし、このリポジトリの日本語文書の文体を整えた。

### Changed

- `new-project-init` — Rules（`.claude/rules/`）を、設定と同じく git にコミットしない。作成するプロジェクトの `.gitignore` に `.claude/rules/` を追加し、Rules は各自が自分の `.claude/rules/` にコピーする。全員が守る規約（ブランチ名・コミット規約・ライセンス方針・秘密情報の扱い）の要点は、`CLAUDE.template.md` に記載した。`.claude/rules/` がすでに git に含まれているプロジェクトでは、管理をやめるかどうかをユーザーに確認する (#167)
- `ja-docs-style` — 作成する `.claude/rules/docs-style.md` は git にコミットせず、規約の場所を README か CLAUDE.md に書く。すでに `.claude/rules/` を git で管理しているリポジトリでは、その運用に従う (#167)
- `run-agent-team` / `create-pr` — Rules が git にあることを前提にした記述を変更した。繰り返し出る指摘の移し先は、CLAUDE.md・REVIEW.md・lint ルールとした (#167)
- 全 Skill の `SKILL.md`、`templates/SKILL.md`、README — 文体を整えた。長い項目を分割し、括弧に入れていた理由を文にし、用語を規約に合わせた。`run-agent-team` の見出し「委任が割に合うとき」は「委任する条件」に変更した。Skill の `description` は変更していない (#167)
- このリポジトリでも `.claude/rules/` を git の管理から外した (#167)

### Added

- `docs/STYLE.md` — このリポジトリの日本語文書の文体の規約 (#167)

## [0.16.0] - 2026-12-30

日本語の技術文書の文体を整えるスキルを追加し、導入先にコピーされるテンプレートの文体を修正した。

### Added

- `ja-docs-style` — 日本語の技術文書の執筆と、既存の文書の文体の修正を行う。修正は、特徴の計測、見本での合意、規約（`STYLE.md`）と用語の対応表の作成、書き換え、元の文書との照合の順に進める。計測と、書き換え前後の数値・コード・URL の比較を行う `docstyle.py` を同梱する (#164)

### Changed

- `new-project-init` / `write-readme` — 導入先にコピーされるテンプレート（`CLAUDE.template.md`、`REVIEW.template.md`、`rules/`、`README.template.md`）の文体を整えた。括弧に入れていた理由を文にし、「手元」「走らせる」などを一般的な技術用語に変更した。規則の内容は変わらない (#165)

## [0.15.1] - 2026-12-22

### Fixed

- `handoff` — worktree で作業していると worktree の中に引き継ぎ書を作り、worktree を消すと一緒に失われていた。保存・復元とも本体の checkout のルートの `.claude/handoff/` を使うようにし、同梱の hook（`load-handoff.sh`）も worktree では本体のルートを優先して読む（無ければ今までの場所を見る）。引き継ぎ書に作業場所のパスを書き、本体側に書けないセッションでは本体へ写すコマンドを示す。hook の試験を `scripts/test-load-handoff.sh` に置き、CI で走らせる (#160)

## [0.15.0] - 2026-12-21

Claude Opus 5.6 / Sonnet 5.6 の公式の指針に合わせて文面を見直し、全 26 Skill の点検で見つかった食い違いと、手順どおりに進まない箇所を直した。

### Added

- `new-project-init` — CLAUDE テンプレートに、確認の量（作業中は変更した箇所のテスト、`scripts/check.sh` は最後に 1 回。失敗の影響が大きい変更は例外）と、作業範囲（依頼の範囲外で気付いたことは報告に挙げる）の目安 (#157)
- `skill-lint` と `templates/SKILL.md` — 文体・長さの指示は対象の文章を限定し、文法を崩して短くさせない、という基準 (#149)

### Changed

- `run-agent-team` — 削除された `TeamCreate` をやめ、Agent ツールに `name` を付けてチームのメンバーを起動する。Agent Teams が無効な環境では、確認で止まらずにサブエージェントで進めて報告する (#155)
- `run-agent-team` — 委任先の報告に、行った変更の全て・失敗・仮定・未確認を含めさせる。委任先の警告は、規則ではなく確かめる対象として扱う (#149)
- `release` — 一部だけの依頼（「CHANGELOG 更新して」等）では、その範囲で止める (#149)
- `literature-review`・`market-research` — 検索を終える基準と、出典が 1 つしか無い場合の扱い (#149)
- `adversarial-verify` — 「重要」を、不具合・セキュリティ問題・受け入れ条件の未達に絞り、害の無い基準違反は「軽微」にした (#149)
- `pre-pr-checks` は scripts と CI が食い違うとき CI に合わせる。`doc-sync` は CLAUDE.md を、該当する記載があるときだけ直す。`debug-root-cause` は水平展開で見つけた箇所を一緒に直すか起票するかの基準、`repo-explainer-video` は止まる場面を明記 (#149)
- `/compact` の要約に残す内容（hook）に、ユーザーが伝えた条件・触れたファイルのパス・実行や失敗やスキップの記録を追加。秘密情報の値は伏せる (#149)

### Fixed

- `scaffold-wxt-extension`・`scaffold-react-app` — `new-project-init` の後に使うと初期化が止まる問題。一時ディレクトリで作り、土台のファイルを残してルートへ移す (#153)
- `scaffold-react-app` — `vite.config.ts` の骨子が typecheck で落ちる問題 (#153)
- `scaffold-cf-worker` — 雛形がサブディレクトリに作られ `scripts/check.sh` から見えない問題。ルートで手で構成する手順にし、テスト用パッケージを改名後の `@cloudflare/vitest-plugin` に替えた (#153)
- `new-project-init` — 空のリモートへの最初の push が、自分で入れた main 保護の hook に止められる問題。hook は最初の push の後に入れる (#154)

## [0.14.2] - 2026-12-19

### Changed

- ドキュメントを、品質ゲート（`scripts/check.sh`）と設定の置き場所（各自の `.claude/settings.local.json`）の変更に合わせた。README はリポジトリ構成・Skill の追加手順・運用ルール・カタログ（`pre-pr-checks` / `new-project-init`）・参考（「Rethinking Claude Code best practices」）を更新。`new-project-init` の CLAUDE テンプレートに、各自の設定の入れ方を書く行を追加。`scaffold-cf-worker` / `scaffold-react-app` / `scaffold-wxt-extension` の Biome の説明の置き場所を直した (#146)

## [0.14.1] - 2026-12-17

### Fixed

- `new-project-init` — main 保護の hook が、コマンドの文字列全体で判定していたため、push 以外のコマンド（`git fetch origin main && git push -u origin feat/x` 等）を止め、`git push upstream main` や main にいるときの引数なしの `git push` を通していた。push の区切りと push 先で判定するようにした。引用符・`bash -c`・`env`・サブシェル・`$(…)` に包んだ push も止め、jq が無いときや入力を読めないときは止める側に倒す。判定の試験（44 通り）を `scripts/test-main-push-guard.sh` に置き、CI で走らせる (#143)

### Changed

- `new-project-init` — `hooks/settings.snippet.json` のマージ先を、git に入れない各自の `.claude/settings.local.json` にした。`.claude/settings.json` と `.claude/settings.local.json` は `.gitignore` に入れる。公開・非公開に関わらず、git に入れた設定は、書き込み権限を持つ誰かが書き換えれば pull した全員の手元でそのコマンドが走る経路になるため。全員に効かせる保証は CI とブランチ保護が担う。このリポジトリも `.claude/settings.json` を配るのをやめた (#144)

## [0.14.0] - 2026-12-17

Anthropic の記事「Rethinking Claude Code best practices」を参考に、守らせたいことを指示文ではなく仕組み（hook・deny ルール・CI）で止める形にし、Skill の重複と古い書き方を整理した。

### Added

- `new-project-init` — 終える前に `scripts/check.sh` を走らせ、失敗なら差し戻す Stop hook（1 回の依頼で 3 回まで、変化が無ければ省く）。deny ルール（sudo・設定と hook の書き換え）と ask ルール（force push・`reset --hard`・CI 設定・受け入れテスト・`scripts/check.sh` の編集）。`scripts/check.sh`・CI（`ci/ci.yml`）・`REVIEW.md` の雛形。既存プロジェクトに仕組みだけ入れる道筋 (#134)
- `run-agent-team` — 受け入れテストを先に書き、ユーザーに確認してもらってから実装する手順 (#132)
- このリポジトリ自身にも `scripts/check.sh`・Stop hook・deny / ask ルールを入れ、CI は `scripts/check.sh` と PR タイトルの検査を走らせる (#140)

### Changed

- `new-project-init` — CLAUDE テンプレートを、コードから読めない事情・フェーズ・品質ゲート・決まりごと（理由つき）に絞った。ブランチ名の既定は `<type>/<説明>` (#134)
- `scaffold-*` — 最後に `scripts/check.sh` を、ファイルを書き換えず終わるコマンドで埋めて通るまで確かめる。Biome / `deno fmt` は `.claude/` と Markdown を検査から外す。wxt に Biome を追加、deno は `deno add` で最新安定版を入れる (#136)
- `run-agent-team` — 委任の依頼文の要素（範囲外・実際の出力・止まったら push）、並行は 3 本まで、最終チェックは既定 1 回（2 回まで）、`REVIEW.md` に従う、リスクの高い変更は人のレビュー (#132)
- マージは、ユーザーが明示的に指示したときだけ行う方針に統一（`create-pr`・`pr-babysit`・`release`・`repo-publish-security`・`run-agent-team`）。リリースの依頼はリリース PR のマージを含む (#132)
- `pre-pr-checks` — リポジトリのチェック用スクリプト（`scripts/check.sh` 等）を最優先にする (#132)
- `create-pr` — PR 本文に「判断」の節。ブランチ名はリポジトリの規約を優先する (#132)
- `pr-babysit` — 目標と制約の形に縮め、長期の見張りは組み込みの `/steward` を案内 (#132)
- `repo-publish-security` — 会話の解決・最新 main での CI・bypass なし・条件なしの CI job を提案 (#132)
- `formal-verify` — 挙動を変えない変更向けの差分テスト (#132)
- `skill-lint` — 項目 11 に「lint・CI・hook が強制することを言い直していない」「組み込みのコマンドで足りる手順を持っていない」を追加 (#136)
- `templates/SKILL.md` と 15 Skill — 同じ文面の定型文、本文の中の重複、理由の無い「必ず」を整理 (#136, #139)

## [0.13.0] - 2026-12-10

Anthropic の記事「Unhobbling agent harnesses」を参考に、`run-agent-team` を「委任は割に合うときだけ・検証は最後の 1 回」に組み直した。

### Changed

- `run-agent-team` — 固定の 5 役（architect → reviewer → developer → tester → documenter）の順路と委任の強制をやめ、既定は lead が各 Skill を使って進める。サブエージェント・Agent Teams は「委任が割に合うとき」（並行できる独立作業 / 大量に読む作業 / 実装に関わっていない目での確認 / ユーザーの指定）だけ立て、仕事は必要な文脈で分ける。途中の段階ごとのレビューをやめ、完了条件に照らした最終チェックにまとめた（コードレビューの観点もここへ）。設計は判断を含む変更だけ書く。委任の依頼と最終チェックの報告に作業環境の問題を加えた (#129)
- 検証の段階を「なし / 敵対的検証 / 形式検証 / 敵対的検証＋形式検証」の 4 択にした（「標準」「形式検証つき」から改名し、形式検証だけの選択肢を追加）。`create-issue` の「検証」欄も同じ 4 択 (#129)
- `adversarial-verify` / `doc-sync` / `new-project-init` — `run-agent-team` の役割名の変更に参照を合わせた (#129)

## [0.12.1] - 2026-12-08

### Changed

- `ui-desmell` — 補足節に、参考にした gist（birep 氏「LLM UI Smells & How to Avoid Them」）の出典を追加 (#126)

## [0.12.0] - 2026-12-08

画面のデザインから「AI が作った感じ」を抜き、デザイン案を Artifacts で見せてから反映する Skill を追加した。

### Added

- `ui-desmell` — 既存の画面は、におい（目的のない小見出し・偽の状態表示・定番の配色・箱の多用・絵文字・宣伝口調・作り手の事情の漏れ等）を機械検出（CSS・Tailwind のクラス・絵文字）で候補として拾い、候補ごとにコードを読んで判定する。新規の画面は題材の世界から見た目を決める。改善前後を切り替えられるデザイン案を Artifacts（デザイン用キャンバス / 1 枚の HTML 文書）か HTML ファイルで見せ、確認を得てからコードに反映する。カタログに分類「デザイン」を追加 (#123)

## [0.11.0] - 2026-11-26

開発時の検証の深さを、変更のリスクに応じて「なし / 標準 / 形式検証つき」から選べるようにした。

### Changed

- `run-agent-team` — 「検証の段階」の表を追加し、手順 2 で規模と一緒に段階を判断する（なし = 自動チェックのみでチームを組まない / 標準 = 自動チェック＋レビュー＋`adversarial-verify` / 形式検証つき = 標準＋`formal-verify`）。段階は変更の中身から提案し、ユーザーの指定があればそれに従う。形式検証つきは着手前にユーザーに確認し、tester が `formal-verify` を行う。反例は修正せず lead に報告し、lead がユーザーに直すかを確認する (#120)
- `create-issue` — 本文テンプレに「検証」欄（段階と理由）を追加。基準は `run-agent-team` の表を参照する (#120)

## [0.10.0] - 2026-11-26

コードの約束を、モデル検査かプロパティベーステストで確かめる形式検証の Skill を追加した。

### Added

- `formal-verify` — 破れると困るのにテストが届かない約束を性質として書き（守っているコードの `path:line` つき）、問いに合った道具で検証する。実行順の問題はモデル検査（TLA+ の TLC。使えない環境では同じ言語の明示的な状態探索）、全入力の問題はプロパティベーステスト（網羅ではないので試行数を報告）。基準 → わざと壊した版での検出 → 元に戻して基準、の順で確かめ、反例は実コードで起こりうるかを切り分けて、性質を緩めずに範囲・前提つきで報告する (#117)

## [0.9.0] - 2026-11-26

GitHub Issue Artifact（公開プレビュー）を使い、設計と根本原因分析を Issue に版の履歴つきで残すようにした。gh が対応していない環境では Issue コメントに残す。

### Changed

- `run-agent-team` — architect の設計を Issue の Artifact（type `plan`）として作り、設計レビュー後の改訂は同じ Artifact を更新する。個々の判断・調査結果は Issue コメントでよい (#114)
- `debug-root-cause` — 対応する Issue があれば、報告内容を根本原因分析の Artifact として残し、その URL を報告する (#114)

## [0.8.0] - 2026-11-10

Claude Fable 5.2 のプロンプト指針に照らして全 Skill を点検し、確認ルールの書き方・途中停止の防止・単体で読める報告を取り込んだ。Opus 5.5 / Sonnet 5.5 でも中立〜プラスになる変更に限っている。

### Added

- `skill-lint` — 項目 11 に「ユーザー確認を求めるルールが対象の操作を特定している」を追加。「外部に影響する操作の前は確認」のように対象が特定されないルールを ❌ にする (#111)

### Changed

- `run-agent-team` — ロールへの依頼に担当範囲・完了条件・報告の形を書き、通常の障害（エラー・タイムアウト・テスト失敗）は乗り越えて最後まで終え、意図的な制限は回避せず報告するよう伝える (#111)
- `handoff` — 引き継ぎ書では作業中に作った呼び名・略語を使わず、各節は要点を先に書く (#111)
- Skill 執筆テンプレート（`templates/SKILL.md`）— 確認ルールは具体的な操作名で書く、障害の区別、報告は単体で読める形にし厳格な文体上限は書かない、を追加 (#111)

## [0.7.0] - 2026-10-18

Anthropic の Claude Code チームのコードレビュー運用を参考に、PR 本文・レビュー指摘の扱い・レビュー往復の収束・承認設定を Skill に取り込んだ。

### Changed

- `create-pr` — PR テンプレに「リスク」「戻し方」を追加。テスト欄は実行したコマンドと結果を書く (#108)
- `adversarial-verify` — 確定指摘に重要度（重要 / 軽微 / 既存）を付け、同じ原因の指摘は 1 件にまとめて全箇所を列挙する。報告の冒頭に件数を書き、0 件なら「直すべき指摘はない」と明言する (#108)
- `run-agent-team` — reviewer のコードレビュー観点を明記し、developer は全指摘に修正か見送り理由で答える。2 回目以降のレビューは差分のみで同じ指摘を繰り返さず、3 往復で収束しなければ方針を見直してユーザーに報告する。繰り返す指摘は CLAUDE.md・rules・lint への移し替えを提案する (#108)
- `new-project-init` — CLAUDE テンプレのレビュー規約に、指摘への回答と「繰り返す指摘は規約・lint へ」を追加 (#108)
- `repo-publish-security` — 複数人レビュー運用なら、承認後のコミットで承認を取り消す設定と、CI・リリース設定の CODEOWNERS 化を提案する (#108)

## [0.6.0] - 2026-10-14

リポジトリの解説動画を作る Skill を追加した。

### Added

- `repo-explainer-video` — リポジトリの種類（UI アプリ / 研究論文 / ライブラリ・CLI）を判定し、目的・対象者・長さをヒアリング → 絵コンテ承認 → プレビュー確認の順に相談しながら、UI 操作の録画やスライドで MP4 と字幕ファイル（SRT / VTT）を作る。ナレーションの既定は字幕のみで、音声は環境で使える TTS を検出して選ぶ。Playwright での撮影には OS の共有ライブラリ（`npx playwright install-deps`）か公式 Docker イメージが要る (#105)

## [0.5.3] - 2026-10-03

`new-project-init` が撒く main 直 push ガードが、セッションの起動ディレクトリによって外れていたのを直した。

### Changed

- `new-project-init` — main 直 push ガードの判定を `hooks/settings.snippet.json` のコマンドに直接書く形にし、`hooks/block-main-push.sh` を廃止した。手順と完了条件は「スクリプトを `.claude/hooks/` に置く」から「snippet を `.claude/settings.json` にマージする」に変わる。コピー済みのプロジェクトはそのまま動く (#102)

### Fixed

- `new-project-init` — フックを `$CLAUDE_PROJECT_DIR/.claude/hooks/block-main-push.sh` で呼んでいたため、親ディレクトリで起動してから対象リポジトリに移動したセッションでは Bash のたびに `not found` が出て、ガードが効いていなかった。外部ファイルに依存しないので起動ディレクトリに関係なく動き、移動先の他リポジトリのファイルも実行しない (#102)

## [0.5.2] - 2026-10-01

prompt-audit と Sonnet 5.5 向けの点検で見つかった、品質ゲートと scaffold の不整合を直した。

### Changed

- `pre-pr-checks` — 宣言済み依存が未インストールなら、プロジェクトのパッケージマネージャで先に入れてから実行する。設定済みなのに起動できなかったチェックはスキップではなく fail として原因を報告する (#99)

### Fixed

- `pre-pr-checks` — 書き込み型の script（`--write` / `--fix`）をチェックに使っていたため、scaffold で作ったプロジェクトでチェック工程がファイルを書き換えていた。非破壊の同等コマンドで実行する (#99)
- `scaffold-react-app` — 完了条件が `VITE_*` なら秘密情報を埋め込んでよいと読めたのを、「`VITE_*` を含む秘密情報を埋め込まない」に修正 (#99)

## [0.5.1] - 2026-09-24

prompt-audit（Opus 5.5 基準）で見つかった Skill 文言の不整合を直した。

### Changed

- `handoff` — 復元時、Git 状態に食い違いが無ければ再開可否を聞き直さずに「次の一手」から再開する。長さの目安を SessionStart hook の 16KB 注入上限として明記 (#96)

### Fixed

- `new-project-init` — CLAUDE テンプレートの実在しない参照（`claude-md-templates`）を `run-agent-team` Skill に差し替え (#96)
- `market-research` / `scaffold-cf-worker` / `run-agent-team` — 理由なしの「必ず」・移行相対表現（「従来どおり」）・誤字を修正 (#96)

## [0.5.0] - 2026-09-23

Opus 5.5 のプロンプト指針に照らして全 Skill を点検し、サブエージェントの報告の裏取りと、思考促し・推論書き出し要求の排除を組み込んだ。Fable 5.1 / Opus 5 / Sonnet 5 でも中立〜プラスになる変更に限定している。

### Added

- `skill-lint` 項目 11 に「思考を促す定型句（「よく考えて」等）や推論過程の書き出し要求が無い」を追加。判断の理由・根拠・棄却理由の記録は対象外 (#93)
- `templates/SKILL.md` の執筆コツに、思考促し・推論書き出し要求を書かないことと、ユーザー確認で止まるのは本人にしか決められない判断と破壊的・外部公開操作の前に限ることを追記。README 運用ルールにも同趣旨を追記 (#93)

### Changed

- `run-agent-team` — ロールの完了報告をテスト出力・checks・差分で裏取りしてから次ロールへ進める (#93)
- `adversarial-verify` — 検証者の判定は根拠（引用行・反例箇所）の実在を確かめてから採用し、無ければ検証者に差し戻す (#93)

## [0.4.0] - 2026-09-05

全 Skill を Claude 5 世代（Fable 5.1 / Opus 5 / Sonnet 5）のプロンプト指針に照らして点検し、過剰指示・移行相対表現を修正した。今後の Skill も同じ基準で書けるよう、skill-lint・テンプレ・運用ルールに「目標と制約を書き、手順書にしない」を組み込んだ。

### Added

- `skill-lint` にチェック項目 11「過剰指示なし」を追加。手順が目標・制約の粒度か、強調語が譲れない制約に限られているか、移行相対表現（「旧 ◯◯」）が無いかを判定する。間違えると壊れる操作のコマンド列挙・テンプレ必須の太字・自明な制約は対象外 (#91)
- `templates/SKILL.md` の執筆コツと README 運用ルールに同じ執筆基準（モデルが知っている操作を手順書にしない・制約に理由を添える・現行ルールだけを書く）を追記 (#91)

### Changed

- `create-pr` — VCS 操作の手順書を目標＋制約の記述に書き換え（ブランチ命名・Conventional Commits・`Closes #N`・URL 報告の制約は不変） (#91)
- `debug-root-cause` — 切り分け手段の列挙を 1 行に圧縮（再現→原因→red テスト→修正→水平展開の順序は不変） (#91)
- `run-agent-team` — 「旧 designer」の表記を削除。設計レビュー通過後の developer / tester の並行作業と、lead が待ち時間に止まらない運用を追記 (#91)

## [0.3.0] - 2026-08-06

検証ワークフローを、品質（独立性・反証・検査範囲）は維持したままトークン消費を抑える既定に変更した。上位モデルでの使用量制限に到達しにくくなる。

### Changed

- `adversarial-verify` — 独立検証の既定を「1 体のサブエージェントに全候補をまとめて渡す」に変更（独立性の要件は「指摘を出した側と別コンテキスト」であり 1 体でも満たせる）。候補ごとの個別起動は、リリース直前の最終ゲートや候補間の相互影響を避けたいときに限定 (#88, #89)
- `skill-lint` — 機械検査（`scripts/lint-skills.py` 等）を先に実行し、機械判定できる項目はその結果を採用してモデルで再判定しない。機械検査由来の ❌ は決定的な検査結果のため敵対的検証の対象外 (#88, #89)
- `run-agent-team` — 使用量・コストの制約が強いときの縮小編成を補足に明記（解散前チェックは省略しない） (#88, #89)
- README の運用ルールに「機械で判定できるものをモデルで再判定しない」(#88, #89) と「マージ = 配布ではない」(#86, #87) を明記

## [0.2.0] - 2026-08-06

公開リポジトリのセキュリティ設定を点検・適用する新 Skill `repo-publish-security` を追加（Skill は 23 個に）。`handoff` はセッションを閉じて開き直した場合も自動復元されるようになり、Skill の品質は CI の機械検査と skill-lint のコマンド実行検証で二重に守られるようになった。

### Added

- `repo-publish-security` — リポジトリ公開時のセキュリティ設定（secret scanning / Dependabot / ブランチ保護 ruleset / Actions 権限）を gh CLI で点検し、ユーザー確認の上で適用する。private → public 切替時は公開前に git 履歴の秘密情報チェックを行う (#73, #74)
- `skill-lint` にチェック項目 10「コマンドの実行検証」を追加。副作用のない確認系コマンドは実際に実行して確かめ、実行できない場合は未検証として理由を報告する (#77, #81)
- Skill 構造の機械検査 `scripts/lint-skills.py` と GitHub Actions CI を追加。frontmatter・必須節・完了条件の前文・曖昧語・README カタログ同期を PR ごとに検査し、required status check として必須化 (#78, #82)
- `handoff` の初回保存時に、`.claude/handoff/` を git 管理から除外する方法（`.gitignore` / `.git/info/exclude` / 何もしない）を確認するようにした (#72)

### Changed

- `handoff` の SessionStart hook が新しいセッションの開始時（`startup`）にも発動し、セッションを閉じて開き直した場合（日またぎ等）も引き継ぎ書が自動復元されるようになった。`--resume`・`--continue` での会話再開は対象外 (#79, #83)
- `handoff` の保存提案トリガーを見直し、`run-agent-team` の Subagents フォールバックにロール別の reasoning effort 指針を追加 (#70)
- Skill 間の整合性を改善 — `new-project-init` から `repo-publish-security` への導線、調査系 Skill の `deep-research` 非対応環境向けフォールバック、scaffold 系への「記載バージョンは作成時点の目安」注記、全 Skill の節順統一（完了条件 → 補足） (#80, #84)

### Fixed

- `repo-publish-security` の secret scanning アラート件数コマンドが gh の仕様（`--slurp` と `--jq` の併用不可）で実行できなかった問題を修正 (#75, #76)

## [0.1.0] - 2026-07-26

初回リリース。`turntup` プラグインを install すると、Issue 起票 → 実装 → 品質ゲート → PR → リリースまでの開発フローを 22 個の Skill として呼び出せる。

### Added

#### 配布とパッケージング

- Claude Code プラグイン `turntup`（マーケットプレイス `turntup-skills`）として配布。`/plugin marketplace add turntuptechnologies-ai/skills` で登録し、`/turntup:<skill-name>` で各 Skill を呼べる (#28)
- `handoff` 用の hook を同梱。セッション開始時に引き継ぎ書を自動で読み込み、compact 時に要点を保持する
- MIT LICENSE と、インストール手順・スキルカタログ・運用ルールを載せた README (#63, #67)

#### プロジェクト立ち上げ

- `new-project-init` — フェーズ制・Conventional Commits・Issue → PR フローを定めた CLAUDE.md、常時効かせる Rules、main 保護フックを揃える (#6, #14)
- `scaffold-cf-worker` — Cloudflare Workers（wrangler + Hono + TypeScript + Vitest + Biome）の雛形 (#22)
- `scaffold-deno-api` — Deno API サーバー（Hono + Drizzle ORM + PostgreSQL）の雛形 (#24)
- `scaffold-python-tool` — Python CLI / バックエンド（uv + ruff + mypy strict + pytest）の雛形 (#10)
- `scaffold-react-app` — React SPA（Vite + TypeScript + Tailwind v4 + Vitest）の雛形 (#12)
- `scaffold-wxt-extension` — ブラウザ拡張（WXT + React + TypeScript + Tailwind v4）の雛形 (#8)

#### 実装と品質ゲート

- `pre-pr-checks` — stack を自動判定し format / lint / typecheck / test を正しいコマンドで一括実行する (#4)
- `debug-root-cause` — 再現 → 切り分け → 根本原因特定 → 回帰テスト → 修正 → 水平展開の順で進め、対症療法で終わらせない (#55)
- `dependency-update` — changelog と破壊的変更を確認し、影響箇所を調べてから依存を更新する (#56)
- `adversarial-verify` — 結論を別視点から反証させて、もっともらしいだけの指摘を落とす (#59)

#### Issue・PR・リリース

- `create-issue` — 重複を検索したうえで、背景・提案・受け入れ条件の定型テンプレで Issue を作成する (#52)
- `create-pr` — デフォルトブランチへの直接 push を避け、ブランチ作成 → コミット → push → PR 作成までを一貫して行う (#2)
- `pr-babysit` — PR の checks を監視し、失敗したらログから原因を特定して green になるまで直す (#54)
- `release` — 前回タグからの変更を集め、Conventional Commits から semver でバージョンを決めて CHANGELOG・タグ・GitHub Release まで行う (#57)

#### ドキュメントとセッション運用

- `doc-sync` — 変更差分から影響しうるドキュメントを洗い出し、実装との食い違いを点検して直す (#18)
- `write-readme` — 実装から裏を取りつつ、実証済みの構成で README を書く (#20)
- `handoff` — 作業のゴール・進捗・重要ファイル・決定事項を `.claude/handoff/latest.md` に保存し、新セッションで再開できるようにする

#### 調査

- `library-eval` — 候補ライブラリを保守状況・採用度・ライセンス・脆弱性・API 適合で比較し、推奨とリスクを出す (#36)
- `literature-review` — 複数の学術ソースから論文を選別し、引用付きのレビューと研究ギャップにまとめる (#32)
- `market-research` — 市場規模・競合・トレンド・価格・リスクを出典付きの構造化レポートにまとめる (#34)

#### Skill 運用と Agent Teams

- `skill-lint` — frontmatter・構成・完了条件の検証可能性・固有情報の混入・カタログ追記漏れを検査し、修正案付きで指摘する (#53)
- `run-agent-team` — architect → reviewer → developer → tester → documenter を編成し、タスク依存で進めて解散前チェックまで回す。解散前チェックは実装に関与していないエージェントが担当する (#26, #44)
- `run-agent-team` に TeamCreate が使えない環境向けの Subagents フォールバックを追加 (#61)

#### 全 Skill 共通

- 各 Skill に、満たせない項目があれば理由を報告させる完了条件チェックリストを追加 (#40)
- 各 Skill に出力フォーマットの明示と良い例 / 悪い例を追加 (#42)

[0.5.0]: https://github.com/turntuptechnologies-ai/skills/releases/tag/v0.5.0
[0.4.0]: https://github.com/turntuptechnologies-ai/skills/releases/tag/v0.4.0
[0.3.0]: https://github.com/turntuptechnologies-ai/skills/releases/tag/v0.3.0
[0.2.0]: https://github.com/turntuptechnologies-ai/skills/releases/tag/v0.2.0
[0.1.0]: https://github.com/turntuptechnologies-ai/skills/releases/tag/v0.1.0
