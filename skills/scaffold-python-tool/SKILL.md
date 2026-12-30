---
name: scaffold-python-tool
description: Python の CLI ツールやバックエンドサービスを新規に作るとき。「Python のツールを作る」「uv でプロジェクト初期化」等で使う。uv + ruff + mypy(strict) + pytest の構成で雛形を用意する（任意で FastAPI / SQLAlchemy / click）。土台は new-project-init を先に使う。
---

# Python ツール scaffold（uv + ruff + mypy + pytest）

src レイアウトの Python プロジェクトを雛形生成する。

## stack

- Python **3.12+**、パッケージ管理 **uv**、ビルド **hatchling**
- レイアウト: **src/**（`src/<pkg>/`）
- lint/format: **ruff**、型チェック: **mypy（strict）**、テスト: **pytest**（+`pytest-asyncio`）
- よく追加するもの: `click`(CLI) / `pydantic` / `fastapi`+`uvicorn` / `sqlalchemy`(async)+`alembic` / `httpx` / `pyyaml`

## 手順

1. **初期化**
   ```bash
   uv init --package --name <pkg> .   # src レイアウトのパッケージとして初期化
   ```
2. **依存を追加**（必要なものだけ）
   ```bash
   uv add pydantic click pyyaml httpx python-dotenv   # 例
   uv add fastapi "uvicorn[standard]"           # API を作るなら
   uv add sqlalchemy aiosqlite alembic          # DB を使うなら（PostgreSQL は asyncpg）
   uv add --dev ruff mypy pytest pytest-asyncio
   ```
3. **`pyproject.toml` に設定を追加する**
   ```toml
   [project.scripts]
   <pkg> = "<pkg>.cli:main"        # CLI なら

   [tool.ruff]
   target-version = "py312"
   src = ["src", "tests"]
   [tool.ruff.lint]
   select = ["E", "F", "W", "I", "UP", "B", "SIM", "TCH"]

   [tool.mypy]
   python_version = "3.12"
   strict = true
   packages = ["<pkg>"]
   mypy_path = "src"

   [tool.pytest.ini_options]
   testpaths = ["tests"]
   ```
4. **ディレクトリ。** `src/<pkg>/`（`cli.py`, `__init__.py` 等）、`tests/`。
5. **品質ゲートを設定する。**
   - 最初に、雛形が動作することを確認する最小のテストを 1 本追加する。テストが 1 本もないと、テストのコマンドが失敗で終了するためである。
   - `scripts/check.sh` がない場合は、下のコマンドを直接実行して確認する。
   - new-project-init が配置した `scripts/check.sh` の例の行を、次のコマンドに置き換えて実行し、合格することを確認する。new-project-init の設定がある場合は、`scripts/check.sh` を編集するたびに確認が表示される。CI・Stop hook・`pre-pr-checks` も同じスクリプトを実行する。ファイルを書き換える format や終了しない watch は含めない。チェックのたびに変更が混ざったり、処理が止まったりするためである。
   ```bash
   run format uv run ruff format --check .
   run lint uv run ruff check .
   run typecheck uv run mypy src/
   run test uv run pytest
   ```

## ルール・コツ

- **mypy は strict 前提**で書く。型注釈を最初から付ける。
- async コードのテストは `pytest-asyncio`。設定は `asyncio_mode = "auto"` が楽。
- DB マイグレーションには alembic を使う。`alembic init` の後、`alembic.ini` の `sqlalchemy.url` を設定/環境変数化する。
- 秘密情報は `.env`＋`python-dotenv` で読む。

## 完了条件

以下を全て満たしたら完了。**満たせない項目があれば、黙って省略せず理由を報告する。**

- [ ] src レイアウト（`src/<pkg>/`, `tests/`）で `uv sync` が通る
- [ ] pyproject に ruff / mypy(strict) / pytest の設定が入っている
- [ ] `scripts/check.sh` をこの stack のコマンドで埋め、実行して通った（無い場合は同じコマンドを直接実行して通った）
- [ ] CLI がある場合 `[project.scripts]` が定義されている
- [ ] `.env` はコミット対象外、`.env.example` のみ（実値なし）

## 補足

- 記載のバージョン・パッケージ構成は Skill 作成時点の目安。初期化時に最新安定版を確認して読み替える。
