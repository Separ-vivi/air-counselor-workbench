#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_DIR"

# Python 依赖
pip install -r backend/requirements.txt >/dev/null 2>&1 || true

# 前端依赖 + 构建
cd frontend
pnpm install
pnpm run build