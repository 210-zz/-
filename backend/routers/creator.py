"""
AI OmniHub AI创作路由
"""
from fastapi import APIRouter
from datetime import datetime
from typing import Optional
from models.schemas import APIResponse, CreatorRequest, CreatorResponse, ContentType
from services.ai_engine import ai_engine
import database as db

router = APIRouter(prefix="/api/creator", tags=["AI创作"])

# 创作类型描述
TYPE_DESCRIPTIONS = {
    ContentType.ARTICLE: "深度长文",
    ContentType.SHORT_VIDEO: "短视频脚本",
    ContentType.CODE: "代码生成",
    ContentType.MARKETING: "营销文案",
    ContentType.STORY: "创意故事",
    ContentType.ACADEMIC: "学术论文",
    ContentType.XIAOHONGSHU: "小红书文案",
    ContentType.DOUYIN: "抖音文案",
}

SYSTEM_PROMPTS = {
    ContentType.ARTICLE: "你是一位资深科技博主，擅长撰写深度分析文章。文章结构清晰，论据充分，语言专业但不晦涩。",
    ContentType.SHORT_VIDEO: "你是一位短视频编剧专家，擅长60秒竖屏脚本创作。节奏紧凑，画面感强，适合快剪辑风格。",
    ContentType.CODE: "你是一位高级Python工程师，写出的代码结构清晰、注释完善、遵循最佳实践。包含类型注解和文档字符串。",
    ContentType.MARKETING: "你是一位全渠道营销文案专家，精通小红书、抖音、微信公众号等平台的内容风格。文案有感染力，能引发行动。",
    ContentType.STORY: "你是一位科幻/科技小说作家，擅长将技术概念融入引人入胜的故事情节中。文笔优美，悬念感强。",
    ContentType.ACADEMIC: "你是一位学术写作专家，熟悉IEEE/ACM格式规范。论文结构严谨，引用规范，论述逻辑性强。",
    ContentType.XIAOHONGSHU: "你是小红书爆款文案写手，精通种草文风格。用emoji增加可读性，语气亲切，善于制造紧迫感。",
    ContentType.DOUYIN: "你是抖音短视频文案策划，擅长黄金3秒开头、反转、钩子技巧。文案口语化、节奏快。",
}


@router.post("/generate")
async def generate_content(req: CreatorRequest):
    """AI内容生成"""
    # 构建提示词
    type_desc = TYPE_DESCRIPTIONS.get(req.content_type, "通用内容")
    system_prompt = SYSTEM_PROMPTS.get(req.content_type, "你是一位专业的AI内容创作者。")

    prompt = f"""请为以下主题创作{type_desc}内容：

主题：{req.topic}
风格：{req.style}
语言：{'中文' if req.language == 'zh' else '英文'}
长度：{'短 (300字以内)' if req.length == 'short' else '中等 (800-1500字)' if req.length == 'medium' else '长 (2000字以上)'}
{f'额外要求：{req.extra_instructions}' if req.extra_instructions else ''}

请直接输出内容，不要添加额外说明。"""

    # 生成内容
    content = await ai_engine.generate(prompt, system_prompt, temperature=0.8)

    # 提取标题
    title = req.topic
    for line in content.split("\n")[:5]:
        line = line.strip()
        if line.startswith("#"):
            title = line.lstrip("#").strip()
            break
        elif line.startswith("🎬") or line.startswith("📢"):
            title = line
            break

    # 保存到数据库
    word_count = len(content)
    creation_id = db.save_creation(
        content_type=req.content_type.value,
        topic=req.topic,
        title=title,
        content=content,
        style=req.style or "professional",
        word_count=word_count,
        metadata={"language": req.language, "length": req.length}
    )

    return APIResponse(data={
        "id": creation_id,
        "title": title,
        "content": content,
        "content_type": req.content_type.value,
        "content_type_name": type_desc,
        "word_count": word_count,
        "generated_at": datetime.now().isoformat()
    })


@router.get("/types")
async def get_content_types():
    """获取所有创作类型"""
    types = [{"id": t.value, "name": TYPE_DESCRIPTIONS[t]} for t in ContentType]
    return APIResponse(data=types)


@router.get("/history")
async def get_creation_history(content_type: Optional[str] = None, limit: int = 20):
    """获取创作历史"""
    creations = db.get_creations(content_type, limit)
    return APIResponse(data=creations)
