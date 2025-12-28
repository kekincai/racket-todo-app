#!/bin/bash

# Racket TODO 应用API测试脚本
# 用于测试所有的CRUD功能

echo "=== Racket TODO API 测试 ==="
echo ""

BASE_URL="http://localhost:8080"

echo "1. 测试添加TODO项目..."
curl -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d '{"title":"学习Racket","description":"完成TODO应用的开发"}' \
  -w "\n状态码: %{http_code}\n\n"

echo "2. 再添加一个TODO项目..."
curl -X POST "$BASE_URL/api/todos" \
  -H "Content-Type: application/json" \
  -d '{"title":"写文档","description":"为项目编写详细的使用文档"}' \
  -w "\n状态码: %{http_code}\n\n"

echo "3. 获取所有TODO项目..."
curl -X GET "$BASE_URL/api/todos" \
  -H "Accept: application/json" \
  -w "\n状态码: %{http_code}\n\n"

echo "4. 更新第一个TODO的状态为已完成..."
curl -X PUT "$BASE_URL/api/todos/1" \
  -H "Content-Type: application/json" \
  -d '{"completed":true}' \
  -w "\n状态码: %{http_code}\n\n"

echo "5. 再次获取所有TODO项目（查看更新结果）..."
curl -X GET "$BASE_URL/api/todos" \
  -H "Accept: application/json" \
  -w "\n状态码: %{http_code}\n\n"

echo "6. 删除第二个TODO项目..."
curl -X DELETE "$BASE_URL/api/todos/2" \
  -w "\n状态码: %{http_code}\n\n"

echo "7. 最终获取所有TODO项目（查看删除结果）..."
curl -X GET "$BASE_URL/api/todos" \
  -H "Accept: application/json" \
  -w "\n状态码: %{http_code}\n\n"

echo "=== API测试完成 ==="
echo "请在浏览器中访问 $BASE_URL 查看Web界面"