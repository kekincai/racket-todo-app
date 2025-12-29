#lang racket

;; 日志记录模块
;; 提供统一的日志记录功能

(require racket/date)

;; 导出的函数
(provide init-logger
         log-info
         log-warning
         log-error
         log-request
         log-database-operation
         close-logger)

;; 日志级别
(define LOG-LEVEL-INFO "INFO")
(define LOG-LEVEL-WARNING "WARNING")
(define LOG-LEVEL-ERROR "ERROR")
(define LOG-LEVEL-REQUEST "REQUEST")
(define LOG-LEVEL-DATABASE "DATABASE")

;; 日志文件路径
(define log-file-path "logs/todo-app.log")
(define error-log-file-path "logs/error.log")

;; 日志文件端口
(define log-port #f)
(define error-log-port #f)

;; 初始化日志系统
(define (init-logger)
  ;; 创建logs目录
  (unless (directory-exists? "logs")
    (make-directory "logs"))
  
  ;; 打开日志文件
  (set! log-port (open-output-file log-file-path 
                                   #:mode 'text 
                                   #:exists 'append))
  (set! error-log-port (open-output-file error-log-file-path 
                                         #:mode 'text 
                                         #:exists 'append))
  
  ;; 记录启动日志
  (log-info "日志系统初始化完成")
  (displayln "日志系统初始化完成"))

;; 获取当前时间戳
(define (get-timestamp)
  (date->string (current-date) #t))

;; 格式化日志消息
(define (format-log-message level message)
  (string-append "[" (get-timestamp) "] "
                 "[" level "] "
                 message))

;; 写入日志到文件和控制台
(define (write-log level message [to-error-log #f])
  (define formatted-message (format-log-message level message))
  
  ;; 写入控制台
  (displayln formatted-message)
  
  ;; 写入日志文件
  (when log-port
    (displayln formatted-message log-port)
    (flush-output log-port))
  
  ;; 如果是错误级别，同时写入错误日志
  (when (and to-error-log error-log-port)
    (displayln formatted-message error-log-port)
    (flush-output error-log-port)))

;; 记录信息日志
(define (log-info message)
  (write-log LOG-LEVEL-INFO message))

;; 记录警告日志
(define (log-warning message)
  (write-log LOG-LEVEL-WARNING message))

;; 记录错误日志
(define (log-error message)
  (write-log LOG-LEVEL-ERROR message #t))

;; 记录HTTP请求日志
(define (log-request method path status-code [response-time #f])
  (define message 
    (if response-time
        (string-append method " " path " - " (number->string status-code) 
                      " (" (number->string response-time) "ms)")
        (string-append method " " path " - " (number->string status-code))))
  (write-log LOG-LEVEL-REQUEST message))

;; 记录数据库操作日志
(define (log-database-operation operation [details ""])
  (define message 
    (if (string=? details "")
        operation
        (string-append operation " - " details)))
  (write-log LOG-LEVEL-DATABASE message))

;; 关闭日志系统
(define (close-logger)
  (when log-port
    (log-info "关闭日志系统")
    (close-output-port log-port)
    (set! log-port #f))
  
  (when error-log-port
    (close-output-port error-log-port)
    (set! error-log-port #f))
  
  (displayln "日志系统已关闭"))

;; 程序退出时自动关闭日志
(exit-handler (lambda (v)
                (close-logger)
                v))