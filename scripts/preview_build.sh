#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_DIR"

# Python 依赖（系统已内置时 pip 会快速跳过）
pip install -r backend/requirements.txt >/dev/null 2>&1 || true

# 前端依赖 + 构建（产出 frontend/dist）
cd frontend
pnpm install
pnpm run build