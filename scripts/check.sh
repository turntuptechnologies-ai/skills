#!/usr/bin/env bash
# このリポジトリの品質ゲート。CI・Stop hook・pre-pr-checks が同じものを呼ぶ。
# 全てのチェックを走らせてから失敗を一覧にし、1 つでも失敗したら 0 以外で終わる。
# 新しい clone から（依存のインストール後に）画面なしで動くこと。2 分を超える遅いチェック
# （e2e の全件など）はここに入れず、CI の別 job にする（Stop hook のたびに走るため）。
set -u
cd "$(dirname "$0")/.." || exit 1
failed=()
run() {
  local name="$1"; shift
  echo "==> $name: $*"
  if "$@"; then echo "    ok"; else failed+=("$name"); fi
}

# --- このリポジトリのチェック ---
run skill-lint python3 scripts/lint-skills.py
run main-push-guard bash scripts/test-main-push-guard.sh
run load-handoff bash scripts/test-load-handoff.sh
run docstyle bash scripts/test-docstyle.sh

run json python3 -c 'import json, sys; [json.load(open(p)) for p in sys.argv[1:]]' \
  .claude-plugin/plugin.json .claude-plugin/marketplace.json hooks/hooks.json
run shell bash -n hooks/load-handoff.sh hooks/compact-preserve.sh scripts/check.sh
# ----------------------------------------------------------------------------------

if [ ${#failed[@]} -gt 0 ]; then
  echo "失敗: ${failed[*]}" >&2
  exit 1
fi
echo "すべて合格"
