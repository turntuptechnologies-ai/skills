#!/usr/bin/env bash
# skills/ja-docs-style/docstyle.py の計測と照合を確認する（一時ディレクトリの中だけで動作する）。
set -u
S="$(cd "$(dirname "$0")/.." && pwd)/skills/ja-docs-style/docstyle.py"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT; cd "$T" || exit 1
pass=0; fail=0
ok() { if [ "$2" = "$3" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "NG $1: want=[$2] got=[$3]"; fi; }
row() { python3 "$S" measure --lines 0 "$1" | grep -F "| $2 |" | head -n 1; }
cat > bad.md <<'MD'
# 道具を入れる

手元で走らせる（後から直すのは手間が大きいため）。結果は A → B になる。
- **名前**: 一つ目。二つ目。三つ目。
| 表 | A → B |
```bash
echo "手元（これはコードの中なので数えない例です、長い括弧）"  # → 
```
MD
cat > good.md <<'MD'
# ツールのインストール

ローカルで実行します（WSL2）。`手元` は引用です。
MD
P='理由や文が入った括弧がある行'
ok "括弧" "| $P | 1 |" "$(row bad.md "$P")"
ok "短い括弧は数えない" "| $P | 0 |" "$(row good.md "$P")"
ok "見出し" "| 動詞や「とき」で終わる見出し | 1 |" "$(row bad.md '動詞や「とき」で終わる見出し')"
ok "名詞の見出し" "| 動詞や「とき」で終わる見出し | 0 |" "$(row good.md '動詞や「とき」で終わる見出し')"
ok "矢印（表とコードは除く）" "| 本文中の矢印 | 1 |" "$(row bad.md '本文中の矢印')"
ok "箇条書き" "| 3 文以上の箇条書き | 1 |" "$(row bad.md '3 文以上の箇条書き')"
ok "項目名" "| 「**項目名**: 説明」の箇条書き | 1 |" "$(row bad.md '「**項目名**: 説明」の箇条書き')"
ok "用語" "| 手元 | 1 | ローカル | 0 |" "$(row bad.md 手元)"
ok "インラインコードの用語は数えない" "" "$(row good.md 手元)"

c() { python3 "$S" compare "$1" "$2" >"$T/out" 2>&1; echo $?; }
cat > a.md <<'MD'
1. ポート 8080 で `serve --all` を動かす。上限は10,000件。
```bash
make run  # 3 回走らせる
```
<https://example.com/a>
MD
cat > b.md <<'MD'
ポート 8080 で `serve --all` を実行します。上限は 10000 件です。
```bash
make run  # 3回実行
```
<https://example.com/a>
MD
ok "文体だけの変更は差分なし" 0 "$(c a.md b.md)"
sed 's/8080/8081/' b.md > c1.md; ok "数値の変更" 1 "$(c a.md c1.md)"
sed 's/--all/--any/' b.md > c2.md; ok "インラインコードの変更" 1 "$(c a.md c2.md)"
sed 's/make run/make start/' b.md > c3.md; ok "コードブロックの変更" 1 "$(c a.md c3.md)"
sed 's#com/a#com/b#' b.md > c4.md; sed 's/# 3回/# 4回/' b.md > c5.md; ok "コード中のコメントの数値の変更" 1 "$(c a.md c5.md)"
{ cat a.md; echo '<!-- 上限 5 -->'; } > d1.md; { cat b.md; echo '<!-- 上限 6 -->'; } > d2.md; ok "HTML コメントの数値の変更" 1 "$(c d1.md d2.md)"
ok "URL の変更" 1 "$(c a.md c4.md)"
ok "ファイルが無い" 2 "$(c none.md b.md)"
git init -q r && mkdir r/docs && cp a.md r/docs/x.md && git -C r add . && git -C r -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false commit -qm i && cp b.md r/docs/x.md
ok "git のリビジョン指定" 0 "$(cd r && python3 "$S" compare HEAD:docs/x.md docs/x.md >/dev/null 2>&1; echo $?)"
ok "サブディレクトリからの指定" 0 "$(cd r/docs && python3 "$S" compare HEAD:x.md x.md >/dev/null 2>&1; echo $?)"
echo "pass=$pass fail=$fail"
[ "$fail" = 0 ]
