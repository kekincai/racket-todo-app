#lang racket

;; 用户认证模块
;; 提供用户注册、登录、会话管理功能

(require db
         file/sha1
         "logger.rkt")

;; 导出函数
(provide init-auth-database
         register-user
         authenticate-user
         validate-username
         validate-password
         validate-email
         hash-password
         verify-password
         create-session
         validate-session
         destroy-session
         get-user-by-id
         get-user-by-username)

;; 外部数据库连接（从database.rkt获取）
(define auth-db-connection #f)

;; 会话存储（简单的内存存储，生产环境应使用数据库或Redis）
(define sessions (make-hash))

;; 会话过期时间（秒）
(define session-timeout (* 24 60 60)) ; 24小时

;; 初始化认证相关的数据库表
(define (init-auth-database db-conn)
  (set! auth-db-connection db-conn)
  
  ;; 创建用户表
  (query-exec auth-db-connection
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
  
  ;; 创建会话表（可选，这里我们使用内存存储）
  (query-exec auth-db-connection
              "CREATE TABLE IF NOT EXISTS sessions (
                 id TEXT PRIMARY KEY,
                 user_id INTEGER NOT NULL,
                 created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                 expires_at DATETIME NOT NULL,
                 FOREIGN KEY (user_id) REFERENCES users (id)
               )")
  
  ;; 修改todos表，添加用户关联
  (with-handlers ([exn:fail? (lambda (e) 
                               (log-info "todos表已包含user_id字段或添加失败"))])
    (query-exec auth-db-connection
                "ALTER TABLE todos ADD COLUMN user_id INTEGER REFERENCES users(id)"))
  
  (log-database-operation "认证系统初始化" "创建用户表和会话表")
  (displayln "用户认证系统初始化完成"))

;; 用户名验证
(define (validate-username username)
  (cond
    [(not (string? username)) "用户名必须是字符串"]
    [(< (string-length username) 3) "用户名至少需要3个字符"]
    [(> (string-length username) 30) "用户名不能超过30个字符"]
    [(not (regexp-match #rx"^[a-zA-Z0-9_]+$" username)) "用户名只能包含字母、数字和下划线"]
    [else #f]))

;; 密码验证
(define (validate-password password)
  (cond
    [(not (string? password)) "密码必须是字符串"]
    [(< (string-length password) 6) "密码至少需要6个字符"]
    [(> (string-length password) 100) "密码不能超过100个字符"]
    [(not (regexp-match #rx"[A-Za-z]" password)) "密码必须包含至少一个字母"]
    [(not (regexp-match #rx"[0-9]" password)) "密码必须包含至少一个数字"]
    [else #f]))

;; 邮箱验证
(define (validate-email email)
  (log-info (string-append "验证邮箱: " (if (string? email) email "非字符串")))
  (cond
    [(not (string? email)) "邮箱必须是字符串"]
    [(> (string-length email) 100) "邮箱长度不能超过100个字符"]
    [(not (string-contains? email "@")) "邮箱格式不正确"]
    [(not (string-contains? email ".")) "邮箱格式不正确"]
    [else #f]))

;; 生成随机盐值
(define (generate-salt)
  (bytes->hex-string (make-bytes 16 (random 256))))

;; 密码哈希
(define (hash-password password salt)
  (bytes->hex-string 
   (sha1-bytes (string->bytes/utf-8 (string-append password salt)))))

;; 验证密码
(define (verify-password password hash salt)
  (string=? (hash-password password salt) hash))

;; 检查用户名是否已存在
(define (username-exists? username)
  (define result (query-maybe-value auth-db-connection
                                   "SELECT id FROM users WHERE username = ?"
                                   username))
  (not (eq? result #f)))

;; 检查邮箱是否已存在
(define (email-exists? email)
  (define result (query-maybe-value auth-db-connection
                                   "SELECT id FROM users WHERE email = ?"
                                   email))
  (not (eq? result #f)))

;; 用户注册
(define (register-user username email password)
  ;; 验证输入
  (define username-error (validate-username username))
  (define email-error (validate-email email))
  (define password-error (validate-password password))
  
  (cond
    [username-error (error username-error)]
    [email-error (error email-error)]
    [password-error (error password-error)]
    [(username-exists? username) (error "用户名已存在")]
    [(email-exists? email) (error "邮箱已被注册")]
    [else
     ;; 生成盐值和密码哈希
     (define salt (generate-salt))
     (define password-hash (hash-password password salt))
     
     ;; 插入用户数据
     (query-exec auth-db-connection
                 "INSERT INTO users (username, email, password_hash, salt) VALUES (?, ?, ?, ?)"
                 username email password-hash salt)
     
     (define user-id (query-value auth-db-connection "SELECT last_insert_rowid()"))
     (log-info (string-append "新用户注册: " username " (ID: " (number->string user-id) ")"))
     user-id]))

;; 用户认证
(define (authenticate-user username password)
  (define user (query-maybe-row auth-db-connection
                               "SELECT id, username, password_hash, salt, is_active 
                                FROM users 
                                WHERE username = ?"
                               username))
  (cond
    [(not user) #f] ; 用户不存在
    [(not (vector-ref user 4)) #f] ; 用户被禁用
    [(verify-password password (vector-ref user 2) (vector-ref user 3))
     ;; 密码正确，返回用户信息
     (log-info (string-append "用户登录成功: " username))
     (hash 'id (vector-ref user 0)
           'username (vector-ref user 1))]
    [else 
     (log-warning (string-append "用户登录失败: " username " - 密码错误"))
     #f]))

;; 生成会话ID
(define (generate-session-id)
  (bytes->hex-string (make-bytes 32 (random 256))))

;; 创建用户会话
(define (create-session user-id)
  (define session-id (generate-session-id))
  (define expires-at (+ (current-seconds) session-timeout))
  
  ;; 存储会话信息
  (hash-set! sessions session-id 
             (hash 'user-id user-id
                   'created-at (current-seconds)
                   'expires-at expires-at))
  
  (log-info (string-append "创建会话: " session-id " (用户ID: " (number->string user-id) ")"))
  session-id)

;; 验证会话
(define (validate-session session-id)
  (define session (hash-ref sessions session-id #f))
  (cond
    [(not session) #f] ; 会话不存在
    [(> (current-seconds) (hash-ref session 'expires-at)) 
     ;; 会话过期，删除
     (hash-remove! sessions session-id)
     (log-info (string-append "会话过期: " session-id))
     #f]
    [else 
     ;; 会话有效，返回用户ID
     (hash-ref session 'user-id)]))

;; 销毁会话
(define (destroy-session session-id)
  (when (hash-has-key? sessions session-id)
    (hash-remove! sessions session-id)
    (log-info (string-append "销毁会话: " session-id))))

;; 根据ID获取用户信息
(define (get-user-by-id user-id)
  (query-maybe-row auth-db-connection
                   "SELECT id, username, email, created_at, is_active 
                    FROM users 
                    WHERE id = ?"
                   user-id))

;; 根据用户名获取用户信息
(define (get-user-by-username username)
  (query-maybe-row auth-db-connection
                   "SELECT id, username, email, created_at, is_active 
                    FROM users 
                    WHERE username = ?"
                   username))