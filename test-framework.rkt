#lang racket

;; 单元测试框架
;; 提供简单的测试功能和断言

(provide test-suite
         test-case
         assert-equal
         assert-true
         assert-false
         assert-not-null
         assert-null
         assert-error
         run-tests
         test-results)

;; 测试结果统计
(define test-results (make-hash))
(hash-set! test-results 'total 0)
(hash-set! test-results 'passed 0)
(hash-set! test-results 'failed 0)
(hash-set! test-results 'errors '())

;; 当前测试套件名称
(define current-suite (make-parameter ""))

;; 测试套件
(define-syntax test-suite
  (syntax-rules ()
    [(_ name body ...)
     (begin
       (current-suite name)
       (displayln (string-append "\n=== 测试套件: " name " ==="))
       body ...)]))

;; 测试用例
(define-syntax test-case
  (syntax-rules ()
    [(_ name body ...)
     (begin
       (hash-set! test-results 'total (+ (hash-ref test-results 'total) 1))
       (display (string-append "  测试: " name " ... "))
       (with-handlers ([exn:fail? (lambda (e)
                                    (hash-set! test-results 'failed 
                                              (+ (hash-ref test-results 'failed) 1))
                                    (hash-set! test-results 'errors 
                                              (cons (string-append (current-suite) "::" name ": " (exn-message e))
                                                    (hash-ref test-results 'errors)))
                                    (displayln "失败")
                                    (displayln (string-append "    错误: " (exn-message e))))])
         (begin
           body ...
           (hash-set! test-results 'passed (+ (hash-ref test-results 'passed) 1))
           (displayln "通过"))))]))

;; 断言函数
(define (assert-equal expected actual [message ""])
  (unless (equal? expected actual)
    (error (string-append "断言失败: 期望 " (format "~a" expected) 
                         ", 实际 " (format "~a" actual)
                         (if (string=? message "") "" (string-append " - " message))))))

(define (assert-true value [message ""])
  (unless value
    (error (string-append "断言失败: 期望真值, 实际 " (format "~a" value)
                         (if (string=? message "") "" (string-append " - " message))))))

(define (assert-false value [message ""])
  (when value
    (error (string-append "断言失败: 期望假值, 实际 " (format "~a" value)
                         (if (string=? message "") "" (string-append " - " message))))))

(define (assert-not-null value [message ""])
  (when (null? value)
    (error (string-append "断言失败: 期望非空值, 实际为空"
                         (if (string=? message "") "" (string-append " - " message))))))

(define (assert-null value [message ""])
  (unless (null? value)
    (error (string-append "断言失败: 期望空值, 实际 " (format "~a" value)
                         (if (string=? message "") "" (string-append " - " message))))))

(define (assert-error thunk [message ""])
  (define error-occurred #f)
  (with-handlers ([exn:fail? (lambda (e) (set! error-occurred #t))])
    (thunk))
  (unless error-occurred
    (error (string-append "断言失败: 期望抛出异常, 但没有异常"
                         (if (string=? message "") "" (string-append " - " message))))))

;; 运行测试并显示结果
(define (run-tests)
  (displayln "\n=== 测试结果汇总 ===")
  (displayln (string-append "总测试数: " (number->string (hash-ref test-results 'total))))
  (displayln (string-append "通过: " (number->string (hash-ref test-results 'passed))))
  (displayln (string-append "失败: " (number->string (hash-ref test-results 'failed))))
  
  (define success-rate (* 100 (/ (hash-ref test-results 'passed) 
                                 (max 1 (hash-ref test-results 'total)))))
  (displayln (string-append "成功率: " (number->string (round success-rate)) "%"))
  
  (unless (null? (hash-ref test-results 'errors))
    (displayln "\n失败的测试:")
    (for-each (lambda (error)
                (displayln (string-append "  - " error)))
              (reverse (hash-ref test-results 'errors))))
  
  (if (= (hash-ref test-results 'failed) 0)
      (displayln "\n✅ 所有测试通过!")
      (displayln "\n❌ 有测试失败")))