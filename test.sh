#!/bin/bash

# 单元测试运行脚本

echo "=== Racket TODO 应用单元测试 ==="
echo ""

# 检查Racket是否安装
if ! command -v racket &> /dev/null; then
    echo "❌ 错误: 未找到Racket解释器"
    echo "请先安装Racket: https://racket-lang.org/"
    exit 1
fi

echo "✅ Racket版本:"
racket --version
echo ""

# 运行单元测试
echo "🧪 开始运行单元测试..."
echo ""

# 运行测试并捕获退出码
racket run-tests.rkt
TEST_EXIT_CODE=$?

echo ""
echo "=== 测试完成 ==="

# 根据测试结果设置退出码
if [ $TEST_EXIT_CODE -eq 0 ]; then
    echo "✅ 所有测试通过"
    exit 0
else
    echo "❌ 有测试失败"
    exit 1
fi