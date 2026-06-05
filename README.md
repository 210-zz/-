# 🚀 AI OmniHub — 全能AI中枢工作站

> 2026年创新全栈项目 · 集成AI内容生成、热榜监控、知识图谱、工作流引擎

## 📋 项目概述

AI OmniHub 是一个一站式AI工作站，整合了当前最热门的AI能力：

| 模块 | 功能 | 热点来源 |
|------|------|----------|
| 🔥 热榜聚合 | 多平台热榜实时监控 (GitHub/HackerNews/知乎/微博) | 今日热榜 |
| ✍️ AI创作 | 文案/短视频脚本/代码一键生成 | MoneyPrinterTurbo |
| 📊 知识图谱 | 交互式知识图谱可视化 | Understand-Anything |
| 🔄 工作流引擎 | 可视化AI工作流编排 | Agent Governance |
| 📄 文档智能 | OCR识别+智能摘要 | GLM-OCR |
| 🎙️ 语音助手 | 实时语音对话 | Dograh Voice AI |

## 🏗️ 技术栈

- **前端**: Vue.js 3 + Tailwind CSS + ECharts + D3.js
- **后端**: Python FastAPI + SQLite + WebSocket
- **AI引擎**: 多模型适配 (OpenAI/本地模型/Ollama)
- **部署**: 一键启动脚本 (Windows/Linux/macOS)

## 🚀 快速开始

```bash
# 1. 安装依赖
cd backend && pip install -r requirements.txt

# 2. 启动后端
python main.py

# 3. 打开前端
# 浏览器访问 http://localhost:8000
```

## 📁 项目结构

```
AI-OmniHub/
├── backend/
│   ├── main.py              # FastAPI 入口
│   ├── requirements.txt     # Python 依赖
│   ├── config.py            # 配置管理
│   ├── database.py          # 数据库层
│   ├── routers/
│   │   ├── trending.py      # 热榜API
│   │   ├── creator.py       # AI创作API
│   │   ├── knowledge.py     # 知识图谱API
│   │   ├── workflow.py      # 工作流API
│   │   ├── ocr.py           # 文档智能API
│   │   └── voice.py         # 语音助手API
│   ├── services/
│   │   ├── ai_engine.py     # AI引擎服务
│   │   ├── crawler.py       # 热榜爬虫
│   │   ├── graph.py         # 图谱引擎
│   │   └── ocr_engine.py    # OCR引擎
│   └── models/
│       └── schemas.py       # 数据模型
├── frontend/
│   └── index.html           # 单页面应用
├── data/                    # 数据存储
├── start.bat                # Windows启动脚本
├── start.sh                 # Linux/macOS启动脚本
└── README.md
```

## 📊 API 文档

启动后访问: http://localhost:8000/docs (Swagger UI)

## 📜 License

MIT License © 2026 AI OmniHub
