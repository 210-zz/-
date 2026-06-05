"""
AI OmniHub 文档智能 (OCR) 路由
"""
from fastapi import APIRouter, UploadFile, File
from datetime import datetime
from typing import Optional
from models.schemas import APIResponse
from services.ai_engine import ai_engine
import database as db

router = APIRouter(prefix="/api/ocr", tags=["文档智能"])


@router.post("/analyze")
async def analyze_text(text: str, filename: Optional[str] = None):
    """分析文本内容（摘要+关键词）"""
    # 生成摘要
    summary_prompt = f"""请对以下文本进行智能分析：
1. 生成一段100字以内的摘要
2. 提取5个关键词

文本内容：
{text[:3000]}

请按以下JSON格式输出：
{{"summary": "摘要内容", "keywords": ["关键词1", "关键词2", ...]}}"""

    result = await ai_engine.generate(summary_prompt, temperature=0.3)

    # 尝试解析JSON
    import json
    try:
        if "```" in result:
            json_part = result.split("```")[1]
            if json_part.startswith("json"):
                json_part = json_part[4:]
            parsed = json.loads(json_part.strip())
        else:
            parsed = json.loads(result.strip())
        summary = parsed.get("summary", text[:100])
        keywords = parsed.get("keywords", [])
    except (json.JSONDecodeError, IndexError):
        summary = text[:150] + "..."
        keywords = ["文档", "分析", "AI", "内容", "处理"]

    # 保存到数据库
    doc_id = db.save_document(
        filename=filename or "未命名文档",
        original_text=text,
        summary=summary,
        keywords=keywords,
        language="zh"
    )

    return APIResponse(data={
        "id": doc_id,
        "filename": filename,
        "original_length": len(text),
        "summary": summary,
        "keywords": keywords,
        "analyzed_at": datetime.now().isoformat()
    })


@router.post("/upload")
async def upload_document(file: UploadFile = File(...)):
    """上传并分析文档"""
    content = await file.read()

    # 尝试解码文本
    text = None
    for encoding in ["utf-8", "gbk", "gb2312", "latin-1"]:
        try:
            text = content.decode(encoding)
            break
        except UnicodeDecodeError:
            continue

    if not text:
        return APIResponse(success=False, message="无法解码文件内容")

    # 分析内容
    return await analyze_text(text, filename=file.filename)


@router.get("/history")
async def get_document_history(limit: int = 20):
    """获取文档分析历史"""
    documents = db.get_documents(limit)
    return APIResponse(data=documents)
