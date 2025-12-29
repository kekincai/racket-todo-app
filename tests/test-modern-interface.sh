#!/bin/bash

# 现代化界面功能测试脚本

echo "=== Racket TODO 现代化界面测试 ==="

# 检查服务器状态
echo "1. 检查服务器状态..."
if curl -s http://localhost:8080/ > /dev/null; then
    echo "✅ 服务器正在运行"
else
    echo "❌ 服务器未运行，请先启动服务器"
    exit 1
fi

# 测试静态文件加载
echo "2. 测试静态文件加载..."
if curl -s http://localhost:8080/static/style.css | grep -q "CSS变量定义"; then
    echo "✅ 现代化CSS样式文件加载成功"
else
    echo "❌ CSS文件加载失败"
fi

if curl -s http://localhost:8080/static/app.js | grep -q "现代化 JavaScript"; then
    echo "✅ 现代化JavaScript文件加载成功"
else
    echo "❌ JavaScript文件加载失败"
fi

# 测试登录页面现代化元素
echo "3. 测试登录页面现代化元素..."
LOGIN_HTML=$(curl -s http://localhost:8080/)
if echo "$LOGIN_HTML" | grep -q "class='container'"; then
    echo "✅ 容器布局正确"
else
    echo "❌ 容器布局缺失"
fi

if echo "$LOGIN_HTML" | grep -q "class='form-control'"; then
    echo "✅ 表单控件样式正确"
else
    echo "❌ 表单控件样式缺失"
fi

# 测试用户登录
echo "4. 测试用户登录..."
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8080/api/login \
    -H "Content-Type: application/json" \
    -d '{"username":"testuser","password":"test123"}')

if echo "$LOGIN_RESPONSE" | grep -q '"success":true'; then
    SESSION_ID=$(echo "$LOGIN_RESPONSE" | grep -o '"session_id":"[^"]*"' | cut -d'"' -f4)
    echo "✅ 用户登录成功，会话ID: $SESSION_ID"
else
    echo "❌ 用户登录失败"
    echo "响应: $LOGIN_RESPONSE"
    exit 1
fi

# 测试TODO管理页面现代化元素
echo "5. 测试TODO管理页面现代化元素..."
TODO_HTML=$(curl -s "http://localhost:8080/?session_id=$SESSION_ID")

if echo "$TODO_HTML" | grep -q "theme-toggle"; then
    echo "✅ 主题切换按钮存在"
else
    echo "❌ 主题切换按钮缺失"
fi

if echo "$TODO_HTML" | grep -q "keyboard-shortcuts"; then
    echo "✅ 键盘快捷键提示存在"
else
    echo "❌ 键盘快捷键提示缺失"
fi

if echo "$TODO_HTML" | grep -q "char-counter"; then
    echo "✅ 字符计数器存在"
else
    echo "❌ 字符计数器缺失"
fi

if echo "$TODO_HTML" | grep -q "todo-item.*draggable"; then
    echo "✅ 拖拽功能已启用"
else
    echo "❌ 拖拽功能缺失"
fi

# 测试添加TODO功能
echo "6. 测试添加TODO功能..."
ADD_RESPONSE=$(curl -s -X POST "http://localhost:8080/api/todos?session_id=$SESSION_ID" \
    -H "Content-Type: application/json" \
    -d '{"title":"现代化界面测试","description":"测试新的界面功能"}')

if echo "$ADD_RESPONSE" | grep -q '"success":true'; then
    echo "✅ 添加TODO功能正常"
else
    echo "❌ 添加TODO功能异常"
    echo "响应: $ADD_RESPONSE"
fi

# 测试CSS变量和主题支持
echo "7. 测试CSS主题支持..."
CSS_CONTENT=$(curl -s http://localhost:8080/static/style.css)
if echo "$CSS_CONTENT" | grep -q ":root"; then
    echo "✅ CSS变量定义存在"
else
    echo "❌ CSS变量定义缺失"
fi

if echo "$CSS_CONTENT" | grep -q "data-theme.*dark"; then
    echo "✅ 深色主题支持存在"
else
    echo "❌ 深色主题支持缺失"
fi

if echo "$CSS_CONTENT" | grep -q "@keyframes"; then
    echo "✅ CSS动画定义存在"
else
    echo "❌ CSS动画定义缺失"
fi

echo ""
echo "=== 现代化界面测试完成 ==="
echo ""
echo "🎉 新功能特性："
echo "   • 现代化CSS设计与动画效果"
echo "   • 深色/浅色主题切换"
echo "   • 拖拽排序功能（前端准备就绪）"
echo "   • 键盘快捷键支持"
echo "   • 字符计数器"
echo "   • 响应式设计"
echo "   • 加载动画和通知系统"
echo ""
echo "✨ 访问 http://localhost:8080 体验现代化界面！"
echo "   测试账号: testuser / test123"