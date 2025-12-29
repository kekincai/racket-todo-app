#lang racket

;; Racket TODO 应用主程序
;; 这是应用程序的入口点，负责初始化数据库和启动Web服务器

(require "database.rkt"
         "web-server.rkt"
         "logger.rkt")

;; 主函数 - 程序的入口点
(define (main)
  (displayln "=== Racket TODO 应用启动 ===")
  
  ;; 1. 初始化日志系统
  (displayln "正在初始化日志系统...")
  (init-logger)
  
  ;; 2. 初始化数据库
  (displayln "正在初始化数据库...")
  (init-database)
  
  ;; 3. 启动Web服务器
  (displayln "正在启动Web服务器...")
  (start-server)
  
  ;; 服务器启动后会一直运行，直到用户手动停止
  (displayln "服务器正在运行中..."))

;; 如果这个文件被直接运行（而不是被其他模块require），则执行main函数
(module+ main
  (main))

;; 程序说明和使用方法
(displayln "")
(displayln "Racket TODO 应用")
(displayln "================")
(displayln "这是一个使用Racket语言开发的简单TODO网站")
(displayln "")
(displayln "功能特性:")
(displayln "- 添加新的TODO项目")
(displayln "- 查看所有TODO项目") 
(displayln "- 更新TODO项目的完成状态")
(displayln "- 删除TODO项目")
(displayln "- 使用SQLite数据库持久化存储")
(displayln "")
(displayln "使用方法:")
(displayln "1. 运行: racket main.rkt")
(displayln "2. 在浏览器中访问: http://localhost:8080")
(displayln "3. 使用Ctrl+C停止服务器")
(displayln "")