"""
AI OmniHub 工作流路由
"""
from fastapi import APIRouter
from datetime import datetime
import uuid
import json
from models.schemas import APIResponse, Workflow
from services.ai_engine import ai_engine
import database as db

router = APIRouter(prefix="/api/workflow", tags=["工作流"])


@router.post("/save")
async def save_workflow(workflow: Workflow):
    """保存工作流"""
    wf_id = workflow.id or str(uuid.uuid4())[:8]
    db.save_workflow(
        workflow_id=wf_id,
        name=workflow.name,
        description=workflow.description or "",
        nodes=[n.dict() for n in workflow.nodes],
        connections=[c.dict() for c in workflow.connections]
    )
    return APIResponse(data={"id": wf_id, "message": "工作流已保存"})


@router.get("/list")
async def list_workflows():
    """获取工作流列表"""
    workflows = db.get_workflows()
    return APIResponse(data=workflows)


@router.get("/{workflow_id}")
async def get_workflow(workflow_id: str):
    """获取工作流详情"""
    wf = db.get_workflow(workflow_id)
    if not wf:
        return APIResponse(success=False, message="工作流不存在")
    return APIResponse(data=wf)


@router.delete("/{workflow_id}")
async def delete_workflow(workflow_id: str):
    """删除工作流"""
    db.delete_workflow(workflow_id)
    return APIResponse(message="工作流已删除")


@router.post("/run")
async def run_workflow(workflow_id: str, input_data: dict = {}):
    """执行工作流"""
    wf = db.get_workflow(workflow_id)
    if not wf:
        return APIResponse(success=False, message="工作流不存在")

    # 模拟工作流执行
    nodes = wf.get("nodes", [])
    connections = wf.get("connections", [])
    results = []

    current_data = input_data

    for node in nodes:
        node_type = node.get("type", "")
        node_label = node.get("label", "")
        node_config = node.get("config", {})

        if node_type == "input":
            result = {"node": node_label, "type": "input", "data": current_data}
        elif node_type == "ai_generate":
            prompt = node_config.get("prompt", "").format(**current_data) if current_data else node_config.get("prompt", "")
            ai_result = await ai_engine.generate(prompt)
            current_data["generated_text"] = ai_result
            result = {"node": node_label, "type": "ai_generate", "data": {"generated": ai_result[:200] + "..."}}
        elif node_type == "transform":
            transform_type = node_config.get("transform_type", "uppercase")
            text = current_data.get("generated_text", current_data.get("text", ""))
            if transform_type == "uppercase":
                current_data["text"] = text.upper()
            elif transform_type == "lowercase":
                current_data["text"] = text.lower()
            elif transform_type == "json":
                current_data["text"] = json.dumps(current_data, ensure_ascii=False)
            result = {"node": node_label, "type": "transform", "data": current_data}
        elif node_type == "output":
            result = {"node": node_label, "type": "output", "data": current_data}
        else:
            result = {"node": node_label, "type": node_type, "data": current_data}

        results.append(result)

    return APIResponse(data={
        "workflow_id": workflow_id,
        "status": "completed",
        "steps": results,
        "final_output": current_data,
        "executed_at": datetime.now().isoformat()
    })


# 预设工作流模板
@router.get("/templates/list")
async def get_workflow_templates():
    """获取工作流模板"""
    templates = [
        {
            "id": "content-pipeline",
            "name": "内容创作流水线",
            "description": "输入主题 → AI生成文章 → 润色优化 → 输出",
            "nodes": [
                {"id": "in1", "type": "input", "label": "输入主题", "config": {}, "position": {"x": 50, "y": 200}},
                {"id": "ai1", "type": "ai_generate", "label": "AI生成初稿", "config": {"prompt": "写一篇关于{topic}的深度文章"}, "position": {"x": 250, "y": 200}},
                {"id": "t1", "type": "transform", "label": "格式优化", "config": {"transform_type": "format"}, "position": {"x": 450, "y": 200}},
                {"id": "out1", "type": "output", "label": "输出结果", "config": {}, "position": {"x": 650, "y": 200}},
            ],
            "connections": [
                {"source_id": "in1", "target_id": "ai1"},
                {"source_id": "ai1", "target_id": "t1"},
                {"source_id": "t1", "target_id": "out1"},
            ]
        },
        {
            "id": "data-enrichment",
            "name": "数据增强流水线",
            "description": "数据采集 → AI分析 → 知识提取 → 结构化输出",
            "nodes": [
                {"id": "in1", "type": "input", "label": "数据源", "config": {}, "position": {"x": 50, "y": 200}},
                {"id": "ai1", "type": "ai_generate", "label": "AI分析", "config": {"prompt": "分析以下数据的关键信息：{data}"}, "position": {"x": 250, "y": 200}},
                {"id": "t1", "type": "transform", "label": "JSON格式化", "config": {"transform_type": "json"}, "position": {"x": 450, "y": 200}},
                {"id": "out1", "type": "output", "label": "结构化数据", "config": {}, "position": {"x": 650, "y": 200}},
            ],
            "connections": [
                {"source_id": "in1", "target_id": "ai1"},
                {"source_id": "ai1", "target_id": "t1"},
                {"source_id": "t1", "target_id": "out1"},
            ]
        }
    ]
    return APIResponse(data=templates)
