---
description: ブランチ運用の制約
---

- `main` / `master` へ直接コミット・直接 push しない。例外は、空のリポジトリを作成するときの初期コミットとその push に限る
- 変更は次の順で行う
  1. Issue を作成する
  2. `<type>/<説明>` の形式でブランチを作成する。`<type>` には、PR タイトルと揃えるため Conventional Commits の type を使う（例: `feat/login-form`、`fix/null-crash`）
  3. PR を作成し、本文に `Closes #N` を書く
  4. squash merge する。マージは、変更に責任を持つ人が指示したときだけ行う
  5. ブランチを削除する
- この制約は、各自の hook（`.claude/settings.local.json` の PreToolUse）と GitHub のブランチ保護でも適用する
