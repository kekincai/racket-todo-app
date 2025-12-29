// Racket TODO 应用 - 现代化 JavaScript

// 全局状态管理
const AppState = {
    sessionId: null,
    todos: [],
    draggedElement: null,
    theme: localStorage.getItem('theme') || 'light'
};

// 初始化应用
document.addEventListener('DOMContentLoaded', function () {
    initializeApp();
});

function initializeApp() {
    // 获取会话ID
    const urlParams = new URLSearchParams(window.location.search);
    AppState.sessionId = urlParams.get('session_id');

    // 初始化主题
    initializeTheme();

    // 绑定事件监听器
    bindEventListeners();

    // 初始化键盘快捷键
    initializeKeyboardShortcuts();

    // 初始化拖拽功能
    initializeDragAndDrop();

    // 显示键盘快捷键提示
    showKeyboardShortcuts();

    console.log('应用初始化完成');
}

// 主题管理
function initializeTheme() {
    document.documentElement.setAttribute('data-theme', AppState.theme);
    updateThemeToggleButton();
}

function toggleTheme() {
    AppState.theme = AppState.theme === 'light' ? 'dark' : 'light';
    localStorage.setItem('theme', AppState.theme);
    document.documentElement.setAttribute('data-theme', AppState.theme);
    updateThemeToggleButton();

    // 添加切换动画
    document.body.style.transition = 'background-color 0.3s ease, color 0.3s ease';
    setTimeout(() => {
        document.body.style.transition = '';
    }, 300);
}

function updateThemeToggleButton() {
    const themeToggle = document.getElementById('theme-toggle');
    if (themeToggle) {
        const icon = AppState.theme === 'light' ? '🌙' : '☀️';
        const text = AppState.theme === 'light' ? '深色模式' : '浅色模式';
        themeToggle.innerHTML = icon + ' ' + text;
    }
}

// 工具函数
function addSessionParam(url) {
    return AppState.sessionId ? url + (url.includes('?') ? '&' : '?') + 'session_id=' + AppState.sessionId : url;
}

function showLoading(element) {
    const originalText = element.innerHTML;
    element.innerHTML = '<span class="loading"></span> 处理中...';
    element.disabled = true;
    return originalText;
}

function hideLoading(element, originalText) {
    element.innerHTML = originalText;
    element.disabled = false;
}

function showNotification(message, type = 'success') {
    // 简化版通知，使用console和alert
    console.log('[' + type.toUpperCase() + '] ' + message);
    if (type === 'error') {
        alert('错误: ' + message);
    }
}

// 事件监听器绑定
function bindEventListeners() {
    // 主题切换按钮
    const themeToggle = document.getElementById('theme-toggle');
    if (themeToggle) {
        themeToggle.addEventListener('click', toggleTheme);
    }

    // 添加TODO表单
    const addForm = document.getElementById('add-form');
    if (addForm) {
        addForm.addEventListener('submit', handleAddTodo);

        // 字符计数器
        const titleInput = document.getElementById('title');
        const descInput = document.getElementById('description');

        if (titleInput) {
            titleInput.addEventListener('input', () => updateCharCounter('title', 100));
        }
        if (descInput) {
            descInput.addEventListener('input', () => updateCharCounter('description', 500));
        }
    }

    // 登录表单
    const loginForm = document.getElementById('login-form');
    if (loginForm) {
        loginForm.addEventListener('submit', handleLogin);
    }
}

// 字符计数器
function updateCharCounter(fieldId, maxLength) {
    const field = document.getElementById(fieldId);
    const counter = document.getElementById(fieldId + '-counter');

    if (field && counter) {
        const currentLength = field.value.length;
        const remaining = maxLength - currentLength;

        counter.textContent = currentLength + '/' + maxLength;

        if (remaining < 20) {
            counter.className = 'char-counter danger';
        } else if (remaining < 50) {
            counter.className = 'char-counter warning';
        } else {
            counter.className = 'char-counter';
        }
    }
}

// TODO操作函数
async function handleAddTodo(e) {
    e.preventDefault();

    const submitBtn = e.target.querySelector('button[type="submit"]');
    const originalText = showLoading(submitBtn);

    try {
        const title = document.getElementById('title').value.trim();
        const description = document.getElementById('description').value.trim();

        if (!title) {
            showNotification('请输入任务标题', 'error');
            return;
        }

        const response = await fetch(addSessionParam('/api/todos'), {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ title, description })
        });

        if (response.ok) {
            showNotification('任务添加成功！');
            setTimeout(() => {
                window.location.href = AppState.sessionId ? '/?session_id=' + AppState.sessionId : '/';
            }, 1000);
        } else {
            const error = await response.json();
            showNotification(error.message || '添加失败', 'error');
        }
    } catch (error) {
        showNotification('网络错误，请重试', 'error');
    } finally {
        hideLoading(submitBtn, originalText);
    }
}

async function toggleTodo(id, completed) {
    try {
        const response = await fetch(addSessionParam('/api/todos/' + id), {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ completed: completed })
        });

        if (response.ok) {
            showNotification(completed ? '任务已完成！' : '任务已重新激活');
            setTimeout(() => {
                window.location.href = AppState.sessionId ? '/?session_id=' + AppState.sessionId : '/';
            }, 1000);
        } else {
            showNotification('操作失败', 'error');
        }
    } catch (error) {
        showNotification('网络错误', 'error');
    }
}

async function deleteTodo(id) {
    if (!confirm('确定要删除这个任务吗？此操作无法撤销。')) {
        return;
    }

    try {
        const response = await fetch(addSessionParam('/api/todos/' + id), {
            method: 'DELETE'
        });

        if (response.ok) {
            showNotification('任务已删除');
            setTimeout(() => {
                window.location.href = AppState.sessionId ? '/?session_id=' + AppState.sessionId : '/';
            }, 1000);
        } else {
            showNotification('删除失败', 'error');
        }
    } catch (error) {
        showNotification('网络错误', 'error');
    }
}

// 登录处理
async function handleLogin(e) {
    e.preventDefault();

    const submitBtn = e.target.querySelector('button[type="submit"]');
    const originalText = showLoading(submitBtn);
    const errorDiv = document.getElementById('error-message');

    try {
        const username = document.getElementById('username').value.trim();
        const password = document.getElementById('password').value;

        if (!username || !password) {
            errorDiv.textContent = '请输入用户名和密码';
            return;
        }

        const response = await fetch('/api/login', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ username, password })
        });

        const result = await response.json();

        if (response.ok && result.session_id) {
            showNotification('登录成功！');
            setTimeout(() => {
                window.location.href = '/?session_id=' + result.session_id;
            }, 1000);
        } else {
            errorDiv.textContent = result.error || '登录失败';
        }
    } catch (error) {
        errorDiv.textContent = '网络错误，请重试';
    } finally {
        hideLoading(submitBtn, originalText);
    }
}

// 登出
async function logout() {
    try {
        const response = await fetch(addSessionParam('/api/logout'), {
            method: 'POST'
        });

        if (response.ok) {
            showNotification('已安全登出');
            setTimeout(() => {
                window.location.href = '/';
            }, 1000);
        } else {
            showNotification('登出失败', 'error');
        }
    } catch (error) {
        showNotification('网络错误', 'error');
    }
}

// 键盘快捷键
function initializeKeyboardShortcuts() {
    document.addEventListener('keydown', function (e) {
        // Ctrl/Cmd + N: 新建任务
        if ((e.ctrlKey || e.metaKey) && e.key === 'n') {
            e.preventDefault();
            const titleInput = document.getElementById('title');
            if (titleInput) {
                titleInput.focus();
                showNotification('快捷键：新建任务', 'info');
            }
        }

        // Ctrl/Cmd + Enter: 提交表单
        if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
            e.preventDefault();
            const activeForm = document.querySelector('form');
            if (activeForm) {
                activeForm.dispatchEvent(new Event('submit'));
            }
        }

        // Ctrl/Cmd + D: 切换主题
        if ((e.ctrlKey || e.metaKey) && e.key === 'd') {
            e.preventDefault();
            toggleTheme();
            showNotification('已切换到' + (AppState.theme === 'light' ? '浅色' : '深色') + '主题', 'info');
        }

        // Escape: 关闭快捷键提示
        if (e.key === 'Escape') {
            hideKeyboardShortcuts();
        }

        // F1: 显示快捷键帮助
        if (e.key === 'F1') {
            e.preventDefault();
            toggleKeyboardShortcuts();
        }
    });
}

// 拖拽功能
function initializeDragAndDrop() {
    const todoItems = document.querySelectorAll('.todo-item');

    todoItems.forEach(item => {
        item.draggable = true;
        item.addEventListener('dragstart', handleDragStart);
        item.addEventListener('dragover', handleDragOver);
        item.addEventListener('drop', handleDrop);
        item.addEventListener('dragend', handleDragEnd);

        // 添加拖拽手柄
        const dragHandle = document.createElement('div');
        dragHandle.className = 'drag-handle';
        dragHandle.innerHTML = '⋮⋮';
        dragHandle.title = '拖拽排序';
        item.appendChild(dragHandle);
    });
}

function handleDragStart(e) {
    AppState.draggedElement = this;
    this.classList.add('dragging');
    e.dataTransfer.effectAllowed = 'move';
    e.dataTransfer.setData('text/html', this.outerHTML);
}

function handleDragOver(e) {
    if (e.preventDefault) {
        e.preventDefault();
    }
    e.dataTransfer.dropEffect = 'move';
    return false;
}

function handleDrop(e) {
    if (e.stopPropagation) {
        e.stopPropagation();
    }

    if (AppState.draggedElement !== this) {
        const draggedHTML = e.dataTransfer.getData('text/html');
        const draggedElement = document.createElement('div');
        draggedElement.innerHTML = draggedHTML;

        // 在这里可以实现实际的排序逻辑
        // 目前只是视觉效果，实际排序需要后端API支持
        showNotification('拖拽排序功能演示（需要后端API支持）', 'info');
    }

    return false;
}

function handleDragEnd(e) {
    this.classList.remove('dragging');
    AppState.draggedElement = null;
}

// 键盘快捷键提示
function showKeyboardShortcuts() {
    setTimeout(() => {
        const shortcuts = document.getElementById('keyboard-shortcuts');
        if (shortcuts) {
            shortcuts.classList.add('show');
            setTimeout(() => {
                shortcuts.classList.remove('show');
            }, 5000);
        }
    }, 2000);
}

function hideKeyboardShortcuts() {
    const shortcuts = document.getElementById('keyboard-shortcuts');
    if (shortcuts) {
        shortcuts.classList.remove('show');
    }
}

function toggleKeyboardShortcuts() {
    const shortcuts = document.getElementById('keyboard-shortcuts');
    if (shortcuts) {
        shortcuts.classList.toggle('show');
    }
}

// 导出全局函数供HTML调用
window.toggleTodo = toggleTodo;
window.deleteTodo = deleteTodo;
window.logout = logout;
window.toggleTheme = toggleTheme;
