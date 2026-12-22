#!/usr/bin/env bash
# SessionStart(startup|clear|compact) で、プロジェクトの引き継ぎ書があればコンテキストに注入する。
# 無ければ何も出力せず静かに終わる（handoff Skill を使っていないプロジェクトに影響しない）。
set -euo pipefail

project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"
handoff_file="$project_dir/.claude/handoff/latest.md"

# worktree で始めたセッションでは、本体の checkout のルートを優先する（handoff Skill の保存先と同じ）。
# worktree の中に置くと、worktree を消したときに引き継ぎ書も失われるため。
git_dir="$(git -C "$project_dir" rev-parse --absolute-git-dir 2>/dev/null || true)"
if [ -n "$git_dir" ] && [ -f "$git_dir/commondir" ]; then
  main_root="$(git -C "$project_dir" worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p' || true)"
  if [ -f "$main_root/.claude/handoff/latest.md" ]; then
    handoff_file="$main_root/.claude/handoff/latest.md"
  fi
fi

[ -f "$handoff_file" ] || exit 0

echo "[turntup:handoff] 前セッションの引き継ぎ書が見つかりました（$handoff_file）。"
echo "保存時点からコードが変わっている可能性があるため、Git 状態（作業場所・ブランチ・未コミット変更）を照合してから使うこと。"
echo "ユーザーがこの作業の続きを指示したら「次の一手」から再開する。無関係な指示ならこの引き継ぎ書は無視してよい。"
echo "---"
# 巨大ファイルでコンテキストを食い潰さないよう上限を設ける（handoff Skill の「長くしない」はこの上限に対応）
head -c 16000 "$handoff_file"
