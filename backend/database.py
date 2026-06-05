"""
AI OmniHub 数据库层 (SQLite)
"""
import sqlite3
import json
from datetime import datetime
from pathlib import Path
from typing import Optional, List, Dict, Any
from config import DB_PATH


def get_db() -> sqlite3.Connection:
    conn = sqlite3.connect(str(DB_PATH))
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA journal_mode=WAL")
    conn.execute("PRAGMA foreign_keys=ON")
    return conn


def init_db():
    """初始化数据库表"""
    conn = get_db()
    cursor = conn.cursor()

    # 热榜缓存
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS trending_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            source TEXT NOT NULL,
            data TEXT NOT NULL,
            fetched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    """)

    # AI创作历史
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS creations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            content_type TEXT NOT NULL,
            topic TEXT NOT NULL,
            title TEXT,
            content TEXT NOT NULL,
            style TEXT DEFAULT 'professional',
            word_count INTEGER DEFAULT 0,
            metadata TEXT DEFAULT '{}',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    """)

    # 知识图谱
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS knowledge_graphs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            nodes TEXT NOT NULL DEFAULT '[]',
            edges TEXT NOT NULL DEFAULT '[]',
            topic TEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    """)

    # 工作流
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS workflows (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT,
            nodes TEXT NOT NULL DEFAULT '[]',
            connections TEXT NOT NULL DEFAULT '[]',
            enabled INTEGER DEFAULT 1,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    """)

    # 工作流运行记录
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS workflow_runs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            workflow_id TEXT NOT NULL,
            input_data TEXT DEFAULT '{}',
            output_data TEXT DEFAULT '{}',
            status TEXT DEFAULT 'pending',
            started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            finished_at TIMESTAMP,
            FOREIGN KEY (workflow_id) REFERENCES workflows(id)
        )
    """)

    # 文档OCR记录
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS documents (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            filename TEXT,
            original_text TEXT,
            summary TEXT,
            keywords TEXT DEFAULT '[]',
            language TEXT DEFAULT 'zh',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    """)

    conn.commit()
    conn.close()


# ========== CRUD 操作 ==========

def save_trending(source: str, data: list):
    conn = get_db()
    conn.execute(
        "INSERT INTO trending_cache (source, data) VALUES (?, ?)",
        (source, json.dumps(data, ensure_ascii=False))
    )
    conn.commit()
    conn.close()


def get_latest_trending(source: str) -> Optional[dict]:
    conn = get_db()
    row = conn.execute(
        "SELECT data, fetched_at FROM trending_cache WHERE source = ? ORDER BY fetched_at DESC LIMIT 1",
        (source,)
    ).fetchone()
    conn.close()
    if row:
        return {"data": json.loads(row["data"]), "fetched_at": row["fetched_at"]}
    return None


def save_creation(content_type: str, topic: str, title: str, content: str,
                  style: str, word_count: int, metadata: dict) -> int:
    conn = get_db()
    cursor = conn.execute(
        "INSERT INTO creations (content_type, topic, title, content, style, word_count, metadata) VALUES (?, ?, ?, ?, ?, ?, ?)",
        (content_type, topic, title, content, style, word_count, json.dumps(metadata, ensure_ascii=False))
    )
    conn.commit()
    last_id = cursor.lastrowid
    conn.close()
    return last_id


def get_creations(content_type: Optional[str] = None, limit: int = 20) -> list:
    conn = get_db()
    if content_type:
        rows = conn.execute(
            "SELECT * FROM creations WHERE content_type = ? ORDER BY created_at DESC LIMIT ?",
            (content_type, limit)
        ).fetchall()
    else:
        rows = conn.execute(
            "SELECT * FROM creations ORDER BY created_at DESC LIMIT ?",
            (limit,)
        ).fetchall()
    conn.close()
    return [dict(r) for r in rows]


def save_graph(title: str, description: str, nodes: list, edges: list, topic: str) -> int:
    conn = get_db()
    cursor = conn.execute(
        "INSERT INTO knowledge_graphs (title, description, nodes, edges, topic) VALUES (?, ?, ?, ?, ?)",
        (title, description, json.dumps(nodes, ensure_ascii=False), json.dumps(edges, ensure_ascii=False), topic)
    )
    conn.commit()
    last_id = cursor.lastrowid
    conn.close()
    return last_id


def get_graphs(limit: int = 20) -> list:
    conn = get_db()
    rows = conn.execute(
        "SELECT * FROM knowledge_graphs ORDER BY created_at DESC LIMIT ?",
        (limit,)
    ).fetchall()
    conn.close()
    return [dict(r) for r in rows]


def save_workflow(workflow_id: str, name: str, description: str,
                  nodes: list, connections: list) -> str:
    conn = get_db()
    conn.execute(
        """INSERT OR REPLACE INTO workflows (id, name, description, nodes, connections, updated_at)
           VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP)""",
        (workflow_id, name, description, json.dumps(nodes, ensure_ascii=False),
         json.dumps(connections, ensure_ascii=False))
    )
    conn.commit()
    conn.close()
    return workflow_id


def get_workflows() -> list:
    conn = get_db()
    rows = conn.execute("SELECT * FROM workflows ORDER BY updated_at DESC").fetchall()
    conn.close()
    results = []
    for r in rows:
        d = dict(r)
        d["nodes"] = json.loads(d["nodes"])
        d["connections"] = json.loads(d["connections"])
        results.append(d)
    return results


def get_workflow(workflow_id: str) -> Optional[dict]:
    conn = get_db()
    row = conn.execute("SELECT * FROM workflows WHERE id = ?", (workflow_id,)).fetchone()
    conn.close()
    if row:
        d = dict(row)
        d["nodes"] = json.loads(d["nodes"])
        d["connections"] = json.loads(d["connections"])
        return d
    return None


def delete_workflow(workflow_id: str):
    conn = get_db()
    conn.execute("DELETE FROM workflows WHERE id = ?", (workflow_id,))
    conn.commit()
    conn.close()


def save_document(filename: str, original_text: str, summary: str,
                  keywords: list, language: str) -> int:
    conn = get_db()
    cursor = conn.execute(
        "INSERT INTO documents (filename, original_text, summary, keywords, language) VALUES (?, ?, ?, ?, ?)",
        (filename, original_text, summary, json.dumps(keywords, ensure_ascii=False), language)
    )
    conn.commit()
    last_id = cursor.lastrowid
    conn.close()
    return last_id


def get_documents(limit: int = 20) -> list:
    conn = get_db()
    rows = conn.execute(
        "SELECT * FROM documents ORDER BY created_at DESC LIMIT ?",
        (limit,)
    ).fetchall()
    conn.close()
    return [dict(r) for r in rows]
