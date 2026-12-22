#!/usr/bin/env bash
# hooks/load-handoff.sh が、どの引き継ぎ書を読み込むかを確かめる（一時ディレクトリの中だけで動く）。
set -u
H="$(cd "$(dirname "$0")/.." && pwd)/hooks/load-handoff.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
put() { mkdir -p "$1/.claude/handoff"; echo "$2" > "$1/.claude/handoff/latest.md"; }
t() { # 名前 プロジェクトの場所 期待する本文（空なら何も出ない）
  local out rc; out="$(CLAUDE_PROJECT_DIR="$2" bash "$H" 2>&1)"; rc=$?
  if [ "$rc" = 0 ] && [ "$(printf '%s' "$out" | tail -n 1)" = "$3" ]; then pass=$((pass+1))
  else fail=$((fail+1)); echo "NG $1: rc=$rc out=$out"; fi
}
G() { git -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false "$@"; }
mkdir "$T/plain"
t "git 管理外・無し" "$T/plain" ""
put "$T/plain" PLAIN; t "git 管理外・有り" "$T/plain" PLAIN

R="$T/my repo"; W="$R/.claude/worktrees/w"
G init -q -b main "$R"; G -C "$R" commit -q --allow-empty -m init
G -C "$R" worktree add -q "$W" -b feat/x
t "worktree・どこにも無い" "$W" ""
put "$W" WT;   t "worktree・本体に無ければ worktree の中" "$W" WT
put "$R" MAIN; t "worktree・本体を優先" "$W" MAIN
t "本体" "$R" MAIN
mkdir "$R/sub"; t "サブディレクトリは今までどおり（無し）" "$R/sub" ""
put "$R/sub" SUB; t "サブディレクトリは今までどおり（有り）" "$R/sub" SUB

G clone -q --bare "$R" "$T/bare.git"; G -C "$T/bare.git" worktree add -q "$T/bw" main
put "$T/bw" BARE; t "bare リポジトリの worktree" "$T/bw" BARE
echo "pass=$pass fail=$fail"
[ "$fail" = 0 ]
