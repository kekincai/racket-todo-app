#!/bin/bash

# 完整的用户认证功能测试脚本

echo "=== Racket TODO 用户认证功能完整测试 ==="
echo ""

# 测试服务器是否运行
echo "1. 检查服务器状态..."
if curl -s http://localhost:8080 > /dev/null; then
    echo "✅ 服务器正在运行"
else
    echo "❌ 服务器未运行，请先启动服务器"
    exit 1
fi

echo ""

# 测试未登录状态下的首页
echo "2. 测试未登录状态下的首页..."
HOMEPAGE_RESPONSE=$(curl -s http://localhost:8080/)
if echo "$HOMEPAGE_RESPONSE" | grep -q "欢迎使用.*应用"; then
    echo "✅ 未登录用户看到登录界面"
else
    echo "❌ 未登录用户界面异常"
fi

echo ""

# 测试未登录状态下访问API
echo "3. 测试未登录状态下访问TODO API..."
API_RESPONSE=$(curl -s http://localhost:8080/api/todos)
if echo "$API_RESPONSE" | grep -q "请先登录"; then
    echo "✅ 未登录用户被正确拒绝访问API"
else
    echo "❌ API权限控制异常"
    echo "响应: $API_RESPONSE"
fi

echo ""

# 测试用户登录
echo "4. 测试用户登录..."
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8080/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"test123"}')

echo "登录响应: $LOGIN_RESPONSE"

if echo "$LOGIN_RESPONSE" | grep -q "success.*true"; then
    echo "✅ 用户登录成功"
    
    # 提取会话ID
    SESSION_ID=$(echo "$LOGIN_RESPONSE" | grep -o '"session_id":"[^"]*"' | cut -d'"' -f4)
    echo "会话ID: $SESSION_ID"
    
    # 测试登录后访问API
    echo ""
    echo "5. 测试登录后访问TODO API..."
    API_RESPONSE_LOGGED_IN=$(curl -s "http://localhost:8080/api/todos?session_id=$SESSION_ID")
    
    if echo "$API_RESPONSE_LOGGED_IN" | grep -q "学习Racket"; then
        echo "✅ 登录用户可以访问自己的TODO项目"
        echo "找到的TODO项目数量: $(echo "$API_RESPONSE_LOGGED_IN" | grep -o '"id"' | wc -l)"
    else
        echo "❌ 登录用户无法访问TODO项目"
        echo "响应: $API_RESPONSE_LOGGED_IN"
    fi
    
    echo ""
    echo "6. 测试添加新的TODO项目..."
    ADD_RESPONSE=$(curl -s -X POST "http://localhost:8080/api/todos?session_id=$SESSION_ID" \
      -H "Content-Type: application/json" \
      -d '{"title":"测试任务","description":"这是一个测试任务"}')
    
    if echo "$ADD_RESPONSE" | grep -q "success.*true"; then
        echo "✅ 成功添加新的TODO项目"
    else
        echo "❌ 添加TODO项目失败"
        echo "响应: $ADD_RESPONSE"
    fi
    
    echo ""
    echo "7. 测试用户登出..."
    LOGOUT_RESPONSE=$(curl -s -X POST "http://localhost:8080/api/logout?session_id=$SESSION_ID")
    
    if echo "$LOGOUT_RESPONSE" | grep -q "success.*true"; then
        echo "✅ 用户登出成功"
        
        # 测试登出后访问API
        echo ""
        echo "8. 测试登出后访问API..."
        API_RESPONSE_LOGGED_OUT=$(curl -s "http://localhost:8080/api/todos?session_id=$SESSION_ID")
        
        if echo "$API_RESPONSE_LOGGED_OUT" | grep -q "请先登录"; then
            echo "✅ 登出后用户被正确拒绝访问API"
        else
            echo "❌ 登出后权限控制异常"
            echo "响应: $API_RESPONSE_LOGGED_OUT"
        fi
    else
        echo "❌ 用户登出失败"
        echo "响应: $LOGOUT_RESPONSE"
    fi
    
else
    echo "❌ 用户登录失败"
fi

echo ""

# 测试错误的登录
echo "9. 测试错误密码登录..."
WRONG_LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8080/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"wrongpassword"}')

if echo "$WRONG_LOGIN_RESPONSE" | grep -q "success.*false"; then
    echo "✅ 错误密码正确被拒绝"
else
    echo "❌ 错误密码处理异常"
fi

echo ""

# 清理临时文件
rm -f cookies.txt

echo "=== 用户认证功能测试完成 ==="
echo ""
echo "🎉 现在你可以："
echo "1. 访问 http://localhost:8080"
echo "2. 使用测试账号登录: testuser / test123"
echo "3. 管理你的个人TODO项目！"
echo ""
echo "✨ 认证功能特点："
echo "- 未登录用户只能看到登录界面"
echo "- 登录后可以管理个人TODO项目"
echo "- 用户之间的数据完全隔离"
echo "- 安全的会话管理"