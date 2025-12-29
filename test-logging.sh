#!/bin/bash

# 日志功能测试脚本
# 测试各种操作的日志记录

echo "=== Racket TODO 日志功能测试 ==="
echo ""

BASE_URL="http://localhost:8080"

echo "1. 测试成功操作的日志记录..."
curl -s -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d '{"title":"日志测试任务1","description":"测试成功操作的日志"}' > /dev/null

echo "2. 测试验证错误的日志记录..."
curl -s -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d '{"title":"","description":"测试空标题错误"}' > /dev/null

echo "3. 测试数据过长错误的日志记录..."
LONG_TITLE=$(printf 'a%.0s' {1..101})
curl -s -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d "{\"title\":\"$LONG_TITLE\",\"description\":\"测试过长标题\"}" > /dev/null

echo "4. 测试查询操作的日志记录..."
curl -s -X GET "$BASE_URL/api/todos" > /dev/null

echo "5. 测试更新操作的日志记录..."
curl -s -X PUT "$BASE_URL/api/todos/6" \
  -H "Content-Type: application/json" \
  -d '{"completed":true}' > /dev/null

echo "6. 测试无效ID的日志记录..."
curl -s -X PUT "$BASE_URL/api/todos/abc" \
  -H "Content-Type: application/json" \
  -d '{"completed":true}' > /dev/null

echo "7. 测试不存在ID的日志记录..."
curl -s -X DELETE "$BASE_URL/api/todos/99999" > /dev/null

echo "8. 测试删除操作的日志记录..."
curl -s -X DELETE "$BASE_URL/api/todos/6" > /dev/null

echo ""
echo "=== 日志测试完成，查看日志统计 ==="
echo ""

# 等待一秒确保所有日志都写入
sleep 1

# 显示日志统计
if [ -f "logs/todo-app.log" ]; then
    echo "总日志条数: $(wc -l < logs/todo-app.log)"
    echo "INFO 日志: $(grep -c "INFO" logs/todo-app.log)"
    echo "WARNING 日志: $(grep -c "WARNING" logs/todo-app.log)"
    echo "ERROR 日志: $(grep -c "ERROR" logs/todo-app.log)"
    echo "REQUEST 日志: $(grep -c "REQUEST" logs/todo-app.log)"
    echo "DATABASE 日志: $(grep -c "DATABASE" logs/todo-app.log)"
    echo ""
    
    echo "最近的请求日志 (最多10条):"
    grep "REQUEST" logs/todo-app.log | tail -10
    echo ""
    
    echo "最近的错误日志 (最多5条):"
    if [ -f "logs/error.log" ]; then
        tail -5 logs/error.log
    else
        echo "无错误日志"
    fi
else
    echo "日志文件不存在"
fi

echo ""
echo "=== 日志功能测试完成 ==="