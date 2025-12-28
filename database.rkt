#lang racket

;; 数据库操作模块
;; 提供TODO应用的所有数据库相关功能

(require db)

;; 导出的函数
(provide init-database
         add-todo
         get-all-todos
         update-todo-status
         delete-todo
         get-todo-by-id)

;; 数据库连接对象
(define db-connection #f)

;; 初始化数据库
;; 创建数据库文件和todos表
(define (init-database)
  ;; 连接到SQLite数据库，如果文件不存在会自动创建
  (set! db-connection (sqlite3-connect #:database "todo.db" #:mode 'create))
  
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
  
  (displayln "数据库初始化完成"))

;; 添加新的TODO项目
;; 参数：title - 标题，description - 描述
;; 返回：新创建的TODO的ID
(define (add-todo title description)
  (query-exec db-connection
              "INSERT INTO todos (title, description) VALUES (?, ?)"
              title description)
  
  ;; 获取刚插入的记录ID
  (query-value db-connection "SELECT last_insert_rowid()"))

;; 获取所有TODO项目
;; 返回：包含所有TODO项目的列表
(define (get-all-todos)
  (query-rows db-connection
              "SELECT id, title, description, completed, created_at, updated_at 
               FROM todos 
               ORDER BY created_at DESC"))

;; 根据ID获取特定的TODO项目
;; 参数：todo-id - TODO项目的ID
;; 返回：TODO项目的详细信息，如果不存在则返回#f
(define (get-todo-by-id todo-id)
  (define result (query-maybe-row db-connection
                                  "SELECT id, title, description, completed, created_at, updated_at 
                                   FROM todos 
                                   WHERE id = ?"
                                  todo-id))
  result)

;; 更新TODO项目的完成状态
;; 参数：todo-id - TODO项目的ID，completed - 新的完成状态（布尔值）
;; 返回：受影响的行数
(define (update-todo-status todo-id completed)
  ;; 将布尔值转换为整数（SQLite兼容）
  (define completed-int (if completed 1 0))
  (query-exec db-connection
              "UPDATE todos 
               SET completed = ?, updated_at = CURRENT_TIMESTAMP 
               WHERE id = ?"
              completed-int todo-id))

;; 删除TODO项目
;; 参数：todo-id - 要删除的TODO项目的ID
;; 返回：受影响的行数
(define (delete-todo todo-id)
  (query-exec db-connection
              "DELETE FROM todos WHERE id = ?"
              todo-id))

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