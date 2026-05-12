---
name: daily-hotnews
description: >
  全网热点聚合 + AI 打分 + 短视频选题生成。
  抓取 DailyHotApi（微博/知乎/B站）、HackerNews、Reddit、RSS 等
  8+ 来源的 24 小时内热点，用 MiniMax 打分筛选，
  生成 Top 10 带角度/关键词/建议时长的结构化选题卡。
  脚本会**直接通过飞书 webhook 推送完整报告到群**，agent 只需回复简短状态。
  Triggers on: "选题", "今日选题", "热榜", "hot", "AI 选题",
  "美国新闻", "世界新闻", "world news", or anything about trending news.
---

## Execution

```
exec: bash <path-to-this-skill>/scripts/run.sh "{user_message}"
```

Required env vars:
- `FEISHU_WEBHOOK_URL` — Feishu group bot webhook URL (or stored under `env` in `~/.openclaw/openclaw.json`)
- `MINIMAX_API_KEY` — MiniMax API key for scoring

Optional:
- `DAILY_HOTNEWS_STATE_DIR` — where to keep the 24h dedup memory (default `~/.openclaw/state/daily-hotnews/`)
- `DAILY_HOTNEWS_OUTPUT_DIR` — where to archive scored topic JSON (default `~/.openclaw/state/daily-hotnews/output/`)
- `SCOUT_BACKEND` — `minimax` (default) or `ollama` for local LLM
- `OLLAMA_URL`, `OLLAMA_MODEL` — if using Ollama

## Return

把脚本 stdout **原样**返回给用户。stdout 通常只有一行（类似 `✅ 已推送 Top 10 条选题到群组`），因为完整报告已经通过 webhook 直接发到群里了。

不要补充、翻译、解释。就那一行。
