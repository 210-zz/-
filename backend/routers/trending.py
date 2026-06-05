"""
AI OmniHub 热榜路由
"""
from fastapi import APIRouter, Query
from typing import Optional
from datetime import datetime
from models.schemas import APIResponse, TrendingResponse
from services.crawler import crawler
from config import TRENDING_SOURCES
import database as db

router = APIRouter(prefix="/api/trending", tags=["热榜"])


@router.get("/sources")
async def get_sources():
    """获取所有热榜源"""
    sources = []
    for key, cfg in TRENDING_SOURCES.items():
        sources.append({
            "id": key,
            "name": cfg["name"],
            "icon": cfg["icon"],
            "color": cfg["color"]
        })
    return APIResponse(data=sources)


@router.get("/{source}")
async def get_trending(source: str, force_refresh: bool = False):
    """获取指定源的热榜数据"""
    if source not in TRENDING_SOURCES:
        return APIResponse(success=False, message=f"未知源: {source}", data=None)

    # 检查缓存（5分钟内不重复抓取）
    if not force_refresh:
        cached = db.get_latest_trending(source)
        if cached:
            from datetime import timedelta
            fetched = datetime.fromisoformat(cached["fetched_at"])
            if datetime.now() - fetched < timedelta(minutes=5):
                return APIResponse(data={
                    "source": source,
                    "source_name": TRENDING_SOURCES[source]["name"],
                    "icon": TRENDING_SOURCES[source]["icon"],
                    "items": cached["data"],
                    "updated_at": cached["fetched_at"]
                })

    # 抓取新数据
    items = await crawler.fetch_source(source)

    # 保存到数据库
    db.save_trending(source, items)

    return APIResponse(data={
        "source": source,
        "source_name": TRENDING_SOURCES[source]["name"],
        "icon": TRENDING_SOURCES[source]["icon"],
        "items": items,
        "updated_at": datetime.now().isoformat()
    })


@router.get("/")
async def get_all_trending():
    """获取所有源的热榜数据"""
    all_data = []
    for source in TRENDING_SOURCES:
        items = await crawler.fetch_source(source)
        db.save_trending(source, items)
        all_data.append({
            "source": source,
            "source_name": TRENDING_SOURCES[source]["name"],
            "icon": TRENDING_SOURCES[source]["icon"],
            "items": items[:10],  # 每源取前10
            "updated_at": datetime.now().isoformat()
        })
    return APIResponse(data=all_data)
