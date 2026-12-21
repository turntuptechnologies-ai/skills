---
description: ブランチ運用の制約
---

- `main` / `master` へ直接コミット・直接 push しない（例外は、空のリポジトリを立ち上げるときの初期コミットとその push だけ）
- 変更は Issue → `<type>/<説明>` ブランチ（`<type>` は Conventional Commits の type。例: `feat/login-form`、`fix/null-crash`。PR タイトルと揃うため） → PR（`Closes #N`）→ squash merge → ブランチ削除 の順で行う。マージは、変更に責任を持つ人が指示したときだけ行う
- この制約は指示だけに頼らず、フック（各自の `.claude/settings.local.json` の PreToolUse）と GitHub のブランチ保護で担保する
