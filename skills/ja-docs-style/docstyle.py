#!/usr/bin/env python3
"""日本語の Markdown 文書の文体を計測し、書き換え前後の内容を照合する（標準ライブラリだけで動作）。

  docstyle.py measure [--lines N] <ファイルかディレクトリ>...
  docstyle.py compare <元> <新>      <元> は「HEAD:docs/a.md」のような git のリビジョン指定も可

measure は候補を数えるだけで、終了コードは 0。compare は差分があれば 1、入力を読めなければ 2 を返す。
"""
import argparse
import re
import subprocess
import sys
import unicodedata
from collections import Counter
from pathlib import Path

# 言い換えの候補（左: 和語、右: 一般的な技術用語）。どちらが適切かは文書による
TERMS = [
    ("手元", "ローカル"), ("入れる|入れて|入れます", "インストール|導入|デプロイ"),
    ("立てる|立てて|立ち上げ", "起動|構築"), ("走らせ|走る|走り", "実行"),
    ("確かめ", "確認|検証"), ("直す|直し|直さ", "修正|変更"), ("足す|足し|足さ", "追加"),
    ("控え", "バックアップ"), ("写し|写す", "コピー"), ("置き場", "ストレージ|保存先"),
    ("道具", "ツール"), ("部品", "コンポーネント"), ("つまずい", "トラブルシューティング"),
    ("突き合わせ", "照合"), ("使い回", "再利用"), ("作り直", "再作成|再構築"),
]
FENCE = re.compile(r"^(\s*)(`{3,}|~{3,})")
PAREN = re.compile(r"（([^（）]*)）|\(([^()]*)\)")
JA = re.compile(r"[ぁ-んァ-ヶ一-龠]")


def split_code(text, drop_comments=True):
    """本文の行（コードブロックは空行にする。HTML コメントも既定で除く）と、コードブロックの行を返す。"""
    if drop_comments:
        text = re.sub(r"<!--.*?-->", lambda m: "\n" * m.group(0).count("\n"), text, flags=re.S)
    prose, code, fence = [], [], None
    for line in text.splitlines():
        m = FENCE.match(line)
        if fence:
            if m and m.group(2)[0] == fence[0] and len(m.group(2)) >= len(fence) and not line.strip().strip(fence[0]):
                fence = None
            else:
                code.append(line)
            prose.append("")
        elif m:
            fence = m.group(2)
            prose.append("")
        else:
            prose.append(line)
    return prose, code


def strip_inline(line):
    line = re.sub(r"(`+).+?\1", "`x`", line)
    return re.sub(r"\]\([^)]*\)", "]", line)


def long_paren(line):
    for m in PAREN.finditer(line):
        s = m.group(1) or m.group(2) or ""
        if JA.search(s) and (len(s) >= 20 or "。" in s or re.search(r"(ため|から|ので)$", s)):
            return True
    return False


CHECKS = [
    ("理由や文が入った括弧がある行", long_paren),
    ("3 文以上の箇条書き", lambda s: bool(re.match(r"\s*([-*+]|\d+\.)\s", s)) and s.count("。") >= 3),
    ("「**項目名**: 説明」の箇条書き", lambda s: bool(re.match(r"\s*([-*+]|\d+\.)\s+\*\*[^*]+\*\*\s*[:：—]", s))
     or bool(re.match(r"\s*([-*+]|\d+\.)\s+\*\*[^*]+[:：]\*\*", s))),
    ("動詞や「とき」で終わる見出し", lambda s: bool(re.match(r"#+\s.*([うくぐすつぬぶむるた]|とき|たら)\s*$", s))),
    ("本文中の矢印", lambda s: "→" in s and not s.lstrip().startswith("|")),
    ("本文中のダッシュ", lambda s: "—" in s and not s.lstrip().startswith("|")),
]


def measure(paths, limit):
    files = []
    for p in map(Path, paths):
        if p.is_dir():
            files += sorted(f for f in p.rglob("*.md") if not {".git", "node_modules"} & set(f.parts))
        elif p.is_file():
            files.append(p)
        else:
            sys.exit(f"見つからない: {p}")
    hits = {name: [] for name, _ in CHECKS}
    lines, prose_all, polite, plain = 0, [], 0, 0
    for f in files:
        for n, raw in enumerate(split_code(f.read_text(encoding="utf-8"))[0], 1):
            if not raw.strip():
                continue
            lines += 1
            s = strip_inline(raw)
            prose_all.append(s)
            for name, check in CHECKS:
                if check(s):
                    hits[name].append(f"{f}:{n}  {raw.strip()[:80]}")
            for end in re.findall(r"(\S{1,5})。", s):
                if re.search(r"(です|ます|ません|ました|ください|でしょう)$", end):
                    polite += 1
                else:
                    plain += 1
    print(f"対象: {len(files)} ファイル、本文 {lines} 行（コードブロックを除く）\n")
    print("| 特徴 | 件数 |\n|---|---|")
    for name, found in hits.items():
        print(f"| {name} | {len(found)} |")
    print(f"| 文末「です・ます」 / それ以外 | {polite} / {plain} |")
    text = "\n".join(prose_all)
    print("\n| 語 | 回数 | 対応する語 | 回数 |\n|---|---|---|---|")
    for a, b in TERMS:
        x, y = len(re.findall(a, text)), len(re.findall(b, text))
        if x:
            print(f"| {a.replace('|', '・')} | {x} | {b.replace('|', '・')} | {y} |")
    for name, found in hits.items():
        if found and limit:
            print(f"\n## {name}（{min(limit, len(found))} / {len(found)} 件）")
            print("\n".join(found[:limit]))


def load(spec):
    if Path(spec).is_file():
        return Path(spec).read_text(encoding="utf-8")
    rev, sep, path = spec.partition(":")
    if sep and rev and not rev.startswith("-"):
        if not path.startswith(("./", "../", "/")):
            path = "./" + path  # 今いるディレクトリからの相対パスとして扱う
        r = subprocess.run(["git", "show", f"{rev}:{path}"], capture_output=True, text=True, encoding="utf-8")
        if r.returncode == 0:
            return r.stdout
    print(f"読めない: {spec}", file=sys.stderr)
    sys.exit(2)


def facts(text):
    prose, code = split_code(text, drop_comments=False)
    comment = re.compile(r"(^|\s+)(#|//)\s.*$")
    # コード中のコメントは言い換えてよいので本文として扱い、数値などだけを照合する
    prose += [m.group(0) for m in map(comment.search, code) if m]
    body = "\n".join(re.sub(r"^(\s*)\d+\.\s", r"\1", s) for s in prose)
    out = {"コードブロック": Counter(comment.sub("", c).strip() for c in code)}
    out["コードブロック"].pop("", None)
    out["インラインコード"] = Counter(m.group(2).strip() for m in re.finditer(r"(`+)(.+?)\1", body))
    body = re.sub(r"(`+).+?\1", " ", body)
    url = re.compile(r"https?://[^\s)>」』）、。]+")
    out["URL"] = Counter(url.findall(body))
    body = unicodedata.normalize("NFKC", re.sub(r"\]\([^)]*\)", "]", url.sub(" ", body)))
    out["数値"] = Counter(n.replace(",", "") for n in re.findall(r"\d+(?:[.,:/-]\d+)*", body))
    return out


def compare(old, new):
    a, b = facts(load(old)), facts(load(new))
    diff = False
    for kind in a:
        for label, d in (("元にだけある", a[kind] - b[kind]), ("新にだけある", b[kind] - a[kind])):
            for item, n in sorted(d.items()):
                diff = True
                print(f"{kind}  {label}  {item}" + (f"  ×{n}" if n > 1 else ""))
    print("差分あり。意図した変更かどうかを確認する" if diff else "差分なし（数値・コード・URL）")
    return 1 if diff else 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    m = sub.add_parser("measure", help="文体の特徴を数える")
    m.add_argument("--lines", type=int, default=10, help="特徴ごとに表示する行数（既定 10）")
    m.add_argument("paths", nargs="+")
    c = sub.add_parser("compare", help="書き換え前後の数値・コード・URL を照合する")
    c.add_argument("old")
    c.add_argument("new")
    args = ap.parse_args()
    if args.cmd == "measure":
        measure(args.paths, args.lines)
        return 0
    return compare(args.old, args.new)


if __name__ == "__main__":
    sys.exit(main())
