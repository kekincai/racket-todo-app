#!/bin/bash

# Racket TODO 应用启动脚本
# 用于快速启动应用程序

echo "=== Racket TODO 应用启动脚本 ==="
echo ""

# 检查是否安装了Racket
if ! command -v racket &> /dev/null; then
    echo "错误: 未找到Racket解释器"
    echo "请先安装Racket: https://racket-lang.org/"
    exit 1
fi

echo "检测到Racket版本:"
racket --version
echo ""

# 检查必要的包是否已安装
echo "检查依赖包..."

# 检查web-server包
if ! racket -e "(require web-server/servlet)" 2>/dev/null; then
    echo "正在安装web-server包..."
    raco pkg install --auto web-server
fi

# 检查db包
if ! racket -e "(require db)" 2>/dev/null; then
    echo "正在安装db包..."
    raco pkg install --auto db
fi

echo "依赖包检查完成"
echo ""

# 启动应用
echo "正在启动Racket TODO应用..."
echo "按 Ctrl+C 停止服务器"
echo ""

# 运行主程序
racket main.rkt