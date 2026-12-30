---
name: new-project-init
description: 新しいプロジェクト/リポジトリを共通規約で立ち上げるとき、または既存のプロジェクトに守らせたいことを止める仕組みだけを入れるとき。「新しいプロジェクトを作る」「リポジトリを初期化」「CLAUDE.md を用意」「既存プロジェクトに品質ゲートや deny ルールを入れて」等で使う。コードから読めない事情だけを書いた CLAUDE.md、常時効かせる Rules、守らせたいことを仕組みで止める設定（main 保護・deny ルール・終える前の品質ゲート）、品質ゲート用の scripts/check.sh と CI、レビューの基準（REVIEW.md）を整える。stack 固有の雛形は scaffold-* Skill に任せる。
---

# 新規プロジェクト立ち上げ

新しいプロジェクトを、チーム共通の規約で初期化する。対象は stack に依存しない共通部分で、言語固有の雛形は `scaffold-*` Skill で作成する。

## 手順

1. **基本情報を確認する。** プロジェクト名 / 概要（何を作るか、誰のどんな困りごとを解決するか）/ 主要言語・フレームワーク / 公開予定（private/public）/ ライセンス / 文書とコミットに使う自然言語。不明なら聞く。次の項目は、指定がなければ聞かずに既定値で進める。
   - 自然言語: ユーザーが依頼に使った言語
   - ツールとサービスの用意の仕方（mise、Docker など）: 書かない。ユーザーが指定した場合だけ、CLAUDE.md に書く
   - 受け入れテストを使うかどうか: 聞かない。使わないと分かっている場合だけ、手順 2 で記述を変更する
   - Issue の進め方（手順 2）: 決めない
   - ライセンスや秘密情報の検査（手順 4）: 追加しない
   - `REVIEW.md` のプロジェクト固有の項目（手順 5）: 書かない。テンプレートの指示に従って、該当する行と節を削除する

2. **CLAUDE.md を作る。** 同梱の [`CLAUDE.template.md`](CLAUDE.template.md) をコピーし、`{{ }}` プレースホルダを埋める。
   - コードを読んでも分からないことだけを書き、各項目に理由を添える。
   - 次のものは書かない。コードやフォルダ構成の説明は、更新されずに古くなる。ツールで検査できる規約（format・lint）は、lint と CI が検査する。作業の手順は、Skill に記載がある。
   - 当てはまらないセクションや行は削除する。たとえば、受け入れテストを使わないプロジェクトでは、その記述を実態に合わせて書き換えるか削除する。判断できない場合は残す。
   - システムにインストールしないという規則（sudo や apt を使わない）は、どのプロジェクトでも残す。ツールとサービスの用意の仕方は、ユーザーが指定した場合だけ書き、指定がなければその文を削除する。mise の `mise.toml` や Docker の `docker-compose.yaml` は、この Skill では作成しない。ツールやサービスを追加するときに作成する。
   - テンプレートの HTML コメントは残す。CLAUDE.md を後で編集する人への説明のためである。
   - フェーズは新規なら通常 **PROTOTYPE**。
   - Issue の進め方（委任の方針・最終チェック）を決めたら、そのセクションを追記する（`run-agent-team`）。

3. **基本ファイルを用意する**
   - `.gitignore`
     - 必ず入れる項目: `.env`、`.claude/settings.json`、`.claude/settings.local.json`、`.claude/rules/`。`.claude/` の 3 つの理由は、手順 4 と手順 5.4 に書いてある。
     - 言語に合わせて入れる項目: その言語の依存ディレクトリ、ビルドの生成物、ツールのキャッシュ。例: Node は `node_modules/`・`dist/`、Python は `.venv/`・`__pycache__/`・`dist/`。
     - 続けて `scaffold-*` Skill を使う場合、言語に合わせて入れる項目は最小限でよい。不足分は scaffold が追加する。
   - `README.md`（概要・セットアップ・使い方の骨子）
     - 概要には、手順 1 で確認した内容を書く。
     - セットアップと使い方には、実在するコマンドだけを書く。コードがまだない場合は、見出しを残して「未定」と書く。コマンドを推測で書かない。
   - `LICENSE`（permissive 推奨＝MIT/Apache-2.0 等）
     - public 予定の場合と、private でもライセンスが決まっている場合に作成する。private でライセンスが未定の場合は作成しない。
     - 著作権者名が分からなければ聞く。
     - 本文は記憶から書かず、`gh api licenses/<キー> -q .body`（キーは `mit`、`apache-2.0` 等）で取得する。本文に `[year]` と `[fullname]` がある場合は、現在の年と著作権者名に置き換える。
     - 取得できない場合は、その旨を報告してユーザーに本文を用意してもらう。
   - `.env.example`（秘密情報は実値を入れない。環境変数がまだない場合は、その旨のコメントだけを書く）

4. **Rules を配置する。** 同梱の [`rules/`](rules/) を対象プロジェクトの `.claude/rules/` にコピーする。
   - `commit-conventions.md` / `license-policy.md` / `no-secrets.md` / `branching.md`。
   - Rules は、設定と同じく git にコミットしない。`.claude/rules/` を `.gitignore` に追加する。コミットした Rules は、clone や pull をした全員の Claude Code に読み込まれる。書き込み権限を持つ誰かが内容を書き換えると、pull した人の Claude Code への指示が変わるためである。
   - Rules は、各自がこの Skill の `rules/` を自分の `.claude/rules/` にコピーする。その手順は、手順 5 の設定の手順とまとめて、CLAUDE.md の「設定方法」に 1 行で書く。テンプレートの例の文言をそのまま使ってよい。この Skill をプラグインとしてインストールしていない場合は、プラグイン名を省く。
   - 全員が守る規約（コミット規約・ライセンス方針・秘密情報の扱い・プロジェクト固有の制約）は、要点を CLAUDE.md に書く。Rules は各自の Claude Code への補足であり、git に含まれないため、Rules にしか書かれていない規約を作らない。type の一覧や許可するライセンスの一覧のような細目は、Rules だけに書いてよい。
   - 同梱の CI とブランチ保護が検査するのは、PR タイトルと main への直接 push だけである。ライセンスや秘密情報も確実に検査する必要がある場合は、その検査を `scripts/check.sh` か CI に追加する。
   - 対象プロジェクトで `.claude/rules/` がすでに git に含まれている場合は、管理をやめるかどうかをユーザーに確認する。
   - Rules は「**常に守る制約**」。CLAUDE.md（コードから読めない事情・決まりごと）とは役割が別。
   - 特定のパスにだけ適用する制約は、frontmatter に `paths:` を追加して範囲を限定する（トークン節約）。

5. **制約を強制する設定を追加する。** 守らせたい制約は、指示文ではなく hook・deny ルール・CI で強制する。指示文は、モデルが読み飛ばしたり、長い作業の途中の要約で失われたりするためである。

   次の順で配置する。設定ファイルへのマージ（下の 4）は最後に行う。新しいプロジェクトでは、4 は手順 6 の中で行う。先に行うと、Stop hook と ask ルールが用意途中の `scripts/check.sh` で作業を止め、PreToolUse hook が手順 6 の最初の main の push を拒否するためである。
   1. 同梱の [`scripts/check.sh`](scripts/check.sh) を対象プロジェクトの `scripts/check.sh` にコピーし、そのプロジェクトのチェックのコマンドに書き換える。受け入れテストもテストに含める。Stop hook・CI・`pre-pr-checks` が、このスクリプトを共通で実行する。
      - `chmod +x scripts/check.sh` で実行権を付ける。実行権がないと、Stop hook は何も表示せずに終了し、CI は Permission denied で失敗する。`git ls-files -s scripts/check.sh` が `100755` になっていることは、`git add` の後に確認する。新しいプロジェクトでは、手順 6 の初期コミットのときに確認する。
      - 2 分を超える遅いチェックは含めず、CI の別 job にする。Stop hook のたびに実行されるためである。
      - チェックのコマンドを書いた場合は、配置したら一度実行し、現在のコードで合格することを確認する。
      - チェックするコードがまだなく、`scaffold-*` Skill も続けて使わない場合は、例の行（「例ここから」から「例ここまで」まで）を削除して実行権を付け、一度実行して「すべて合格」で終了することを確認する。チェックが 1 つもない状態では「すべて合格」で終了する。実行できないコマンドを書いたままにすると、Stop hook が毎回失敗するためである。チェックのコマンドは、コードとツールを追加した時点で設定する。未設定であることは、完了の報告に書く。
      - 続けて `scaffold-*` Skill で雛形を作成する場合は、例の行を削除し、実行権を付けるところまでを行う。チェックのコマンドは scaffold が stack に合わせて設定するので、合格の確認はその後に行う。チェックが 1 つもない状態では「すべて合格」で終了する。例の行を残すと、チェックするコードがまだないため、scaffold の前に作業を終えたときに Stop hook が失敗する。
   2. 同梱の [`ci/ci.yml`](ci/ci.yml) を `.github/workflows/ci.yml` にコピーし、言語のセットアップを追加する（例: Node なら `actions/setup-node` と `npm ci`）。チェックするコードがまだない場合は、言語のセットアップを追加せず、チェックのコマンドを設定するときに追加する。job に条件を付けず、全 PR で `scripts/check.sh` と PR タイトルの検査を実行する。
   3. 同梱の [`REVIEW.template.md`](REVIEW.template.md) を `REVIEW.md` にコピーし、そのプロジェクトで問題になることを埋める（`run-agent-team` の最終チェックや `/code-review` が従う基準）。
   4. 最後に、同梱の [`hooks/settings.snippet.json`](hooks/settings.snippet.json) を `.claude/settings.local.json` にマージする。新しいプロジェクトでは、手順 6 の初期コミットと最初の push を済ませてから行う。リモートを作成しない場合は、初期コミットの後に行う。`permissions` と `hooks` の配列には要素を追加する。`//` で始まる説明用のキーはマージしない。`.claude/settings.local.json` がまだない場合は、snippet から `//` で始まるキーを除いた内容で新規作成する。内容は次の 3 つである。
      - main への直接 push を拒否する PreToolUse hook
      - Claude が作業を終えようとするたびに `scripts/check.sh` を実行し、失敗したら作業を続けさせる Stop hook
      - deny / ask のルール
   - 設定は、リポジトリを公開するかどうかにかかわらず git にコミットしない。`.claude/settings.json` と `.claude/settings.local.json` の両方を `.gitignore` に追加する。
     - コミットした設定は、clone や pull をした全員のマシンで hook を実行し、permissions も適用する。書き込み権限を持つ誰かが内容を書き換えると、pull した人のマシンでそのコマンドが実行され、各自の作業環境も意図せず変わる。
     - 設定は、各自が snippet を自分の `.claude/settings.local.json` にマージする。その手順は、CLAUDE.md の「設定方法」に書く（手順 4）。
     - 全員に適用する必要がある制約は、個人の設定に依存しない CI（`scripts/check.sh`）とブランチ保護で保証する。
   - deny は、`sudo` と、設定そのもの（`.claude/settings.json`・`.claude/settings.local.json`・`.claude/hooks/`）の書き換えを拒否する。Claude が自分で制約を外せないようにするためである。設定を変更する場合は、人が編集する。
   - ask は、依頼を受けて行うこともある操作（force push・`git reset --hard`・CI 設定・受け入れテスト・`scripts/check.sh` の編集）で、毎回確認を求める。受け入れテストを使わないプロジェクトでも、`tests/acceptance/` の ask ルールは残してよい。`tests/acceptance/` 配下を編集しない限り、確認は表示されない。
   - PreToolUse hook の判定はコマンドに直接記述し、外部スクリプトを呼び出さない。`$CLAUDE_PROJECT_DIR/...` の外部スクリプトを使うと、親ディレクトリで起動してから移動したセッションではスクリプトが見つからず、警告なしに制約が無効になるためである。
   - Stop hook は `$CLAUDE_PROJECT_DIR/scripts/check.sh` を実行するため、プロジェクトのルートで起動したセッションでだけ有効になる。ルート以外で起動した場合は何もしない。そのとき作業している別のリポジトリのスクリプトも実行しない。
   - deny ルールと hook はコマンドの文字列で照合するため、書き方によっては検出できない。設定ファイルへの deny が拒否するのも Edit ツールによる書き換えだけで、`sed -i`・`cp`・スクリプトによる書き換えは拒否しない。目的は誤操作の防止であり、意図的な回避は防げない。最終的な保証は GitHub のブランチ保護と CI で行う。
   - **既存のプロジェクトに、制約を強制する設定だけを追加する場合**は、この手順 5 だけを使う。
     - 既存の `.claude/settings.local.json` は上書きせず、`permissions` と `hooks` の配列に要素を追加する。同じ役割の hook がすでにある場合は、重複させず、どちらか一方にする。
     - `.claude/settings.json` がすでに git に含まれている場合は、配布をやめるかどうかをユーザーに確認する。
     - 既存の CI やチェックのコマンドがある場合は、`scripts/check.sh` から呼び出し、チェックの入口を 1 つにする。CI、Stop hook、ローカルで同じチェックを実行するためである。
     - `scripts/check.sh` が現在のコードで合格することを確認してから、設定ファイルにマージする。合格しない状態で Stop hook を追加すると、毎回失敗して作業が進まないためである。

6. **Git/GitHub をセットアップする**
   - `git init -b main` → 初期コミット（メッセージの例: `chore: プロジェクトを初期化する`）。`git add` の後に、`git ls-files -s scripts/check.sh` が `100755` になっていることを確認する。
   - リモートを作成する場合は、希望の可視性にする。判断できない場合は private で始めることを推奨し、準備が整ってから公開する。
   - 空のリモートには PR の base になる main がないため、初期コミットだけは main に直接 push する。`gh repo create <名前> --private --source . --remote origin` の後に `git push -u origin main` を実行する。以降は main に直接 push しない。
   - ここで手順 5.4 の設定をマージする。リモートを後で作成する場合も、待たずにマージする。その場合の最初の push や、すでにある別の hook に拒否された push は、書き方を変えて実行せず、ユーザーに実行を依頼する。
   - リポジトリ管理者がブランチ保護を有効にする。リモートを作成しない場合は、ブランチ保護が未設定であることを完了の報告に書き、リモートを作成するときに有効にするよう案内する。public で公開する場合や、後から公開に切り替える場合は、`repo-publish-security` Skill で公開時のセキュリティ設定（secret scanning・ブランチ保護 ruleset・Actions 権限等）を点検・適用する。

7. **最初の作業から運用フローに従う。** 以降の変更は、Issue、ブランチ、PR の順に進める。
   品質チェックは `pre-pr-checks`、PR 作成は `create-pr` Skill を使う。

## 操縦手段の使い分け

この Skill が配置するものは、Claude Code の操縦手段ごとに役割が分かれている（[参考](../../README.md#参考--references)）。

- **CLAUDE.md**（`CLAUDE.template.md`）= コードから読めない事情・フェーズ・決まりごと（理由つき）。常時ロード。
- **Rules**（`rules/`）= 常に守る制約（Conventional Commits / ライセンス / 秘密情報 / ブランチ運用）。必要時ロード、`paths:` でスコープ可。git にはコミットしない。
- **Hook と deny ルール**（`hooks/settings.snippet.json`）= モデルの判断を介さず、確実に防ぐ操作（main への直接 push、品質ゲートを通さない終了、設定の書き換え、sudo）。
- **CI**（`ci/ci.yml`）と **`scripts/check.sh`** = 品質ゲートの唯一の入口。ローカルでも PR でも同じチェックを実行する。
- **REVIEW.md** = コードレビューの基準。
- **Skill**（`pre-pr-checks` / `create-pr` / `scaffold-*`）= 呼び出して使う手順。

補足: フェーズ制（PROTOTYPE→STABLE）、環境ルール（sudo を使わず、システムにインストールしない）は CLAUDE.template に含む。

## ルール・コツ

- **公開を見据えるなら最初から秘密情報・固有情報を入れない。** `.env` はコミットしない、`.env.example` のみ。
- ライセンス方針は後で変えにくい。public 予定なら最初に決める。
- フェーズ名はプロジェクトの世界観に合わせて変更してもよい（相談されたら一緒に考える）。

## 完了条件

以下を全て満たしたら完了。**満たせない項目があれば、黙って省略せず理由を報告する。**

- [ ] CLAUDE.md にプレースホルダ（`{{ }}`）が残っておらず、「設定方法」に設定と Rules の導入手順を書いた
- [ ] `README.md` を置いた
- [ ] `.claude/rules/` に 4 ルール（commit-conventions/license-policy/no-secrets/branching）を配置し、`.claude/rules/` が `.gitignore` に入っている
- [ ] `hooks/settings.snippet.json` の `permissions` と `hooks`（PreToolUse・Stop）を `.claude/settings.local.json` にマージし、`.claude/settings.json`・`.claude/settings.local.json` が `.gitignore` に入っている
- [ ] `scripts/check.sh` を置き、実行権（`git ls-files -s` で `100755`）を確認した
- [ ] `scripts/check.sh` をプロジェクトのチェックのコマンドに書き換え、今のコードで通ることを確認した。チェックするコードがまだない場合は、例の行を削除して「すべて合格」で終了することを確認し、チェックが未設定であることを報告した
- [ ] `.github/workflows/ci.yml` と `REVIEW.md` を置いた（REVIEW.md のプレースホルダは埋めるか、当てはまらない節や行を削除した）
- [ ] `git init` + 初期コミット済み、デフォルトブランチが `main`（リモートを作った場合は、リモートにも `main` がある。作っていない場合は、ブランチ保護が未設定であることを報告した）
- [ ] `.env.example` に実値が入っていない / LICENSE 方針を確認した（作成する条件に当てはまる場合は `LICENSE` を置いた）
- [ ] public で公開する場合、`repo-publish-security` での点検・適用を実施または案内した（公開しない場合はスキップでよい）

## 補足

- この Skill 自体は汎用。特定の組織・社内リポジトリに依存しない。
