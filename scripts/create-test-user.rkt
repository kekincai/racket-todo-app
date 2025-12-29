#lang racket

;; 创建测试用户脚本

(require db
         file/sha1
         "../src/logger.rkt")

;; 生成随机盐值
(define (generate-salt)
  (bytes->hex-string (make-bytes 16 (random 256))))

;; 密码哈希
(define (hash-password password salt)
  (bytes->hex-string 
   (sha1-bytes (string->bytes/utf-8 (string-append password salt)))))

;; 创建测试用户
(define (create-test-user)
  (displayln "=== 创建测试用户 ===")
  
  ;; 连接数据库
  (define db-conn (sqlite3-connect #:database "../todo.db" #:mode 'create))
  
  ;; 确保用户表存在
  (query-exec db-conn
              "CREATE TABLE IF NOT EXISTS users (
                 id INTEGER PRIMARY KEY AUTOINCREMENT,
                 username TEXT UNIQUE NOT NULL,
                 email TEXT UNIQUE NOT NULL,
                 password_hash TEXT NOT NULL,
                 salt TEXT NOT NULL,
                 created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                 updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                 is_active BOOLEAN DEFAULT TRUE
               )")
  
  ;; 测试用户信息
  (define username "testuser")
  (define email "test@example.com")
  (define password "test123")
  
  ;; 生成盐值和密码哈希
  (define salt (generate-salt))
  (define password-hash (hash-password password salt))
  
  ;; 检查用户是否已存在
  (define existing-user (query-maybe-value db-conn
                                          "SELECT id FROM users WHERE username = ?"
                                          username))
  
  (if existing-user
      (displayln (string-append "用户 " username " 已存在，ID: " (number->string existing-user)))
      (let ()
        ;; 插入新用户
        (query-exec db-conn
                    "INSERT INTO users (username, email, password_hash, salt) VALUES (?, ?, ?, ?)"
                    username email password-hash salt)
        
        (let ([user-id (query-value db-conn "SELECT last_insert_rowid()")])
          (displayln (string-append "成功创建测试用户:"))
          (displayln (string-append "  用户名: " username))
          (displayln (string-append "  邮箱: " email))
          (displayln (string-append "  密码: " password))
          (displayln (string-append "  用户ID: " (number->string user-id))))))
  
  ;; 创建几个测试TODO项目
  (displayln "\n=== 创建测试TODO项目 ===")
  
  ;; 确保todos表有user_id字段
  (with-handlers ([exn:fail? (lambda (e) 
                               (displayln "todos表已包含user_id字段或添加失败"))])
    (query-exec db-conn "ALTER TABLE todos ADD COLUMN user_id INTEGER REFERENCES users(id)"))
  
  ;; 获取用户ID
  (let ([user-id (query-value db-conn "SELECT id FROM users WHERE username = ?" username)])
    
    ;; 插入测试TODO项目
    (define test-todos 
      '(("学习Racket语言" "深入学习函数式编程")
        ("完成TODO应用" "实现用户认证和权限管理")
        ("写技术博客" "分享Racket开发经验")
        ("代码重构" "优化数据库查询性能")))
    
    (for ([todo test-todos])
      (define title (first todo))
      (define description (second todo))
      (query-exec db-conn
                  "INSERT INTO todos (title, description, user_id, completed) VALUES (?, ?, ?, ?)"
                  title description user-id (if (< (random) 0.3) 1 0))
      (displayln (string-append "  创建TODO: " title))))
  
  ;; 关闭数据库连接
  (disconnect db-conn)
  
  (displayln "\n=== 测试用户创建完成 ===")
  (displayln "现在你可以使用以下信息登录:")
  (displayln "  用户名: testuser")
  (displayln "  密码: test123")
  (displayln "  访问: http://localhost:8080/login"))

;; 运行脚本
(create-test-user)