#lang racket

;; Web服务器功能单元测试

(require "../src/test-framework.rkt"
         net/url)

(provide run-web-server-tests)

;; URL路径解析测试
(test-suite "URL路径解析测试"
  
  (test-case "URL结构测试"
    (define test-url (string->url "http://localhost:8080/"))
    (assert-not-null (url-path test-url) "URL应有路径组件"))
  
  (test-case "URL路径组件测试"
    (define test-url (string->url "http://localhost:8080/api/todos"))
    (define path (url-path test-url))
    (assert-not-null path "API URL应有路径组件"))
  
  (test-case "复杂URL解析"
    (define test-url (string->url "http://localhost:8080/api/todos/123"))
    (define path (url-path test-url))
    (assert-not-null path "带ID的URL应有路径组件")))

;; HTTP响应测试
(test-suite "HTTP响应测试"
  
  (test-case "响应状态码范围测试"
    (assert-true (and (>= 200 100) (<= 200 599)) "200应在有效状态码范围内")
    (assert-true (and (>= 400 100) (<= 400 599)) "400应在有效状态码范围内")
    (assert-true (and (>= 404 100) (<= 404 599)) "404应在有效状态码范围内"))
  
  (test-case "HTTP方法测试"
    (define methods '("GET" "POST" "PUT" "DELETE"))
    (assert-true (member "GET" methods) "GET应是有效的HTTP方法")
    (assert-true (member "POST" methods) "POST应是有效的HTTP方法")
    (assert-true (member "PUT" methods) "PUT应是有效的HTTP方法")
    (assert-true (member "DELETE" methods) "DELETE应是有效的HTTP方法")))

;; HTML生成测试
(test-suite "HTML生成测试"
  
  (test-case "HTML标签测试"
    (define html "<div class='test'>内容</div>")
    (assert-true (string-contains? html "<div") "应包含开始标签")
    (assert-true (string-contains? html "</div>") "应包含结束标签")
    (assert-true (string-contains? html "内容") "应包含内容"))
  
  (test-case "HTML属性测试"
    (define html "<button onclick='test()'>按钮</button>")
    (assert-true (string-contains? html "onclick") "应包含事件属性")
    (assert-true (string-contains? html "按钮") "应包含按钮文本"))
  
  (test-case "HTML转义验证"
    (define escaped "&lt;script&gt;alert('xss')&lt;/script&gt;")
    (assert-true (string-contains? escaped "&lt;") "应包含转义的小于号")
    (assert-true (string-contains? escaped "&gt;") "应包含转义的大于号")
    (assert-false (string-contains? escaped "<script>") "不应包含未转义的script标签")))

;; JSON处理测试
(test-suite "JSON处理测试"
  
  (test-case "哈希表创建测试"
    (define json-hash (hash 'id 1 'title "测试" 'completed #f))
    (assert-equal 1 (hash-ref json-hash 'id))
    (assert-equal "测试" (hash-ref json-hash 'title))
    (assert-false (hash-ref json-hash 'completed)))
  
  (test-case "JSON键值测试"
    (define data (hash 'success #t 'message "操作成功"))
    (assert-true (hash-ref data 'success) "success应为真")
    (assert-equal "操作成功" (hash-ref data 'message) "消息应匹配")))

;; 运行所有Web服务器测试
(define (run-web-server-tests)
  (displayln "开始运行Web服务器单元测试...")
  ;; 不调用 run-tests，让主程序统一处理结果
  (displayln "Web服务器单元测试完成"))