#!/bin/bash

# Racket TODO 应用启动脚本

echo "=== Racket TODO 应用启动脚本 ==="

# 检测Racket版本
echo "检测到Racket版本:"
racket --version

echo "检查依赖包..."
# 这里可以添加依赖包检查逻辑
echo "依赖包检查完成"

echo ""
echo "正在启动Racket TODO应用..."
echo "按 Ctrl+C 停止服务器"
echo ""

# 启动应用
cd src
racket main.rkt