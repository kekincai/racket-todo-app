#!/bin/bash

# 日志查看工具
# 用于查看和分析应用日志

echo "=== Racket TODO 应用日志查看工具 ==="
echo ""

# 检查日志目录是否存在
if [ ! -d "logs" ]; then
    echo "日志目录不存在，请先运行应用生成日志文件"
    exit 1
fi

# 显示菜单
echo "请选择要查看的日志："
echo "1. 查看所有日志 (logs/todo-app.log)"
echo "2. 查看错误日志 (logs/error.log)"
echo "3. 实时监控所有日志"
echo "4. 实时监控错误日志"
echo "5. 查看最近的请求日志"
echo "6. 查看数据库操作日志"
echo "7. 统计日志信息"
echo ""

read -p "请输入选项 (1-7): " choice

case $choice in
    1)
        echo "=== 所有日志 ==="
        if [ -f "logs/todo-app.log" ]; then
            cat logs/todo-app.log
        else
            echo "日志文件不存在"
        fi
        ;;
    2)
        echo "=== 错误日志 ==="
        if [ -f "logs/error.log" ]; then
            cat logs/error.log
        else
            echo "错误日志文件不存在"
        fi
        ;;
    3)
        echo "=== 实时监控所有日志 (按Ctrl+C退出) ==="
        if [ -f "logs/todo-app.log" ]; then
            tail -f logs/todo-app.log
        else
            echo "日志文件不存在"
        fi
        ;;
    4)
        echo "=== 实时监控错误日志 (按Ctrl+C退出) ==="
        if [ -f "logs/error.log" ]; then
            tail -f logs/error.log
        else
            echo "错误日志文件不存在"
        fi
        ;;
    5)
        echo "=== 最近的请求日志 ==="
        if [ -f "logs/todo-app.log" ]; then
            grep "REQUEST" logs/todo-app.log | tail -20
        else
            echo "日志文件不存在"
        fi
        ;;
    6)
        echo "=== 数据库操作日志 ==="
        if [ -f "logs/todo-app.log" ]; then
            grep "DATABASE" logs/todo-app.log | tail -20
        else
            echo "日志文件不存在"
        fi
        ;;
    7)
        echo "=== 日志统计信息 ==="
        if [ -f "logs/todo-app.log" ]; then
            echo "总日志条数: $(wc -l < logs/todo-app.log)"
            echo "INFO 日志: $(grep -c "INFO" logs/todo-app.log)"
            echo "WARNING 日志: $(grep -c "WARNING" logs/todo-app.log)"
            echo "ERROR 日志: $(grep -c "ERROR" logs/todo-app.log)"
            echo "REQUEST 日志: $(grep -c "REQUEST" logs/todo-app.log)"
            echo "DATABASE 日志: $(grep -c "DATABASE" logs/todo-app.log)"
            echo ""
            echo "最近的错误 (最多5条):"
            if [ -f "logs/error.log" ]; then
                tail -5 logs/error.log
            else
                echo "无错误日志"
            fi
        else
            echo "日志文件不存在"
        fi
        ;;
    *)
        echo "无效选项"
        ;;
esac