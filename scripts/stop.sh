#!/bin/bash

# Network Status Bar - 停止脚本

echo "🛑 停止 Network Status Bar..."

# 查找并终止进程
pkill -f "NetworkStatusBar"

if [ $? -eq 0 ]; then
    echo "✅ 应用已停止"
else
    echo "⚠️  未找到运行中的应用"
fi
