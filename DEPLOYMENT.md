# 部署说明

## 本地开发环境

### 快速启动
```bash
# 1. 进入项目目录
cd racket-todo-app

# 2. 启动应用
./run.sh

# 3. 访问应用
# 浏览器打开: http://localhost:8080
```

### 手动启动
```bash
# 1. 检查Racket版本
racket --version

# 2. 安装依赖（如果需要）
raco pkg install web-server
raco pkg install db

# 3. 启动应用
racket main.rkt
```

## 生产环境部署

### 系统要求
- Racket 8.0+
- 足够的磁盘空间存储SQLite数据库
- 网络端口8080可用

### 部署步骤

1. **准备服务器环境**
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install racket

# CentOS/RHEL
sudo yum install racket

# macOS
brew install racket
```

2. **部署应用代码**
```bash
# 克隆或上传代码到服务器
git clone <repository-url> /opt/racket-todo-app
cd /opt/racket-todo-app

# 设置执行权限
chmod +x run.sh
chmod +x test-api.sh
```

3. **配置服务**

创建systemd服务文件 `/etc/systemd/system/racket-todo.service`:
```ini
[Unit]
Description=Racket TODO Application
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/racket-todo-app
ExecStart=/usr/bin/racket main.rkt
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

4. **启动服务**
```bash
# 重载systemd配置
sudo systemctl daemon-reload

# 启动服务
sudo systemctl start racket-todo

# 设置开机自启
sudo systemctl enable racket-todo

# 查看服务状态
sudo systemctl status racket-todo
```

### 反向代理配置

使用Nginx作为反向代理：

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### SSL配置（可选）

使用Let's Encrypt获取免费SSL证书：
```bash
# 安装certbot
sudo apt install certbot python3-certbot-nginx

# 获取证书
sudo certbot --nginx -d your-domain.com

# 自动续期
sudo crontab -e
# 添加: 0 12 * * * /usr/bin/certbot renew --quiet
```

## Docker部署（可选）

创建 `Dockerfile`:
```dockerfile
FROM racket/racket:8.18

WORKDIR /app
COPY . .

RUN raco pkg install --auto web-server db

EXPOSE 8080

CMD ["racket", "main.rkt"]
```

创建 `docker-compose.yml`:
```yaml
version: '3.8'
services:
  racket-todo:
    build: .
    ports:
      - "8080:8080"
    volumes:
      - ./data:/app/data
    restart: unless-stopped
```

部署命令：
```bash
docker-compose up -d
```

## 监控和维护

### 日志查看
```bash
# systemd服务日志
sudo journalctl -u racket-todo -f

# 应用日志（如果有）
tail -f /var/log/racket-todo.log
```

### 数据库备份
```bash
# 备份SQLite数据库
cp todo.db todo.db.backup.$(date +%Y%m%d_%H%M%S)

# 定期备份脚本
#!/bin/bash
BACKUP_DIR="/opt/backups/racket-todo"
mkdir -p $BACKUP_DIR
cp /opt/racket-todo-app/todo.db $BACKUP_DIR/todo.db.$(date +%Y%m%d_%H%M%S)
# 保留最近30天的备份
find $BACKUP_DIR -name "todo.db.*" -mtime +30 -delete
```

### 性能监控
```bash
# 检查端口占用
netstat -tlnp | grep :8080

# 检查进程状态
ps aux | grep racket

# 检查系统资源
top -p $(pgrep racket)
```

## 故障排除

### 常见问题

1. **端口被占用**
```bash
sudo lsof -i :8080
sudo kill -9 <PID>
```

2. **权限问题**
```bash
sudo chown -R www-data:www-data /opt/racket-todo-app
sudo chmod 755 /opt/racket-todo-app
```

3. **数据库锁定**
```bash
# 检查数据库文件权限
ls -la todo.db
# 确保应用有读写权限
chmod 664 todo.db
```

4. **内存不足**
```bash
# 检查内存使用
free -h
# 如果需要，添加swap空间
sudo fallocate -l 1G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

## 安全建议

1. **防火墙配置**
```bash
# 只允许必要的端口
sudo ufw allow ssh
sudo ufw allow 80
sudo ufw allow 443
sudo ufw enable
```

2. **定期更新**
```bash
# 更新系统包
sudo apt update && sudo apt upgrade

# 更新Racket包
raco pkg update --all
```

3. **访问控制**
- 使用强密码
- 配置SSH密钥认证
- 定期审查访问日志

4. **数据保护**
- 定期备份数据库
- 使用HTTPS加密传输
- 限制数据库文件访问权限