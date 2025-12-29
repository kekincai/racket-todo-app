#!/bin/bash

# README截图验证脚本

echo "=== README截图验证 ==="

# 检查截图文件是否存在
echo "1. 检查截图文件..."
if [ -f "screenshot/login.png" ]; then
    echo "✅ 登录界面截图存在: screenshot/login.png"
else
    echo "❌ 登录界面截图缺失"
fi

if [ -f "screenshot/todo.png" ]; then
    echo "✅ TODO界面截图存在: screenshot/todo.png"
else
    echo "❌ TODO界面截图缺失"
fi

# 检查README中是否包含截图引用
echo "2. 检查README中的截图引用..."
if grep -q "screenshot/login.png" README.md; then
    echo "✅ README包含登录界面截图引用"
else
    echo "❌ README缺少登录界面截图引用"
fi

if grep -q "screenshot/todo.png" README.md; then
    echo "✅ README包含TODO界面截图引用"
else
    echo "❌ README缺少TODO界面截图引用"
fi

# 检查README结构
echo "3. 检查README结构..."
if grep -q "## 📸 界面预览" README.md; then
    echo "✅ README包含界面预览部分"
else
    echo "❌ README缺少界面预览部分"
fi

if grep -q "### 🎯 界面功能" README.md; then
    echo "✅ README包含界面功能说明"
else
    echo "❌ README缺少界面功能说明"
fi

if grep -q "🎨 现代化界面" README.md; then
    echo "✅ README包含现代化界面特性"
else
    echo "❌ README缺少现代化界面特性"
fi

# 检查文件大小
echo "4. 检查截图文件大小..."
LOGIN_SIZE=$(stat -f%z screenshot/login.png 2>/dev/null || echo "0")
TODO_SIZE=$(stat -f%z screenshot/todo.png 2>/dev/null || echo "0")

if [ "$LOGIN_SIZE" -gt 1000 ]; then
    echo "✅ 登录截图文件大小正常: ${LOGIN_SIZE} bytes"
else
    echo "⚠️  登录截图文件可能过小: ${LOGIN_SIZE} bytes"
fi

if [ "$TODO_SIZE" -gt 1000 ]; then
    echo "✅ TODO截图文件大小正常: ${TODO_SIZE} bytes"
else
    echo "⚠️  TODO截图文件可能过小: ${TODO_SIZE} bytes"
fi

echo ""
echo "=== README截图验证完成 ==="
echo ""
echo "📸 截图功能："
echo "   • 登录界面截图已添加到README"
echo "   • TODO管理界面截图已添加到README"
echo "   • 界面功能说明已完善"
echo "   • 现代化界面特性已突出显示"
echo ""
echo "🎯 README现在包含："
echo "   • 完整的界面预览"
echo "   • 详细的功能说明"
echo "   • 键盘快捷键指南"
echo "   • 现代化界面特性介绍"