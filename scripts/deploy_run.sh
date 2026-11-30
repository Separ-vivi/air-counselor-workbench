#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_DIR"

# 部署端口固定 5000
export DEPLOY_RUN_PORT="${DEPLOY_RUN_PORT:-5000}"

exec python3 backend/main.py