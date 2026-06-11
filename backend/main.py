"""
AI OmniHub - 全能AI中枢工作站
主入口文件
"""
import uvicorn
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse
from pathlib import Path
from contextlib import asynccontextmanager

from config import HOST, PORT, DEBUG, CORS_ORIGINS
from database import init_db

# 导入路由
from routers import trending, creator, knowledge, workflow, ocr


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application lifecycle"""
    print("[START] AI OmniHub starting...")
    init_db()
    print("[OK] Database initialized")
    print(f"[OK] Server: http://localhost:{PORT}")
    print(f"[OK] API Docs: http://localhost:{PORT}/docs")
    yield
    print("[STOP] AI OmniHub stopped")


# 创建FastAPI应用
app = FastAPI(
    title="AI OmniHub",
    description="全能AI中枢工作站 - 集成热榜监控、AI创作、知识图谱、工作流引擎",
    version="1.0.0",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc"
)

# CORS中间件
app.add_middleware(
    CORSMiddleware,
    allow_origins=CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 注册路由
app.include_router(trending.router)
app.include_router(creator.router)
app.include_router(knowledge.router)
app.include_router(workflow.router)
app.include_router(ocr.router)

# 静态文件和前端
frontend_dir = Path(__file__).parent.parent / "frontend"
if frontend_dir.exists():
    app.mount("/static", StaticFiles(directory=str(frontend_dir)), name="static")


@app.get("/")
async def serve_frontend():
    """提供前端页面"""
    index_path = frontend_dir / "index.html"
    if index_path.exists():
        return FileResponse(str(index_path))
    return {"message": "AI OmniHub API v1.0.0", "docs": "/docs"}


@app.get("/api/health")
async def health_check():
    """健康检查"""
    return {
        "status": "healthy",
        "version": "1.0.0",
        "modules": ["trending", "creator", "knowledge", "workflow", "ocr"]
    }


@app.get("/api/stats")
async def get_stats():
    """获取系统统计"""
    import database as db
    return {
        "trending_sources": 6,
        "content_types": 8,
        "workflow_templates": 2,
    }


if __name__ == "__main__":
    uvicorn.run(
        "main:app",
        host=HOST,
        port=PORT,
        reload=False,
        log_level="info"
    )
