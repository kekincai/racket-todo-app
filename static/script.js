// Racket TODO 应用的前端JavaScript代码
// 负责处理用户交互和与后端API的通信

// 页面加载完成后初始化应用
document.addEventListener('DOMContentLoaded', function () {
    console.log('Racket TODO 应用已加载');

    // 绑定添加TODO表单的提交事件
    const addForm = document.getElementById('add-form');
    if (addForm) {
        addForm.addEventListener('submit', handleAddTodo);
        console.log('添加TODO表单事件已绑定');
    }

    // 初始化字符计数器
    initializeCharacterCounters();

    // 为所有现有的按钮添加点击效果
    addButtonClickEffects();
});

// 初始化字符计数器
function initializeCharacterCounters() {
    const titleInput = document.getElementById('title');
    const descInput = document.getElementById('description');
    const titleCounter = document.getElementById('title-counter');
    const descCounter = document.getElementById('desc-counter');

    if (titleInput && titleCounter) {
        titleInput.addEventListener('input', function () {
            const length = this.value.length;
            titleCounter.textContent = `${length}/100`;
            titleCounter.style.color = length > 90 ? '#e74c3c' : length > 80 ? '#f39c12' : '#666';
        });
    }

    if (descInput && descCounter) {
        descInput.addEventListener('input', function () {
            const length = this.value.length;
            descCounter.textContent = `${length}/500`;
            descCounter.style.color = length > 450 ? '#e74c3c' : length > 400 ? '#f39c12' : '#666';
        });
    }
}

// 为按钮添加点击效果
function addButtonClickEffects() {
    const buttons = document.querySelectorAll('button');
    buttons.forEach(button => {
        button.addEventListener('click', function () {
            // 添加点击动画效果
            this.style.transform = 'scale(0.95)';
            setTimeout(() => {
                this.style.transform = '';
            }, 150);
        });
    });
}

// 处理添加TODO的表单提交
async function handleAddTodo(event) {
    event.preventDefault(); // 阻止表单默认提交行为

    console.log('开始添加新的TODO项目');

    // 获取表单元素
    const titleInput = document.getElementById('title');
    const descriptionInput = document.getElementById('description');
    const submitButton = event.target.querySelector('button[type="submit"]');

    // 获取输入值并去除首尾空格
    const title = titleInput.value.trim();
    const description = descriptionInput.value.trim();

    // 前端验证
    if (!title) {
        showMessage('请输入任务标题', 'error');
        titleInput.focus();
        return;
    }

    if (title.length > 100) {
        showMessage('标题长度不能超过100个字符', 'error');
        titleInput.focus();
        return;
    }

    if (description.length > 500) {
        showMessage('描述长度不能超过500个字符', 'error');
        descriptionInput.focus();
        return;
    }

    // 禁用提交按钮，防止重复提交
    const originalButtonText = submitButton.textContent;
    submitButton.disabled = true;
    submitButton.textContent = '添加中...';

    try {
        console.log('发送添加TODO请求:', { title, description });

        // 发送POST请求到API
        const response = await fetch('/api/todos', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                title: title,
                description: description
            })
        });

        if (response.ok) {
            const result = await response.json();
            console.log('TODO添加成功:', result);

            // 成功添加后清空表单
            titleInput.value = '';
            descriptionInput.value = '';

            // 显示成功消息
            showMessage(result.message || '任务添加成功！', 'success');

            // 刷新页面来更新TODO列表
            setTimeout(() => {
                location.reload();
            }, 1000);

        } else {
            // 处理错误响应
            const errorData = await response.json();
            const errorMessage = errorData.error || '添加失败，请稍后重试';
            console.error('添加TODO失败:', errorMessage);
            showMessage(errorMessage, 'error');
        }
    } catch (error) {
        console.error('添加TODO时发生网络错误:', error);
        showMessage('网络错误，请检查连接后重试', 'error');
    } finally {
        // 恢复提交按钮状态
        submitButton.disabled = false;
        submitButton.textContent = originalButtonText;
    }
}

// 切换TODO的完成状态
async function toggleTodo(todoId, completed) {
    console.log(`切换TODO ${todoId} 的状态为: ${completed}`);

    // 找到对应的按钮并更新状态
    const todoItem = document.querySelector(`[data-id="${todoId}"]`);
    const toggleButton = todoItem.querySelector('.toggle-btn');

    if (toggleButton) {
        const originalText = toggleButton.textContent;
        toggleButton.disabled = true;
        toggleButton.textContent = '更新中...';

        try {
            const response = await fetch(`/api/todos/${todoId}`, {
                method: 'PUT',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    completed: completed
                })
            });

            if (response.ok) {
                console.log('TODO状态更新成功');
                showMessage('任务状态已更新', 'success');

                // 刷新页面来更新显示
                setTimeout(() => {
                    location.reload();
                }, 500);

            } else {
                const errorData = await response.json();
                const errorMessage = errorData.error || '更新失败，请稍后重试';
                console.error('更新TODO状态失败:', errorMessage);
                showMessage(errorMessage, 'error');
            }
        } catch (error) {
            console.error('更新TODO状态时发生网络错误:', error);
            showMessage('网络错误，请检查连接后重试', 'error');
        } finally {
            toggleButton.disabled = false;
            toggleButton.textContent = originalText;
        }
    }
}

// 删除TODO项目
async function deleteTodo(todoId) {
    console.log(`准备删除TODO: ${todoId}`);

    // 确认删除操作
    if (!confirm('确定要删除这个任务吗？删除后无法恢复。')) {
        console.log('用户取消了删除操作');
        return;
    }

    // 找到对应的按钮并更新状态
    const todoItem = document.querySelector(`[data-id="${todoId}"]`);
    const deleteButton = todoItem.querySelector('.delete-btn');

    if (deleteButton) {
        const originalText = deleteButton.textContent;
        deleteButton.disabled = true;
        deleteButton.textContent = '删除中...';

        try {
            const response = await fetch(`/api/todos/${todoId}`, {
                method: 'DELETE'
            });

            if (response.ok) {
                console.log('TODO删除成功');
                showMessage('任务已删除', 'success');

                // 添加删除动画效果
                todoItem.style.transition = 'all 0.5s ease';
                todoItem.style.opacity = '0';
                todoItem.style.transform = 'translateX(-100%)';

                // 延迟刷新页面
                setTimeout(() => {
                    location.reload();
                }, 500);

            } else {
                const errorData = await response.json();
                const errorMessage = errorData.error || '删除失败，请稍后重试';
                console.error('删除TODO失败:', errorMessage);
                showMessage(errorMessage, 'error');
            }
        } catch (error) {
            console.error('删除TODO时发生网络错误:', error);
            showMessage('网络错误，请检查连接后重试', 'error');
        } finally {
            deleteButton.disabled = false;
            deleteButton.textContent = originalText;
        }
    }
}

// 显示消息提示
function showMessage(message, type = 'info') {
    // 移除现有的消息框
    const existingMessage = document.querySelector('.message-box');
    if (existingMessage) {
        existingMessage.remove();
    }

    // 创建新的消息框
    const messageBox = document.createElement('div');
    messageBox.className = `message-box message-${type}`;
    messageBox.textContent = message;

    // 设置样式
    messageBox.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        padding: 15px 25px;
        border-radius: 8px;
        color: white;
        font-weight: 500;
        z-index: 1000;
        box-shadow: 0 4px 15px rgba(0,0,0,0.2);
        transform: translateX(100%);
        transition: transform 0.3s ease;
    `;

    // 根据类型设置背景色
    switch (type) {
        case 'success':
            messageBox.style.background = 'linear-gradient(145deg, #27ae60, #229954)';
            break;
        case 'error':
            messageBox.style.background = 'linear-gradient(145deg, #e74c3c, #c0392b)';
            break;
        case 'warning':
            messageBox.style.background = 'linear-gradient(145deg, #f39c12, #e67e22)';
            break;
        default:
            messageBox.style.background = 'linear-gradient(145deg, #3498db, #2980b9)';
    }

    // 添加到页面
    document.body.appendChild(messageBox);

    // 显示动画
    setTimeout(() => {
        messageBox.style.transform = 'translateX(0)';
    }, 100);

    // 自动隐藏
    setTimeout(() => {
        messageBox.style.transform = 'translateX(100%)';
        setTimeout(() => {
            if (messageBox.parentNode) {
                messageBox.parentNode.removeChild(messageBox);
            }
        }, 300);
    }, 3000);
}

// 工具函数：格式化日期
function formatDate(dateString) {
    const date = new Date(dateString);
    const now = new Date();
    const diffTime = Math.abs(now - date);
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays === 1) {
        return '今天';
    } else if (diffDays === 2) {
        return '昨天';
    } else if (diffDays <= 7) {
        return `${diffDays} 天前`;
    } else {
        return date.toLocaleDateString('zh-CN');
    }
}

// 工具函数：防抖处理
function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            clearTimeout(timeout);
            func(...args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
}

// 键盘快捷键支持
document.addEventListener('keydown', function (event) {
    // Ctrl/Cmd + Enter 快速添加TODO
    if ((event.ctrlKey || event.metaKey) && event.key === 'Enter') {
        const addForm = document.getElementById('add-todo-form');
        if (addForm) {
            const submitEvent = new Event('submit');
            addForm.dispatchEvent(submitEvent);
        }
    }

    // ESC 键清空表单
    if (event.key === 'Escape') {
        const titleInput = document.getElementById('title');
        const descriptionInput = document.getElementById('description');
        if (titleInput && descriptionInput) {
            titleInput.value = '';
            descriptionInput.value = '';
            titleInput.focus();
        }
    }
});

// 页面可见性变化时刷新数据
document.addEventListener('visibilitychange', function () {
    if (!document.hidden) {
        // 页面重新可见时，可以选择刷新数据
        console.log('页面重新可见，可以刷新数据');
    }
});

console.log('Racket TODO 前端脚本加载完成');