#lang racket

;; 数据库操作模块
;; 提供TODO应用的所有数据库相关功能

(require db
         "logger.rkt"
         "auth.rkt")

;; 数据验证函数
;; 验证TODO标题
(define (validate-title title)
  (cond
    [(not (string? title)) "标题必须是字符串"]
    [(string=? (string-trim title) "") "标题不能为空"]
    [(> (string-length title) 100) "标题长度不能超过100个字符"]
    [(< (string-length title) 1) "标题至少需要1个字符"]
    [else #f])) ; 返回#f表示验证通过

;; 验证TODO描述
(define (validate-description description)
  (cond
    [(not (string? description)) "描述必须是字符串"]
    [(> (string-length description) 500) "描述长度不能超过500个字符"]
    [else #f])) ; 返回#f表示验证通过

;; 验证TODO ID
(define (validate-todo-id id-str)
  (define id (string->number id-str))
  (cond
    [(not id) "无效的TODO ID格式"]
    [(not (integer? id)) "TODO ID必须是整数"]
    [(< id 1) "TODO ID必须大于0"]
    [else id])) ; 返回转换后的数字

;; 清理和转义HTML内容，防止XSS攻击
(define (sanitize-html-string str)
  (if (string? str)
      (string-replace
       (string-replace
        (string-replace
         (string-replace
          (string-replace str "&" "&amp;")
          "<" "&lt;")
         ">" "&gt;")
        "\"" "&quot;")
       "'" "&#x27;")
      ""))

;; 清理用户输入
(define (sanitize-input input)
  (if (string? input)
      (sanitize-html-string (string-trim input))
      ""))

;; 数据库连接对象
(define db-connection #f)

;; 初始化数据库
;; 创建数据库文件和todos表
(define (init-database)
  ;; 连接到SQLite数据库，如果文件不存在会自动创建
  (set! db-connection (sqlite3-connect #:database "../todo.db" #:mode 'create))
  
  ;; 创建todos表，如果不存在的话
  (query-exec db-connection
              "CREATE TABLE IF NOT EXISTS todos (
                 id INTEGER PRIMARY KEY AUTOINCREMENT,
                 title TEXT NOT NULL,
                 description TEXT,
                 completed BOOLEAN DEFAULT FALSE,
                 created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                 updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
               )")
  
  ;; 初始化用户认证系统
  (init-auth-database db-connection)
  
  (log-database-operation "数据库初始化" "创建todos表和用户认证系统")
  (displayln "数据库初始化完成"))

;; 添加新的TODO项目（带验证和用户关联）
;; 参数：title - 标题，description - 描述，user-id - 用户ID
;; 返回：成功时返回新创建的TODO的ID，失败时返回错误信息
(define (add-todo title description [user-id #f])
  ;; 清理输入
  (define clean-title (sanitize-input title))
  (define clean-description (sanitize-input description))
  
  ;; 验证输入
  (define title-error (validate-title clean-title))
  (define desc-error (validate-description clean-description))
  
  (cond
    [title-error 
     (log-warning (string-append "添加TODO失败: " title-error))
     (error title-error)]
    [desc-error 
     (log-warning (string-append "添加TODO失败: " desc-error))
     (error desc-error)]
    [else
     ;; 验证通过，插入数据库
     (if user-id
         (query-exec db-connection
                     "INSERT INTO todos (title, description, user_id) VALUES (?, ?, ?)"
                     clean-title clean-description user-id)
         (query-exec db-connection
                     "INSERT INTO todos (title, description) VALUES (?, ?)"
                     clean-title clean-description))
     
     ;; 获取刚插入的记录ID
     (define new-id (query-value db-connection "SELECT last_insert_rowid()"))
     (log-database-operation "添加TODO" 
                            (string-append "ID: " (number->string new-id) 
                                          ", 标题: " clean-title
                                          (if user-id 
                                              (string-append ", 用户ID: " (number->string user-id))
                                              "")))
     new-id]))

;; 导出的函数
(provide init-database
         add-todo
         get-all-todos
         update-todo-status
         delete-todo
         get-todo-by-id
         validate-title
         validate-description
         validate-todo-id
         sanitize-input)

;; 获取所有TODO项目（支持用户过滤）
;; 参数：user-id - 可选，如果提供则只返回该用户的TODO
;; 返回：包含所有TODO项目的列表
(define (get-all-todos [user-id #f])
  (if user-id
      (begin
        (log-database-operation "查询用户TODO" (string-append "用户ID: " (number->string user-id)))
        (query-rows db-connection
                    "SELECT id, title, description, completed, created_at, updated_at, user_id 
                     FROM todos 
                     WHERE user_id = ? OR user_id IS NULL
                     ORDER BY created_at DESC"
                    user-id))
      (begin
        (log-database-operation "查询所有TODO")
        (query-rows db-connection
                    "SELECT id, title, description, completed, created_at, updated_at, user_id 
                     FROM todos 
                     ORDER BY created_at DESC"))))

;; 根据ID获取特定的TODO项目
;; 参数：todo-id - TODO项目的ID，user-id - 可选，用于权限检查
;; 返回：TODO项目的详细信息，如果不存在或无权限则返回#f
(define (get-todo-by-id todo-id [user-id #f])
  (if user-id
      (begin
        (log-database-operation "查询用户TODO" 
                               (string-append "ID: " (number->string todo-id) 
                                             ", 用户ID: " (number->string user-id)))
        (query-maybe-row db-connection
                         "SELECT id, title, description, completed, created_at, updated_at, user_id 
                          FROM todos 
                          WHERE id = ? AND (user_id = ? OR user_id IS NULL)"
                         todo-id user-id))
      (begin
        (log-database-operation "查询TODO" (string-append "ID: " (number->string todo-id)))
        (query-maybe-row db-connection
                         "SELECT id, title, description, completed, created_at, updated_at, user_id 
                          FROM todos 
                          WHERE id = ?"
                         todo-id))))

;; 更新TODO项目的完成状态（带权限检查）
;; 参数：todo-id - TODO项目的ID，completed - 新的完成状态（布尔值），user-id - 可选，用于权限检查
;; 返回：受影响的行数
(define (update-todo-status todo-id completed [user-id #f])
  ;; 将布尔值转换为整数（SQLite兼容）
  (define completed-int (if completed 1 0))
  
  (if user-id
      (query-exec db-connection
                  "UPDATE todos 
                   SET completed = ?, updated_at = CURRENT_TIMESTAMP 
                   WHERE id = ? AND (user_id = ? OR user_id IS NULL)"
                  completed-int todo-id user-id)
      (query-exec db-connection
                  "UPDATE todos 
                   SET completed = ?, updated_at = CURRENT_TIMESTAMP 
                   WHERE id = ?"
                  completed-int todo-id))
  
  (log-database-operation "更新TODO状态" 
                         (string-append "ID: " (number->string todo-id) 
                                       ", 完成状态: " (if completed "已完成" "未完成")
                                       (if user-id 
                                           (string-append ", 用户ID: " (number->string user-id))
                                           ""))))

;; 删除TODO项目（带权限检查）
;; 参数：todo-id - 要删除的TODO项目的ID，user-id - 可选，用于权限检查
;; 返回：受影响的行数
(define (delete-todo todo-id [user-id #f])
  (if user-id
      (query-exec db-connection
                  "DELETE FROM todos WHERE id = ? AND (user_id = ? OR user_id IS NULL)"
                  todo-id user-id)
      (query-exec db-connection
                  "DELETE FROM todos WHERE id = ?"
                  todo-id))
  
  (log-database-operation "删除TODO" 
                         (string-append "ID: " (number->string todo-id)
                                       (if user-id 
                                           (string-append ", 用户ID: " (number->string user-id))
                                           ""))))

;; 关闭数据库连接（程序结束时调用）
(define (close-database)
  (when db-connection
    (disconnect db-connection)
    (set! db-connection #f)
    (displayln "数据库连接已关闭")))

;; 程序退出时自动关闭数据库连接
(exit-handler (lambda (v)
                (close-database)
                v))