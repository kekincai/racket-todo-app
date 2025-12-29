# Racket TODO 应用

一个使用Racket语言开发的完整TODO管理应用，具有用户认证、数据验证、日志记录和单元测试功能。

## 🚀 快速开始

### 启动应用
```bash
./start.sh
```

### 访问应用
打开浏览器访问：http://localhost:8080

### 测试账号
- 用户名：`testuser`
- 密码：`test123`

### 🎯 界面功能
- **主题切换**: 点击右上角主题按钮切换深色/浅色模式
- **键盘快捷键**: 
  - `Ctrl+N` - 新建任务
  - `Ctrl+Enter` - 提交表单
  - `Ctrl+D` - 切换主题
  - `F1` - 显示帮助
- **拖拽排序**: 拖拽任务项左侧的手柄进行排序

## 📁 精简后的项目结构

```
racket-todo-app/
├── src/                    # 核心源代码 (6个文件)
│   ├── main.rkt           # 应用入口
│   ├── database.rkt       # 数据库操作 (带验证和XSS防护)
│   ├── auth.rkt           # 用户认证 (会话管理)
│   ├── logger.rkt         # 日志系统 (多级别日志)
│   ├── web-server.rkt     # Web服务器 (内嵌HTML/CSS/JS)
│   └── test-framework.rkt # 自定义测试框架
├── static/                # 静态资源 (2个文件)
│   ├── style.css          # 现代化CSS样式
│   └── app.js             # 现代化JavaScript
├── tests/                  # 测试文件 (5个文件)
│   ├── run-tests.rkt      # 测试运行器 (43个测试)
│   ├── test-database.rkt  # 数据库测试
│   ├── test-logger.rkt    # 日志测试
│   ├── test-web-server.rkt# Web服务器测试
│   └── test-auth-complete.sh # 完整认证测试
├── scripts/               # 实用脚本 (2个文件)
│   ├── create-test-user.rkt # 创建测试用户
│   └── view-logs.sh       # 日志查看工具
├── docs/                  # 项目文档 (6个文件)
│   ├── 项目总结.md        # 功能总结
│   ├── 现代化界面功能.md  # 界面功能说明
│   ├── 项目清理总结.md    # 清理报告
│   ├── DEPLOYMENT.md      # 部署指南
│   ├── FEATURES.md        # 功能说明
│   └── TESTING.md         # 测试说明
├── screenshot/            # 界面截图 (2个文件)
│   ├── login.png          # 登录界面截图
│   └── todo.png           # TODO管理界面截图
├── logs/                  # 日志文件目录 (2个文件)
│   ├── todo-app.log       # 主日志文件
│   └── error.log          # 错误日志文件
├── start.sh               # 一键启动脚本
├── README.md              # 项目说明文档
├── .gitignore            # Git忽略配置
└── todo.db               # SQLite数据库文件
```

**总计：29个核心文件** (不包括.git目录)

## 📸 界面预览

### 登录界面
现代化的登录界面，支持深色/浅色主题切换：

![登录界面](screenshot/login.png)

### TODO管理界面
功能完整的任务管理界面，包含添加、编辑、删除和状态切换功能：

![TODO管理界面](screenshot/todo.png)

## ✨ 功能特性

### 🎨 现代化界面
- 响应式设计，支持移动端
- 深色/浅色主题切换
- CSS动画和过渡效果
- 键盘快捷键支持
- 拖拽排序功能（前端就绪）

### 🔐 用户认证系统
- 用户注册和登录
- 密码哈希保护
- 会话管理
- 权限控制

### 📝 TODO管理
- 添加、编辑、删除TODO项目
- 标记完成状态
- 用户数据隔离
- 实时界面更新

### 🛡️ 安全特性
- XSS防护
- SQL注入防护
- 输入数据验证
- HTML内容转义

### 📊 日志系统
- 多级别日志记录
- 请求响应时间追踪
- 错误日志分离
- 日志查看工具

### 🧪 测试框架
- 自定义单元测试框架
- 43个测试用例
- 100%测试通过率
- 自动化测试脚本

## 🛠️ 开发指南

### 运行测试
```bash
cd tests
./test.sh
```

### 查看日志
```bash
cd scripts
./view-logs.sh
```

### 创建测试用户
```bash
cd scripts
racket create-test-user.rkt
```

## 📚 文档

详细文档请查看 `docs/` 目录：

- [项目总结](docs/项目总结.md) - 完整的技术总结
- [现代化界面功能](docs/现代化界面功能.md) - 界面功能详细说明
- [项目清理总结](docs/项目清理总结.md) - 项目清理报告
- [部署指南](docs/DEPLOYMENT.md) - 部署说明
- [功能特性](docs/FEATURES.md) - 功能实现进度
- [测试文档](docs/TESTING.md) - 测试框架说明

## 🔧 技术栈

- **后端**: Racket
- **数据库**: SQLite
- **前端**: HTML + CSS + JavaScript
- **测试**: 自定义测试框架

## 📄 许可证

本项目仅供学习和教学使用。

## 🤝 贡献

欢迎提交Issue和Pull Request！

---

**享受使用Racket开发的乐趣！** 🎉