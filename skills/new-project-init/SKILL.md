---
name: new-project-init
description: 新しいプロジェクト/リポジトリを共通規約で立ち上げるとき、または既存のプロジェクトに守らせたいことを止める仕組みだけを入れるとき。「新しいプロジェクトを作る」「リポジトリを初期化」「CLAUDE.md を用意」「既存プロジェクトに品質ゲートや deny ルールを入れて」等で使う。コードから読めない事情だけを書いた CLAUDE.md、常時効かせる Rules、守らせたいことを仕組みで止める設定（main 保護・deny ルール・終える前の品質ゲート）、品質ゲート用の scripts/check.sh と CI、レビューの基準（REVIEW.md）を整える。stack 固有の雛形は scaffold-* Skill に任せる。
---

# 新規プロジェクト立ち上げ

新しいプロジェクトを、チーム共通の規約で初期化する。stack に依存しない土台を整える（言語固有のボイラープレートは `scaffold-*` Skill が担当）。

## 手順

1. **基本情報を確認する** — プロジェクト名 / 概要 / 主要言語・フレームワーク / 公開予定（private/public）/ ライセンス。不明なら聞く。

2. **CLAUDE.md を作る** — 同梱の [`CLAUDE.template.md`](CLAUDE.template.md) をコピーし、`{{ }}` プレースホルダを埋める。
   - 書くのはコードを読んでも分からないことだけで、各項目に理由を添える。コードやフォルダ構成の説明、ツールで確かめられる規約（format・lint）、作業の手順は書かない（説明は古くなり、規約は lint と CI が確かめ、手順は Skill が持つため）。
   - 当てはまらないセクションは削除してよい。
   - フェーズは新規なら通常 **PROTOTYPE**。
   - Issue の進め方（委任の方針・最終チェック）を決めたら、そのセクションを追記する（`run-agent-team`）。

3. **基本ファイルを用意する**
   - `.gitignore`（言語に合わせる。生成物・`.env`・`node_modules` 等と、`.claude/settings.json`・`.claude/settings.local.json` を除外。理由は手順 5.4）
   - `README.md`（概要・セットアップ・使い方の骨子）
   - `LICENSE`（public 予定なら。permissive 推奨＝MIT/Apache-2.0 等）
   - `.env.example`（秘密情報は実値を入れない）

4. **Rules を撒く** — 同梱の [`rules/`](rules/) を対象プロジェクトの `.claude/rules/` にコピーする。
   - `commit-conventions.md` / `license-policy.md` / `no-secrets.md` / `branching.md`。
   - Rules は「**常に守る制約**」。CLAUDE.md（コードから読めない事情・決まりごと）とは役割が別。詳細な制約は Rules を正とし、CLAUDE.template 側では重複させない。
   - 特定パスにだけ効かせたい制約は、frontmatter に `paths:` を足してスコープする（トークン節約）。

5. **守らせたいことを仕組みで止める** — 守らせたい決まりは、指示文ではなく仕組み（hook・deny ルール・CI）で止める。指示はモデルが読み飛ばしたり、長い作業の途中で要約されて消えたりするため。次の順で置く（設定ファイルへのマージを最後にするのは、先に入れると Stop hook と ask ルールが、用意途中の `scripts/check.sh` で作業を止め、PreToolUse hook が手順 6 の最初の main の push を止めるため）。
   1. 同梱の [`scripts/check.sh`](scripts/check.sh) を対象プロジェクトの `scripts/check.sh` にコピーし、そのプロジェクトのチェックのコマンドに書き換える（受け入れテストもテストに含める）。コピーしたら `chmod +x scripts/check.sh` で実行権を付け、`git ls-files -s scripts/check.sh` が `100755` になっていることを確かめる（実行権が無いと、Stop hook は黙って何もせず、CI は Permission denied で落ちる）。Stop hook・CI・`pre-pr-checks` が同じものを呼ぶ。2 分を超える遅いチェックは入れず、CI の別 job にする（Stop hook のたびに走るため）。置いたら一度実行して、今のコードで通ることを確かめる。続けて `scaffold-*` Skill で雛形を作る場合は、中身はその Skill がその stack のコマンドで埋めるので、ここでは例の行を消して（チェックが 1 つも無ければ「すべて合格」で終わる）実行権を付けるまでにし、通ることの確認は scaffold の後に行う（雛形の前はチェックするコードが無く、例の行を残すと scaffold の前に終えたときに Stop hook が落ちるため）。
   2. 同梱の [`ci/ci.yml`](ci/ci.yml) を `.github/workflows/ci.yml` にコピーし、言語のセットアップを足す。job に条件を付けず、全 PR で `scripts/check.sh` と PR タイトルの検査を走らせる。
   3. 同梱の [`REVIEW.template.md`](REVIEW.template.md) を `REVIEW.md` にコピーし、そのプロジェクトで問題になることを埋める（`run-agent-team` の最終チェックや `/code-review` が従う基準）。
   4. 最後に（新しいプロジェクトでは、手順 6 の初期コミットと最初の push を済ませてから）、同梱の [`hooks/settings.snippet.json`](hooks/settings.snippet.json) を `.claude/settings.local.json` にマージする（`permissions` と `hooks` の配列には要素を足す）。中身は、main への直接 push を止める PreToolUse hook、終えようとするたびに `scripts/check.sh` を走らせて失敗なら差し戻す Stop hook、deny / ask のルール。
   - 設定は git に入れない（`.claude/settings.json` も `.claude/settings.local.json` も `.gitignore` に入れる）。リポジトリを公開するかどうかに関わらない。git に入れた設定は、clone や pull をした全員の手元で hook を走らせ、permissions も効かせるので、書き込み権限を持つ誰かが中身を書き換えれば、それを pull した人の手元でそのコマンドが走る経路になり、各自の作業の仕方も勝手に変わるため。各自が snippet を自分の `.claude/settings.local.json` にマージする（その手順は README か CLAUDE.md に 1 行書く）。全員に効かせたい保証は、誰の手元でも動かない CI（`scripts/check.sh`）とブランチ保護が担う。
   - deny は `sudo` と、仕組みそのもの（`.claude/settings.json`・`.claude/settings.local.json`・`.claude/hooks/`）の書き換えを止める。Claude 自身が書き換えて抜け道を作れないようにするためで、設定を変えたいときは人が手で編集する。ask は依頼されて行うこともある操作（force push・`git reset --hard`・CI 設定・受け入れテスト・`scripts/check.sh` の編集）で、毎回確認を求める。
   - PreToolUse hook の判定はコマンドに直接書いてあり、外部スクリプトを呼ばない。`$CLAUDE_PROJECT_DIR/...` で外部スクリプトを呼ぶと、親ディレクトリで起動してから移動したセッションでは見つからず、ガードが黙って外れるため。Stop hook は `$CLAUDE_PROJECT_DIR/scripts/check.sh` を呼ぶので、プロジェクトのルートで起動したセッションでだけ効く（ルート以外で起動すると何もしない。今いる別のリポジトリのスクリプトは実行しない）。
   - deny ルールと hook はコマンドの文字列で照合するので、書き方を変えれば素通りしうる。設定ファイルへの deny も、止めるのは Edit ツールでの書き換えで、`sed -i`・`cp`・スクリプトでの書き換えは止めない（うっかりの書き換えを防ぐもので、抜け道を探す相手は止められない）。最終的な保証は GitHub のブランチ保護と CI。
   - **既存のプロジェクトに仕組みだけ入れる場合**は、この手順 5 だけを使う。既存の `.claude/settings.local.json` は上書きせず、`permissions` と `hooks` の配列に要素を足す形でマージし（`.claude/settings.json` が既に git に入っているなら、配るのをやめるかはユーザーに確認する）、同じ役割の hook が既にあれば重ねずにどちらかに寄せる。既存の CI やチェックのコマンドがあれば、`scripts/check.sh` からそれを呼ぶ形にして入口を 1 つにする（CI と Stop hook と手元で同じチェックを走らせるため）。`scripts/check.sh` が今のコードで通ることを確かめてから設定ファイルにマージする（通らないまま Stop hook を入れると、毎回差し戻されて作業が進まないため）。

6. **Git/GitHub をセットアップする**
   - `git init -b main` → 初期コミット。
   - リモートを作る場合は希望の可視性で（迷うなら **private 始まり**を推奨。公開は準備が整ってから）。空のリモートには PR の土台になる main が無いので、初期コミットだけは main に直接 push する（`gh repo create <名前> --private --source . --remote origin` → `git push -u origin main`）。以降の main への直接 push はしない。
   - ここで手順 5.4 の設定をマージする。リモートを後で作る場合も、待たずにマージする。そのときの最初の push や、既に入っている別の hook に止められた push は、書き方を変えて通さず、ユーザーに実行してもらう。
   - リポジトリ管理者がブランチ保護を有効化する。public で公開する（または後から公開に切り替える）際は、`repo-publish-security` Skill で公開時のセキュリティ設定（secret scanning・ブランチ保護 ruleset・Actions 権限等）を点検・適用する。

7. **最初の作業から運用フローに乗せる** — 以降の変更は Issue → ブランチ → PR。
   品質チェックは `pre-pr-checks`、PR 作成は `create-pr` Skill を使う。

## 操縦手段の使い分け

この Skill が撒くものは、Claude Code の操縦手段ごとに役割が分かれている（[参考](../../README.md#参考--references)）。

- **CLAUDE.md**（`CLAUDE.template.md`）= コードから読めない事情・フェーズ・決まりごと（理由つき）。常時ロード。
- **Rules**（`rules/`）= 常に守る制約（Conventional Commits / ライセンス / 秘密情報 / ブランチ運用）。必要時ロード、`paths:` でスコープ可。
- **Hook と deny ルール**（`hooks/settings.snippet.json`）= 確実に止めたいこと（main 直 push、終える前の品質ゲート、仕組みの書き換え、sudo）。モデルの判断を介さない。
- **CI**（`ci/ci.yml`）と **`scripts/check.sh`** = 品質ゲートの唯一の入口。手元でも PR でも同じチェックを走らせる。
- **REVIEW.md** = コードレビューの基準。
- **Skill**（`pre-pr-checks` / `create-pr` / `scaffold-*`）= 呼び出して使う手順。

補足: フェーズ制（PROTOTYPE→STABLE）、環境ルール（sudo 不使用・mise・Docker）は CLAUDE.template に含む。

## ルール・コツ

- **公開を見据えるなら最初から秘密情報・固有情報を入れない。** `.env` はコミットしない、`.env.example` のみ。
- ライセンス方針は後で変えにくい。public 予定なら最初に決める。
- フェーズ名はプロジェクトの世界観に合わせて変更してもよい（相談されたら一緒に考える）。

## 完了条件

以下を全て満たしたら完了。**満たせない項目があれば、黙って省略せず理由を報告する。**

- [ ] CLAUDE.md にプレースホルダ（`{{ }}`）が残っていない
- [ ] `.claude/rules/` に 4 ルール（commit-conventions/license-policy/no-secrets/branching）を配置した
- [ ] `hooks/settings.snippet.json` の `permissions` と `hooks`（PreToolUse・Stop）を `.claude/settings.local.json` にマージし、`.claude/settings.json`・`.claude/settings.local.json` が `.gitignore` に入っている
- [ ] `scripts/check.sh` をプロジェクトのチェックのコマンドに書き換えて置き、実行権（`git ls-files -s` で `100755`）を確かめ、今のコードで通ることを確かめた
- [ ] `.github/workflows/ci.yml` と `REVIEW.md` を置いた（REVIEW.md のプレースホルダは埋めるか、当てはまらない節を削除した）
- [ ] `git init` + 初期コミット済み、デフォルトブランチが `main`（リモートを作った場合は、リモートにも `main` がある）
- [ ] `.env.example` に実値が入っていない / LICENSE 方針を確認した
- [ ] public で公開する場合、`repo-publish-security` での点検・適用を実施または案内した（公開しない場合はスキップでよい）

## 補足

- この Skill 自体は汎用。特定の組織・社内リポジトリに依存しない。
