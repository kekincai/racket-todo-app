// Racket TODO 应用 JavaScript

// 获取URL中的会话ID
const urlParams = new URLSearchParams(window.location.search);
const sessionId = urlParams.get('session_id');

// 添加会话参数到URL
function addSessionParam(url) {
    return sessionId ? url + (url.includes('?') ? '&' : '?') + 'session_id=' + sessionId : url;
}

// 切换TODO完成状态
async function toggleTodo(id, completed) {
    const response = await fetch(addSessionParam('/api/todos/' + id), {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ completed: completed })
    });
    if (response.ok) {
        window.location.href = sessionId ? '/?session_id=' + sessionId : '/';
    }
}

// 删除TODO
async function deleteTodo(id) {
    if (confirm('确定删除？')) {
        const response = await fetch(addSessionParam('/api/todos/' + id), { method: 'DELETE' });
        if (response.ok) {
            window.location.href = sessionId ? '/?session_id=' + sessionId : '/';
        }
    }
}

// 登出
function logout() {
    fetch(addSessionParam('/api/logout'), { method: 'POST' })
        .then(function (response) {
            if (response.ok) {
                window.location.href = '/';
            } else {
                alert('登出失败');
            }
        })
        .catch(function (error) {
            alert('网络错误');
        });
}

// DOM加载完成后绑定事件
document.addEventListener('DOMContentLoaded', function () {
    // 绑定添加TODO表单
    var addForm = document.getElementById('add-form');
    if (addForm) {
        addForm.addEventListener('submit', async function (e) {
            e.preventDefault();
            var title = document.getElementById('title').value;
            var description = document.getElementById('description').value;

            var response = await fetch(addSessionParam('/api/todos'), {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ title: title, description: description })
            });

            if (response.ok) {
                window.location.href = sessionId ? '/?session_id=' + sessionId : '/';
            } else {
                alert('添加失败');
            }
        });
    }

    // 绑定登录表单
    var loginForm = document.getElementById('login-form');
    if (loginForm) {
        loginForm.addEventListener('submit', async function (e) {
            e.preventDefault();
            var username = document.getElementById('username').value;
            var password = document.getElementById('password').value;
            var errorDiv = document.getElementById('error-message');

            try {
                var response = await fetch('/api/login', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ username: username, password: password })
                });

                var result = await response.json();

                if (response.ok && result.session_id) {
                    window.location.href = '/?session_id=' + result.session_id;
                } else {
                    errorDiv.textContent = result.error || '登录失败';
                }
            } catch (error) {
                errorDiv.textContent = '网络错误，请重试';
            }
        });
    }
});
