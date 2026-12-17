#!/usr/bin/env bash
# new-project-init の main 保護 hook（hooks/settings.snippet.json の PreToolUse）の判定を、偽の入力で確かめる。
# 実際の push はしない。一時ディレクトリに main にいるリポジトリと feat にいるリポジトリを作り、
# 雛形から取り出した判定に {"tool_input":{"command":…},"cwd":…} を渡して終了コードを見る。
set -u
S="$(cd "$(dirname "$0")/.." && pwd)/skills/new-project-init/hooks/settings.snippet.json"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
H="$T/guard.sh"
jq -r '.hooks.PreToolUse[0].hooks[0].command' "$S" > "$H"
M="$T/on-main"; F="$T/on-feat"
git init -q -b main "$M"; git init -q -b main "$F"; git -C "$F" checkout -q -b feat/x
pass=0; fail=0
t() { # 期待(0|2) cwd コマンド
  local want="$1" cwd="$2" cmd="$3" got
  jq -n --arg c "$cmd" --arg d "$cwd" '{tool_name:"Bash",tool_input:{command:$c},cwd:$d}' | sh "$H" 2>/dev/null; got=$?
  if [ "$got" = "$want" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "NG want=$want got=$got cwd=${cwd##*/} :: $cmd"; fi
}
# 止める（2）
t 2 "$F" 'git push origin main'
t 2 "$F" 'git push upstream main'
t 2 "$F" 'git push origin refs/heads/main'
t 2 "$F" 'git push origin HEAD:main'
t 2 "$F" 'git push origin feat/x:main'
t 2 "$F" 'git push -f origin +main'
t 2 "$F" 'git push origin --delete master'
t 2 "$F" 'git push origin :main'
t 2 "$F" 'git push --all origin'
t 2 "$M" 'git push'
t 2 "$M" 'git push origin'
t 2 "$M" 'git push -u origin'
t 2 "$F" "cd $M && git push"
t 2 "$F" "git -C $M push"
t 2 "$F" 'git fetch origin && git push origin main'
t 2 "$F" 'GIT_TRACE=0 git push origin main'
t 2 "$F" 'git -c push.default=current push origin main 2>&1'
t 2 "$F" 'git push origin "main"'
t 2 "$F" "git push origin 'HEAD:main'"
t 2 "$F" 'bash -c "git push origin main"'
t 2 "$F" "sh -c 'git push origin main'"
t 2 "$F" 'env GIT_TRACE=0 git push origin main'
t 2 "$F" '(git push origin main)'
t 2 "$F" 'echo $(git push origin main)'
t 2 "$F" 'x=`git push origin main`'
t 2 "$F" 'eval git push origin main'
t 2 "$M" 'bash -c "git push"'
t 2 "$F" '{ git push origin main; }'
# 通す（0）
t 0 "$F" 'git fetch origin main && git push -u origin feat/x'
t 0 "$F" 'git pull origin main && git push origin v1.2.3'
t 0 "$F" 'echo "git push origin main"'
t 0 "$F" 'grep -n "git push origin main" README.md'
t 0 "$F" 'git push'
t 0 "$F" 'git push origin'
t 0 "$F" 'git push origin main:feat/y'
t 0 "$M" 'git push origin v1.2.3'
t 0 "$M" 'git push --tags'
t 0 "$M" 'git push origin --tags'
t 0 "$F" 'git status && git log --oneline -3'
t 0 "$M" 'git commit -m "push main later"'
# 入力を読めない場合は簡易判定で止める / feature ブランチ宛は通す
printf '{"tool_input":{"command":"git push origin main"' | sh "$H" 2>/dev/null; r=$?; if [ "$r" = 2 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "NG broken-json got=$r"; fi
printf 'not json git push origin feat/x' | sh "$H" 2>/dev/null; r=$?; if [ "$r" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "NG broken-json-feat got=$r"; fi
# jq が無い環境では簡易判定で止める / feature ブランチ宛は通す（jq を含まない PATH で実行）
B="$T/bin"; mkdir "$B"; for c in cat grep; do ln -s "$(command -v "$c")" "$B/$c"; done
nj() { printf '{"tool_input":{"command":"%s"}}' "$2" | PATH="$B" /bin/sh "$H" 2>/dev/null; r=$?; if [ "$r" = "$1" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "NG no-jq want=$1 got=$r :: $2"; fi; }
nj 2 'git push origin main'
nj 0 'git push origin feat/x'
echo "pass=$pass fail=$fail"
[ "$fail" = 0 ]
