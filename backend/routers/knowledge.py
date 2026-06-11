"""
AI OmniHub 知识图谱路由
"""
from fastapi import APIRouter
from datetime import datetime
from models.schemas import APIResponse, GraphBuildRequest
from services.ai_engine import ai_engine
import database as db

router = APIRouter(prefix="/api/knowledge", tags=["知识图谱"])


@router.post("/build")
async def build_graph(req: GraphBuildRequest):
    """构建知识图谱"""
    graph_data = await ai_engine.build_knowledge_graph(req.topic, req.depth)

    # 限制节点数
    nodes = graph_data.get("nodes", [])[:req.max_nodes]
    edges = graph_data.get("edges", [])

    # 过滤无效边
    node_ids = {n["id"] for n in nodes}
    edges = [e for e in edges if e.get("source") in node_ids and e.get("target") in node_ids]

    # 保存到数据库
    graph_id = db.save_graph(
        title=f"{req.topic} Knowledge Graph",
        description=f"Knowledge network around {req.topic}",
        nodes=nodes,
        edges=edges,
        topic=req.topic
    )

    return APIResponse(data={
        "id": graph_id,
        "title": f"{req.topic} Knowledge Graph",
        "nodes": nodes,
        "edges": edges,
        "node_count": len(nodes),
        "edge_count": len(edges),
        "created_at": datetime.now().isoformat()
    })


@router.get("/list")
async def list_graphs(limit: int = 20):
    """获取图谱列表"""
    graphs = db.get_graphs(limit)
    # 不返回完整nodes/edges，只返回摘要
    summaries = []
    for g in graphs:
        nodes = g.get("nodes", [])
        if isinstance(nodes, str):
            import json
            nodes = json.loads(nodes)
        summaries.append({
            "id": g["id"],
            "title": g["title"],
            "description": g.get("description", ""),
            "topic": g.get("topic", ""),
            "node_count": len(nodes),
            "created_at": g["created_at"]
        })
    return APIResponse(data=summaries)


@router.get("/{graph_id}")
async def get_graph(graph_id: int):
    """获取图谱详情"""
    graphs = db.get_graphs(100)
    target = None
    for g in graphs:
        if g["id"] == graph_id:
            target = g
            break

    if not target:
        return APIResponse(success=False, message="图谱不存在")

    import json
    return APIResponse(data={
        "id": target["id"],
        "title": target["title"],
        "description": target.get("description", ""),
        "nodes": json.loads(target["nodes"]) if isinstance(target["nodes"], str) else target["nodes"],
        "edges": json.loads(target["edges"]) if isinstance(target["edges"], str) else target["edges"],
        "created_at": target["created_at"]
    })
