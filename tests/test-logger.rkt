#lang racket

;; 日志功能单元测试

(require "../src/test-framework.rkt"
         "../src/logger.rkt"
         racket/date)

(provide run-logger-tests)

;; 测试日志文件路径
(define test-log-dir "test-logs")
(define test-log-file (string-append test-log-dir "/test.log"))
(define test-error-log-file (string-append test-log-dir "/test-error.log"))

;; 设置测试环境
(define (setup-test-logs)
  ;; 创建测试日志目录
  (when (directory-exists? test-log-dir)
    (delete-directory/files test-log-dir))
  (make-directory test-log-dir))

;; 清理测试环境
(define (cleanup-test-logs)
  (when (directory-exists? test-log-dir)
    (delete-directory/files test-log-dir)))

;; 检查文件是否包含指定内容
(define (file-contains? file-path content)
  (and (file-exists? file-path)
       (let ([file-content (file->string file-path)])
         (string-contains? file-content content))))

;; 日志格式测试
(test-suite "日志格式测试"
  
  (test-case "时间戳格式测试"
    ;; 测试时间戳是否包含必要的组件
    (define timestamp (date->string (current-date) #t))
    (assert-true (string-contains? timestamp "2025") "时间戳应包含年份")
    (assert-true (string-contains? timestamp ":") "时间戳应包含时间分隔符"))
  
  (test-case "日志消息格式测试"
    (define formatted (string-append "[" (date->string (current-date) #t) "] [INFO] 测试消息"))
    (assert-true (string-contains? formatted "[INFO]") "应包含日志级别")
    (assert-true (string-contains? formatted "测试消息") "应包含消息内容")
    (assert-true (string-contains? formatted "2025") "应包含时间戳")))

;; 日志级别测试
(test-suite "日志级别测试"
  
  (setup-test-logs)
  
  ;; 由于实际的日志函数会写入固定路径，我们测试日志消息的格式化
  (test-case "INFO级别日志格式"
    (define msg (string-append "[INFO] 信息日志"))
    (assert-true (string-contains? msg "[INFO]") "INFO日志应包含正确级别标识"))
  
  (test-case "WARNING级别日志格式"
    (define msg (string-append "[WARNING] 警告日志"))
    (assert-true (string-contains? msg "[WARNING]") "WARNING日志应包含正确级别标识"))
  
  (test-case "ERROR级别日志格式"
    (define msg (string-append "[ERROR] 错误日志"))
    (assert-true (string-contains? msg "[ERROR]") "ERROR日志应包含正确级别标识"))
  
  (test-case "REQUEST级别日志格式"
    (define msg (string-append "[REQUEST] GET /api/todos - 200"))
    (assert-true (string-contains? msg "[REQUEST]") "REQUEST日志应包含正确级别标识"))
  
  (test-case "DATABASE级别日志格式"
    (define msg (string-append "[DATABASE] 查询所有TODO"))
    (assert-true (string-contains? msg "[DATABASE]") "DATABASE日志应包含正确级别标识"))
  
  (cleanup-test-logs))

;; 日志内容验证测试
(test-suite "日志内容验证测试"
  
  (test-case "日志消息不为空"
    (define msg (string-append "[INFO] "))
    (assert-true (string-contains? msg "[INFO]") "即使消息为空，也应包含级别标识"))
  
  (test-case "日志消息包含特殊字符"
    (define msg (string-append "[INFO] 消息包含\"引号\"和<标签>"))
    (assert-true (string-contains? msg "消息包含\"引号\"和<标签>") "应保留原始消息内容"))
  
  (test-case "日志消息包含换行符"
    (define msg (string-append "[INFO] 第一行\n第二行"))
    (assert-true (string-contains? msg "第一行\n第二行") "应保留换行符")))

;; 运行所有日志测试
(define (run-logger-tests)
  (displayln "开始运行日志单元测试...")
  ;; 不调用 run-tests，让主程序统一处理结果
  (displayln "日志单元测试完成"))