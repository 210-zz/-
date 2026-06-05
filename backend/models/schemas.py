"""
AI OmniHub 数据模型
"""
from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum


# ========== 热榜模块 ==========
class TrendingItem(BaseModel):
    source: str
    title: str
    url: Optional[str] = None
    description: Optional[str] = None
    score: Optional[int] = None
    author: Optional[str] = None
    tags: List[str] = []
    fetched_at: datetime = Field(default_factory=datetime.now)


class TrendingResponse(BaseModel):
    source: str
    source_name: str
    icon: str
    items: List[TrendingItem]
    updated_at: datetime


# ========== AI 创作模块 ==========
class ContentType(str, Enum):
    ARTICLE = "article"
    SHORT_VIDEO = "short_video"
    CODE = "code"
    MARKETING = "marketing"
    STORY = "story"
    ACADEMIC = "academic"
    XIAOHONGSHU = "xiaohongshu"
    DOUYIN = "douyin"


class CreatorRequest(BaseModel):
    content_type: ContentType
    topic: str
    style: Optional[str] = "professional"
    language: str = "zh"
    length: str = "medium"  # short / medium / long
    extra_instructions: Optional[str] = None


class CreatorResponse(BaseModel):
    title: str
    content: str
    content_type: ContentType
    word_count: int
    generated_at: datetime
    metadata: Dict[str, Any] = {}


# ========== 知识图谱模块 ==========
class GraphNode(BaseModel):
    id: str
    label: str
    group: Optional[str] = None
    size: Optional[int] = 10
    color: Optional[str] = None
    metadata: Dict[str, Any] = {}


class GraphEdge(BaseModel):
    source: str
    target: str
    label: Optional[str] = None
    weight: float = 1.0


class KnowledgeGraph(BaseModel):
    nodes: List[GraphNode]
    edges: List[GraphEdge]
    title: str
    description: Optional[str] = None


class GraphBuildRequest(BaseModel):
    topic: str
    depth: int = Field(default=2, ge=1, le=4)
    max_nodes: int = Field(default=50, ge=5, le=200)


# ========== 工作流模块 ==========
class WorkflowNodeType(str, Enum):
    INPUT = "input"
    AI_GENERATE = "ai_generate"
    TRANSFORM = "transform"
    CONDITION = "condition"
    OUTPUT = "output"
    WEBHOOK = "webhook"
    DELAY = "delay"


class WorkflowNode(BaseModel):
    id: str
    type: WorkflowNodeType
    label: str
    config: Dict[str, Any] = {}
    position: Dict[str, float] = {"x": 0, "y": 0}


class WorkflowConnection(BaseModel):
    source_id: str
    target_id: str
    source_port: str = "out"
    target_port: str = "in"


class Workflow(BaseModel):
    id: Optional[str] = None
    name: str
    description: Optional[str] = None
    nodes: List[WorkflowNode] = []
    connections: List[WorkflowConnection] = []
    enabled: bool = True
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None


class WorkflowRunRequest(BaseModel):
    workflow_id: str
    input_data: Dict[str, Any] = {}


# ========== 文档智能 (OCR) 模块 ==========
class OCRResult(BaseModel):
    text: str
    confidence: float
    language: Optional[str] = None
    blocks: List[Dict[str, Any]] = []


class DocumentSummary(BaseModel):
    original_text: str
    summary: str
    keywords: List[str] = []
    language: str = "zh"


# ========== 通用 ==========
class APIResponse(BaseModel):
    success: bool = True
    message: str = "ok"
    data: Any = None


class PaginatedResponse(BaseModel):
    items: List[Any]
    total: int
    page: int = 1
    page_size: int = 20
