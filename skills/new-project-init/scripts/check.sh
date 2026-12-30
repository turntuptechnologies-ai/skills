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

# --- ここに、チェックを「run <名前> <コマンド>」の形で 1 行ずつ書く。format は書き込まない版を使う。
#     受け入れテスト（tests/acceptance/）がある場合は test に含める。
#     最初から入っている 4 行は Node/TS の例。プロジェクトのコマンドに書き換えるか、
#     チェックするコードがまだなければ削除する ---
run format npm run format:check
run lint npm run lint
run typecheck npm run typecheck
run test npm test
# ----------------------------------------------------------------------------------

if [ ${#failed[@]} -gt 0 ]; then
  echo "失敗: ${failed[*]}" >&2
  exit 1
fi
echo "すべて合格"
