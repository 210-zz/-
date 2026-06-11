"""
AI OmniHub 配置管理
"""
import os
from pathlib import Path

# 项目根目录
BASE_DIR = Path(__file__).parent.parent
DATA_DIR = BASE_DIR / "data"
DATA_DIR.mkdir(exist_ok=True)

# 服务配置
HOST = os.getenv("OMNIHUB_HOST", "0.0.0.0")
PORT = int(os.getenv("OMNIHUB_PORT", "8000"))
DEBUG = os.getenv("OMNIHUB_DEBUG", "true").lower() == "true"

# 数据库
DB_PATH = DATA_DIR / "omnihub.db"

# AI 模型配置
AI_PROVIDER = os.getenv("AI_PROVIDER", "openai")  # openai / ollama / mock
OPENAI_API_KEY = os.getenv("OPENAI_API_KEY", "")
OPENAI_MODEL = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
OLLAMA_BASE_URL = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "llama3")

# 热榜源配置
TRENDING_SOURCES = {
    "github": {
        "name": "GitHub Trending",
        "url": "https://github.com/trending",
        "icon": "🐙",
        "color": "#333"
    },
    "hackernews": {
        "name": "Hacker News",
        "url": "https://news.ycombinator.com/",
        "icon": "🟧",
        "color": "#FF6600"
    },
    "zhihu": {
        "name": "知乎热榜",
        "url": "https://www.zhihu.com/hot",
        "icon": "🔵",
        "color": "#0066FF"
    },
    "weibo": {
        "name": "微博热搜",
        "url": "https://weibo.com/hot",
        "icon": "🔴",
        "color": "#E6162D"
    },
    "bilibili": {
        "name": "B站热门",
        "url": "https://www.bilibili.com/v/popular/all",
        "icon": "📺",
        "color": "#FB7299"
    },
    "v2ex": {
        "name": "V2EX",
        "url": "https://www.v2ex.com/?tab=hot",
        "icon": "💡",
        "color": "#333"
    }
}

# CORS 配置
CORS_ORIGINS = ["*"]
