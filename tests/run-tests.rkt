#lang racket

;; 主测试运行器
;; 运行所有单元测试

(require "../src/test-framework.rkt"
         "test-database.rkt"
         "test-logger.rkt"
         "test-web-server.rkt")

;; 主测试函数
(define (main)
  (displayln "=== Racket TODO 应用单元测试套件 ===")
  (displayln "")
  
  ;; 不重置测试结果，因为测试已经在模块加载时运行了
  ;; 运行所有测试模块（这些只是显示消息）
  (displayln "正在运行数据库测试...")
  (run-database-tests)
  
  (displayln "\n正在运行日志测试...")
  (run-logger-tests)
  
  (displayln "\n正在运行Web服务器测试...")
  (run-web-server-tests)
  
  ;; 显示最终结果
  (displayln "")
  (displayln (make-string 50 #\=))
  (displayln "最终测试结果")
  (displayln (make-string 50 #\=))
  
  (define total (hash-ref test-results 'total))
  (define passed (hash-ref test-results 'passed))
  (define failed (hash-ref test-results 'failed))
  (define success-rate (if (> total 0) (* 100 (/ passed total)) 0))
  
  (displayln (string-append "总测试数: " (number->string total)))
  (displayln (string-append "通过: " (number->string passed)))
  (displayln (string-append "失败: " (number->string failed)))
  (displayln (string-append "成功率: " (number->string (round success-rate)) "%"))
  
  ;; 显示失败的测试
  (unless (null? (hash-ref test-results 'errors))
    (displayln "\n失败的测试详情:")
    (for-each (lambda (error)
                (displayln (string-append "  ❌ " error)))
              (reverse (hash-ref test-results 'errors))))
  
  ;; 最终状态
  (if (= failed 0)
      (begin
        (displayln "\n🎉 所有测试通过！应用质量良好。")
        (exit 0))
      (begin
        (displayln (string-append "\n⚠️  有 " (number->string failed) " 个测试失败，请检查代码。"))
        (exit 1))))

;; 如果直接运行此文件，执行测试
(module+ main
  (main))