#lang racket

;; 数据库操作单元测试

(require "../src/test-framework.rkt"
         "../src/database.rkt"
         db)

(provide run-database-tests)

;; 测试数据库连接
(define test-db-connection #f)

;; 设置测试数据库
(define (setup-test-database)
  ;; 使用内存数据库进行测试
  (set! test-db-connection (sqlite3-connect #:database ":memory:"))
  
  ;; 创建测试表
  (query-exec test-db-connection
              "CREATE TABLE todos (
                 id INTEGER PRIMARY KEY AUTOINCREMENT,
                 title TEXT NOT NULL,
                 description TEXT,
                 completed BOOLEAN DEFAULT FALSE,
                 created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                 updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
               )"))

;; 清理测试数据库
(define (cleanup-test-database)
  (when test-db-connection
    (disconnect test-db-connection)
    (set! test-db-connection #f)))

;; 数据验证测试
(test-suite "数据验证测试"
  
  (test-case "验证有效标题"
    (assert-false (validate-title "有效的标题")))
  
  (test-case "验证空标题"
    (assert-equal "标题不能为空" (validate-title "")))
  
  (test-case "验证空白标题"
    (assert-equal "标题不能为空" (validate-title "   ")))
  
  (test-case "验证过长标题"
    (define long-title (make-string 101 #\a))
    (assert-equal "标题长度不能超过100个字符" (validate-title long-title)))
  
  (test-case "验证非字符串标题"
    (assert-equal "标题必须是字符串" (validate-title 123)))
  
  (test-case "验证有效描述"
    (assert-false (validate-description "有效的描述")))
  
  (test-case "验证空描述"
    (assert-false (validate-description "")))
  
  (test-case "验证过长描述"
    (define long-desc (make-string 501 #\a))
    (assert-equal "描述长度不能超过500个字符" (validate-description long-desc)))
  
  (test-case "验证非字符串描述"
    (assert-equal "描述必须是字符串" (validate-description 123))))

;; TODO ID验证测试
(test-suite "TODO ID验证测试"
  
  (test-case "验证有效ID"
    (assert-equal 123 (validate-todo-id "123")))
  
  (test-case "验证无效ID格式"
    (assert-equal "无效的TODO ID格式" (validate-todo-id "abc")))
  
  (test-case "验证负数ID"
    (assert-equal "TODO ID必须大于0" (validate-todo-id "-1")))
  
  (test-case "验证零ID"
    (assert-equal "TODO ID必须大于0" (validate-todo-id "0")))
  
  (test-case "验证浮点数ID"
    (assert-equal "TODO ID必须是整数" (validate-todo-id "1.5"))))

;; HTML清理测试
(test-suite "HTML清理测试"
  
  (test-case "清理基本HTML标签"
    (assert-equal "&lt;script&gt;alert(&#x27;xss&#x27;)&lt;/script&gt;" 
                  (sanitize-input "<script>alert('xss')</script>")))
  
  (test-case "清理HTML属性"
    (assert-equal "&lt;img src=x onerror=alert(1)&gt;" 
                  (sanitize-input "<img src=x onerror=alert(1)>")))
  
  (test-case "清理引号"
    (assert-equal "Hello &quot;World&quot;" 
                  (sanitize-input "Hello \"World\"")))
  
  (test-case "清理单引号"
    (assert-equal "Hello &#x27;World&#x27;" 
                  (sanitize-input "Hello 'World'")))
  
  (test-case "清理空白字符"
    (assert-equal "trimmed text" 
                  (sanitize-input "  trimmed text  ")))
  
  (test-case "处理非字符串输入"
    (assert-equal "" (sanitize-input 123))))

;; 模拟数据库操作测试（不依赖实际数据库）
(test-suite "数据库操作逻辑测试"
  
  (test-case "添加TODO验证失败"
    (assert-error (lambda () (add-todo "" "描述")) "空标题应该抛出异常"))
  
  (test-case "添加TODO标题过长"
    (define long-title (make-string 101 #\a))
    (assert-error (lambda () (add-todo long-title "描述")) "过长标题应该抛出异常"))
  
  (test-case "添加TODO描述过长"
    (define long-desc (make-string 501 #\a))
    (assert-error (lambda () (add-todo "标题" long-desc)) "过长描述应该抛出异常")))

;; 运行所有数据库测试
(define (run-database-tests)
  (displayln "开始运行数据库单元测试...")
  ;; 不调用 run-tests，让主程序统一处理结果
  (displayln "数据库单元测试完成"))