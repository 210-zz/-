#!/bin/bash
echo ""
echo "  ╔══════════════════════════════════════════════╗"
echo "  ║     🚀 AI OmniHub — 全能AI中枢工作站       ║"
echo "  ╚══════════════════════════════════════════════╝"
echo ""

cd "$(dirname "$0")"

# 检查 Python
if ! command -v python3 &> /dev/null; then
    echo "[错误] 未找到 Python3，请先安装 Python 3.8+"
    exit 1
fi

# 安装依赖
echo "[1/3] 检查并安装依赖..."
cd backend
pip3 install -r requirements.txt -q 2>/dev/null
cd ..

# 创建数据目录
mkdir -p data

echo "[2/3] 依赖安装完成"
echo "[3/3] 启动服务..."
echo ""
echo "  ╔══════════════════════════════════════════════╗"
echo "  ║  🌐 访问地址: http://localhost:8000         ║"
echo "  ║  📖 API 文档: http://localhost:8000/docs    ║"
echo "  ║  按 Ctrl+C 停止服务                         ║"
echo "  ╚══════════════════════════════════════════════╝"
echo ""

cd backend
python3 main.py
