@echo off
chcp 65001 >nul
echo.
echo  ╔══════════════════════════════════════════════╗
echo  ║     🚀 AI OmniHub — 全能AI中枢工作站       ║
echo  ╚══════════════════════════════════════════════╝
echo.

cd /d "%~dp0"

:: 检查 Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未找到 Python，请先安装 Python 3.8+
    pause
    exit /b 1
)

:: 安装依赖
echo [1/3] 检查并安装依赖...
cd backend
pip install -r requirements.txt -q 2>nul
if %errorlevel% neq 0 (
    echo [警告] 部分依赖安装失败，尝试继续...
)
cd ..

:: 创建数据目录
if not exist data mkdir data

echo [2/3] 依赖安装完成
echo [3/3] 启动服务...
echo.
echo  ╔══════════════════════════════════════════════╗
echo  ║  🌐 访问地址: http://localhost:8000         ║
echo  ║  📖 API 文档: http://localhost:8000/docs    ║
echo  ║  按 Ctrl+C 停止服务                         ║
echo  ╚══════════════════════════════════════════════╝
echo.

cd backend
python main.py

pause
