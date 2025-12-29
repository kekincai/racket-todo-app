#!/bin/bash

# Racket TODO 应用验证功能测试脚本

echo "=== Racket TODO 验证功能测试 ==="
echo ""

BASE_URL="http://localhost:8080"

echo "1. 测试空标题（应该失败）..."
curl -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d '{"title":"","description":"测试空标题"}' \
  -w "\n状态码: %{http_code}\n\n"

echo "2. 测试过长标题（应该失败）..."
LONG_TITLE=$(printf 'a%.0s' {1..101})
curl -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d "{\"title\":\"$LONG_TITLE\",\"description\":\"测试过长标题\"}" \
  -w "\n状态码: %{http_code}\n\n"

echo "3. 测试过长描述（应该失败）..."
LONG_DESC=$(printf 'a%.0s' {1..501})
curl -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d "{\"title\":\"正常标题\",\"description\":\"$LONG_DESC\"}" \
  -w "\n状态码: %{http_code}\n\n"

echo "4. 测试正常输入（应该成功）..."
curl -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d '{"title":"正常的任务标题","description":"正常的任务描述"}' \
  -w "\n状态码: %{http_code}\n\n"

echo "5. 测试HTML注入（应该被转义）..."
curl -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d '{"title":"<script>alert(\"XSS\")</script>","description":"<img src=x onerror=alert(1)>"}' \
  -w "\n状态码: %{http_code}\n\n"

echo "6. 测试无效的TODO ID（应该失败）..."
curl -X PUT "$BASE_URL/api/todos/abc" \
  -H "Content-Type: application/json" \
  -d '{"completed":true}' \
  -w "\n状态码: %{http_code}\n\n"

echo "7. 测试不存在的TODO ID（应该失败）..."
curl -X PUT "$BASE_URL/api/todos/99999" \
  -H "Content-Type: application/json" \
  -d '{"completed":true}' \
  -w "\n状态码: %{http_code}\n\n"

echo "8. 测试删除不存在的TODO（应该失败）..."
curl -X DELETE "$BASE_URL/api/todos/99999" \
  -w "\n状态码: %{http_code}\n\n"

echo "9. 查看所有TODO项目（检查数据完整性）..."
curl -X GET "$BASE_URL/api/todos" \
  -H "Accept: application/json" \
  -w "\n状态码: %{http_code}\n\n"

echo "=== 验证功能测试完成 ==="