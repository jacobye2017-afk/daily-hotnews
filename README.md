# daily-hotnews

> **Daily trending-news aggregator + AI scorer for [OpenClaw](https://github.com/openclaw-ai/openclaw).**
> Pulls hot items from 8+ sources (HackerNews, Reddit, RSS, Weibo, Zhihu, Bilibili...), scores
> them with an LLM, and pushes a ranked Top-N short-video topic card to your Feishu group.

[简体中文版](#中文文档) ↓

---

## What it does

- 📡 **Aggregates** trending items from the last 24h across 8+ sources in parallel
- 🤖 **Scores** each item with MiniMax (or local Ollama) — gives a "video-worthiness" rating + angles + keywords + suggested length
- 🔀 **Dedupes** — never pushes the same URL within 24h
- 📨 **Pushes** the ranked report directly to a Feishu group via webhook (auto-chunks if long)
- 🧭 **Direction-aware** — recognizes "美国新闻", "AI", "财经", "世界" etc. in the trigger message and filters

## Sources

| Source | Type | Notes |
|---|---|---|
| HackerNews | API | top stories |
| Reddit | API | r/all, r/technology, r/worldnews |
| RSS | feedparser | BBC, CNN, TechCrunch, etc. |
| DailyHotApi | Public API | Weibo / Zhihu / Bilibili / Douban |

## Trigger keywords

The skill key-matches the user message; works on:
- `选题` / `今日选题` / `热榜`
- `AI 选题` / `美国新闻` / `世界新闻` / `财经`
- `world news` / `hot` / `top 10`

Adjust thresholds in `scripts/main.py:detect_direction()`.

## Prerequisites

- Python 3.10+
- [OpenClaw](https://github.com/openclaw-ai/openclaw) installed
- MiniMax API key (or local Ollama with a 30B+ model)
- Feishu (Lark) **group bot** webhook URL — get one by adding a custom bot to your group

## Install

```bash
# 1. Clone into your OpenClaw skills directory
cd ~/.openclaw/workspace-<your-agent>/skills/
git clone <this-repo-url> daily-hotnews

# 2. Create venv + install deps
cd daily-hotnews
python3 -m venv venv
venv/bin/pip install -r requirements.txt

# 3. Make run.sh executable
chmod +x scripts/run.sh
```

## Configure

Set these environment variables (in your shell, OpenClaw's `env` block, or a wrapper script):

| Env var | Required | What it is |
|---|---|---|
| `FEISHU_WEBHOOK_URL` | yes | Feishu group bot webhook URL |
| `MINIMAX_API_KEY` | yes (unless using Ollama) | MiniMax API key |
| `SCOUT_BACKEND` | no | `minimax` (default) or `ollama` |
| `OLLAMA_URL` | no | default `http://127.0.0.1:11434` |
| `OLLAMA_MODEL` | no | default `qwen3.5:35b-a3b` |
| `DAILY_HOTNEWS_STATE_DIR` | no | dedup state dir (default `~/.openclaw/state/daily-hotnews`) |
| `DAILY_HOTNEWS_OUTPUT_DIR` | no | JSON archive dir |
| `DAILY_HOTNEWS_PYTHON` | no | path to python3 (otherwise uses bundled venv or PATH) |

You can put `FEISHU_WEBHOOK_URL` and `MINIMAX_API_KEY` in `~/.openclaw/openclaw.json` under `env`,
they'll be picked up automatically.

## Usage

### From your OpenClaw agent

Add to your agent's `SOUL.md`:

```markdown
触发 "选题" / "hot" / "热榜" / "today" → bash skills/daily-hotnews/scripts/run.sh "{message}"
```

The script pushes the full report via webhook directly to your Feishu group, and only echoes a
one-line status back to stdout. Have the agent return that one line as-is — don't paraphrase.

### From CLI / cron

```bash
# Manual
bash scripts/run.sh "today's top 10 AI"

# Cron — daily push at 09:00
0 9 * * * bash /PATH/TO/daily-hotnews/scripts/run.sh "热榜" >> /tmp/hotnews.log 2>&1
```

See `cron.example` for a copy-pasteable version.

## File layout

```
daily-hotnews/
├── README.md
├── SKILL.md
├── LICENSE
├── requirements.txt
├── cron.example
└── scripts/
    ├── run.sh
    ├── main.py            ← entry: route message → aggregate → score → format → push
    ├── aggregator.py      ← parallel-fetches all sources
    ├── scorer.py          ← MiniMax / Ollama batch scoring
    ├── formatter.py       ← rank + markdown report + JSON archive
    ├── feishu_webhook.py  ← Feishu push (with auto-chunking)
    ├── dedup.py           ← 24h URL memory
    └── sources/
        ├── dailyhot.py    ← DailyHotApi (微博/知乎/B站/豆瓣...)
        ├── hackernews.py
        ├── reddit.py
        └── rss.py         ← BBC/CNN/TechCrunch/...
```

## Output format

The Feishu push looks like:

```
🆕 本次新上榜 8 条（24h 内已推过 12 条已过滤）

# 今日选题 Top 10  (美国方向 · 2026-05-12 08:00)

1. 🔥🔥🔥 [HN 评分 9/10] OpenAI launches GPT-5 ...
   👉 角度: 对比 GPT-4 升级，看 enterprise 反应
   🔑 关键词: openai, gpt-5, enterprise AI
   ⏱ 建议时长: 3-5 min
   🔗 https://news.ycombinator.com/item?id=...

2. ...
```

## License

MIT.

---

## 中文文档

### 这是什么

为 [OpenClaw](https://github.com/openclaw-ai/openclaw) 写的"短视频选题助手" skill.

- 并行抓 8+ 来源近 24 小时的热点 (HN, Reddit, RSS, 微博, 知乎, B 站...)
- 用 MiniMax (或本地 Ollama) 打分 + 生成视频角度/关键词/建议时长
- 24 小时内同一 URL 不重复推
- 直接通过飞书群机器人 webhook 把 Top-N 选题卡推到群里

### 安装

```bash
# 1. 克隆到 OpenClaw skills 目录
cd ~/.openclaw/workspace-<agent>/skills/
git clone <repo-url> daily-hotnews

# 2. 装依赖
cd daily-hotnews
python3 -m venv venv
venv/bin/pip install -r requirements.txt
chmod +x scripts/run.sh
```

### 配环境变量

| 变量 | 必填 | 说明 |
|---|---|---|
| `FEISHU_WEBHOOK_URL` | 是 | 飞书群机器人 webhook (群里加"自定义机器人"获得) |
| `MINIMAX_API_KEY` | 是 (除非用 Ollama) | MiniMax API key |
| `SCOUT_BACKEND` | 否 | `minimax` (默认) 或 `ollama` |
| `OLLAMA_URL` | 否 | 默认 `http://127.0.0.1:11434` |
| `OLLAMA_MODEL` | 否 | 默认 `qwen3.5:35b-a3b` |
| `DAILY_HOTNEWS_STATE_DIR` | 否 | 24h 去重 state 目录 |

也可以把 `FEISHU_WEBHOOK_URL` 和 `MINIMAX_API_KEY` 写到 `~/.openclaw/openclaw.json` 的 `env` 块里, 自动读.

### 触发关键词

agent 的 SOUL.md 里加:

```
"选题" / "热榜" / "AI 选题" / "美国新闻" → bash skills/daily-hotnews/scripts/run.sh "{message}"
```

skill 会自动从 user 消息里识别方向 (美国/世界/AI/财经/中国) 和 top N.

### 推荐 cron

```cron
# 每早 9 点推一次
0 9 * * * bash /PATH/TO/daily-hotnews/scripts/run.sh "热榜"
```

### License

MIT.
