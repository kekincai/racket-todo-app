# Racket TODO 网站

这是一个使用Racket语言开发的简单TODO网站，用于教学目的。实现了完整的CRUD功能，使用SQLite数据库存储数据。

## 功能特性

- ✅ 添加新的TODO项目
- ✅ 查看所有TODO项目
- ✅ 更新TODO项目状态（完成/未完成）
- ✅ 删除TODO项目
- ✅ 使用SQLite数据库持久化存储
- ✅ 响应式Web界面
- ✅ RESTful API设计

## 技术栈

- **后端**: Racket + web-server库
- **数据库**: SQLite
- **前端**: HTML + CSS + JavaScript (原生)

## 项目结构

```
racket-todo-app/
├── README.md              # 项目说明文档
├── .gitignore            # Git忽略文件配置
├── main.rkt              # 主程序入口
├── database.rkt          # 数据库操作模块
├── web-server.rkt        # Web服务器模块
├── static/               # 静态资源目录
│   ├── style.css        # 样式文件
│   └── script.js        # JavaScript文件
├── run.sh               # 启动脚本
├── test-api.sh          # API测试脚本
├── todo.db              # SQLite数据库文件（运行时生成）
└── 项目总结.md           # 详细的项目总结文档
```

## 环境要求

- Racket 8.0 或更高版本
- 支持的操作系统：macOS, Linux, Windows

## 安装和运行

### 1. 安装Racket

访问 [Racket官网](https://racket-lang.org/) 下载并安装Racket。

### 2. 克隆项目

```bash
git clone <repository-url>
cd racket-todo-app
```

### 3. 安装依赖包

项目会自动检查并安装必要的依赖包：
- `web-server` - Web服务器功能
- `db` - 数据库操作功能

### 4. 运行应用

#### 方法1：使用启动脚本（推荐）
```bash
chmod +x run.sh
./run.sh
```

#### 方法2：直接运行主程序
```bash
racket main.rkt
```

### 5. 访问应用

启动成功后，在浏览器中访问：
- **Web界面**: http://localhost:8080
- **API端点**: http://localhost:8080/api/todos

### 6. 停止服务器

在终端中按 `Ctrl+C` 停止服务器。

## API文档

### 获取所有TODO项目
```http
GET /api/todos
```

**响应示例**:
```json
[
  {
    "id": 1,
    "title": "学习Racket",
    "description": "完成TODO应用的开发",
    "completed": 0,
    "created_at": "2025-12-28 16:36:33",
    "updated_at": "2025-12-28 16:36:33"
  }
]
```

### 添加新的TODO项目
```http
POST /api/todos
Content-Type: application/json

{
  "title": "任务标题",
  "description": "任务描述（可选）"
}
```

**响应示例**:
```json
{
  "id": 2,
  "message": "TODO添加成功"
}
```

### 更新TODO项目状态
```http
PUT /api/todos/:id
Content-Type: application/json

{
  "completed": true
}
```

**响应示例**:
```json
{
  "message": "TODO状态更新成功"
}
```

### 删除TODO项目
```http
DELETE /api/todos/:id
```

**响应示例**:
```json
{
  "message": "TODO删除成功"
}
```

## 测试

### API功能测试

运行API测试脚本（需要先启动服务器）：
```bash
chmod +x test-api.sh
./test-api.sh
```

### 手动测试

1. 启动服务器
2. 在浏览器中访问 http://localhost:8080
3. 测试以下功能：
   - 添加新任务
   - 标记任务完成/未完成
   - 删除任务

## 数据库设计

### todos表结构
```sql
CREATE TABLE todos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    description TEXT,
    completed BOOLEAN DEFAULT FALSE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

## 开发说明

### 代码结构

- **main.rkt**: 程序入口，负责初始化数据库和启动Web服务器
- **database.rkt**: 数据库操作模块，提供所有CRUD功能
- **web-server.rkt**: Web服务器模块，处理HTTP请求和响应
- **static/**: 静态资源文件，包含CSS样式和JavaScript代码

### 模块化设计

项目采用模块化设计，每个模块职责单一：

```racket
;; database.rkt - 数据库操作
(provide init-database add-todo get-all-todos update-todo-status delete-todo)

;; web-server.rkt - Web服务器
(provide start-server)

;; main.rkt - 主程序协调
(require "database.rkt" "web-server.rkt")
```

### 错误处理

项目包含完善的错误处理机制：
- 数据库连接错误处理
- HTTP请求参数验证
- JSON解析错误处理
- 用户输入验证

## 教学价值

这个项目适合用于以下教学场景：

1. **Racket语言入门**: 展示函数式编程、模块系统、数据结构操作
2. **Web开发基础**: HTTP协议、RESTful API、前后端交互
3. **数据库操作**: SQL基础、数据持久化、类型转换
4. **软件工程实践**: 模块化设计、错误处理、测试方法

## 扩展建议

- 添加用户认证系统
- 实现任务分类和标签功能
- 添加任务优先级和截止日期
- 支持任务搜索和过滤
- 实现数据导入导出功能

## 故障排除

### 常见问题

1. **端口被占用**
   ```bash
   # 查找占用8080端口的进程
   lsof -i :8080
   # 终止进程
   kill -9 <PID>
   ```

2. **数据库权限问题**
   ```bash
   # 确保当前目录有写权限
   chmod 755 .
   ```

3. **依赖包缺失**
   ```bash
   # 手动安装依赖包
   raco pkg install web-server
   raco pkg install db
   ```

## 贡献指南

欢迎提交Issue和Pull Request来改进这个项目。

## 许可证

本项目仅用于教学目的，可自由使用和修改。

## 联系方式

如有问题或建议，请通过Issue联系。