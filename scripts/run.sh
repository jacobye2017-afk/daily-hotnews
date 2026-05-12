#!/usr/bin/env bash
# daily-hotnews skill entry point
# Usage: bash run.sh "<user message>"
#
# Required env vars:
#   FEISHU_WEBHOOK_URL   Feishu group bot webhook URL (or in ~/.openclaw/openclaw.json env block)
#   MINIMAX_API_KEY      MiniMax API key (or in openclaw.json env block)
#
# Optional:
#   DAILY_HOTNEWS_PYTHON       Path to python3 (default: $SKILL_DIR/venv/bin/python if it exists,
#                              else `python3` on PATH)
#   DAILY_HOTNEWS_STATE_DIR    Dedup state dir (default ~/.openclaw/state/daily-hotnews)
#   DAILY_HOTNEWS_OUTPUT_DIR   JSON archive dir (default ~/.openclaw/state/daily-hotnews/output)
#   SCOUT_BACKEND              "minimax" (default) or "ollama"

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"

# Resolve Python: explicit env var → bundled venv → system python3
if [[ -n "${DAILY_HOTNEWS_PYTHON:-}" ]]; then
  PYTHON="$DAILY_HOTNEWS_PYTHON"
elif [[ -x "$SKILL_DIR/venv/bin/python" ]]; then
  PYTHON="$SKILL_DIR/venv/bin/python"
else
  PYTHON="$(command -v python3 || true)"
fi

if [[ -z "$PYTHON" || ! -x "$PYTHON" ]]; then
  echo "❌ python3 not found." >&2
  echo "   Option 1: create venv with 'cd $SKILL_DIR && python3 -m venv venv && venv/bin/pip install -r requirements.txt'" >&2
  echo "   Option 2: set DAILY_HOTNEWS_PYTHON to a python3 binary with requests + feedparser installed" >&2
  exit 1
fi

MESSAGE="${1:-}"
cd "$SCRIPT_DIR"
exec "$PYTHON" main.py "$MESSAGE"
