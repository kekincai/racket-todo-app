#lang racket

;; 简化版Web服务器模块
;; 处理HTTP请求和响应，提供Web界面

(require web-server/servlet
         web-server/servlet-env
         web-server/http/request-structs
         web-server/http/response-structs
         web-server/http/bindings
         net/url
         json
         "database.rkt"
         "logger.rkt")

;; 创建错误响应的辅助函数
(define (error-response status-code error-message)
  (response/full
   status-code #"Bad Request"
   (current-seconds)
   #"application/json; charset=utf-8"
   '()
   (list (string->bytes/utf-8 
          (jsexpr->string (hash 'error error-message 'success #f))))))

;; 创建成功响应的辅助函数
(define (success-response data)
  (response/full
   200 #"OK"
   (current-seconds)
   #"application/json; charset=utf-8"
   '()
   (list (string->bytes/utf-8 
          (jsexpr->string (hash 'data data 'success #t))))))

;; 导出的函数
(provide start-server)

;; 辅助函数：从URL结构体中提取路径字符串
(define (get-path-string uri)
  (define path (url-path uri))
  (if (null? path)
      "/"
      (string-append "/" 
                     (string-join 
                      (map (lambda (segment)
                             (cond
                               [(path/param? segment) (path/param-path segment)]
                               [(string? segment) segment]
                               [else ""]))
                           path)
                      "/"))))

;; 主要的servlet函数，处理所有HTTP请求
(define (todo-servlet request)
  (define method (request-method request))
  (define uri (request-uri request))
  (define path-string (get-path-string uri))
  (define start-time (current-inexact-milliseconds))
  
  ;; 记录请求开始
  (log-request (bytes->string/utf-8 method) path-string 0)
  
  ;; 处理请求并记录响应时间
  (define response
    (cond
      ;; 首页 - 显示所有TODO项目
      [(and (equal? method #"GET") 
            (equal? path-string "/"))
       (handle-index-page request)]
      
      ;; API: 获取所有TODO项目（JSON格式）
      [(and (equal? method #"GET") 
            (equal? path-string "/api/todos"))
       (handle-get-todos-api request)]
      
      ;; API: 添加新的TODO项目
      [(and (equal? method #"POST") 
            (equal? path-string "/api/todos"))
       (handle-add-todo-api request)]
      
      ;; API: 更新TODO项目状态
      [(and (equal? method #"PUT") 
            (string-prefix? path-string "/api/todos/"))
       (handle-update-todo-api request)]
      
      ;; API: 删除TODO项目
      [(and (equal? method #"DELETE") 
            (string-prefix? path-string "/api/todos/"))
       (handle-delete-todo-api request)]
      
      ;; 静态文件服务
      [(equal? method #"GET")
       (handle-static-file request)]
      
      ;; 404错误
      [else (handle-404)]))
  
  ;; 记录请求完成和响应时间
  (define end-time (current-inexact-milliseconds))
  (define response-time (round (- end-time start-time)))
  (define status-code (response-code response))
  (log-request (bytes->string/utf-8 method) path-string status-code response-time)
  
  response)

;; 处理首页请求
(define (handle-index-page request)
  (define todos (get-all-todos))
  (define html-content (generate-index-html todos))
  
  (response/full
   200 #"OK"
   (current-seconds)
   #"text/html; charset=utf-8"
   '()
   (list (string->bytes/utf-8 html-content))))

;; 生成首页HTML内容
(define (generate-index-html todos)
  (string-append
   "<!DOCTYPE html>"
   "<html lang='zh-CN'>"
   "<head>"
   "  <meta charset='UTF-8'>"
   "  <meta name='viewport' content='width=device-width, initial-scale=1.0'>"
   "  <title>Racket TODO 应用</title>"
   "  <style>"
   "    body { font-family: Arial, sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; }"
   "    .todo-item { border: 1px solid #ddd; margin: 10px 0; padding: 15px; border-radius: 5px; }"
   "    .completed { background-color: #f0f8f0; text-decoration: line-through; }"
   "    button { margin: 5px; padding: 8px 15px; cursor: pointer; }"
   "    input, textarea { width: 100%; padding: 8px; margin: 5px 0; }"
   "  </style>"
   "</head>"
   "<body>"
   "  <h1>Racket TODO 应用</h1>"
   "  "
   "  <div>"
   "    <h2>添加新任务</h2>"
   "    <form id='add-form'>"
   "      <div style='position: relative;'>"
   "        <input type='text' id='title' placeholder='任务标题' required maxlength='100'>"
   "        <small id='title-counter' style='position: absolute; right: 5px; top: -20px; color: #666;'>0/100</small>"
   "      </div>"
   "      <div style='position: relative; margin-top: 25px;'>"
   "        <textarea id='description' placeholder='任务描述' maxlength='500'></textarea>"
   "        <small id='desc-counter' style='position: absolute; right: 5px; top: -20px; color: #666;'>0/500</small>"
   "      </div>"
   "      <button type='submit'>添加任务</button>"
   "    </form>"
   "  </div>"
   "  "
   "  <div>"
   "    <h2>任务列表</h2>"
   "    <div id='todos'>"
   (generate-todos-html todos)
   "    </div>"
   "  </div>"
   "  "
   "  <script>"
   "    document.getElementById('add-form').addEventListener('submit', async function(e) {"
   "      e.preventDefault();"
   "      const title = document.getElementById('title').value;"
   "      const description = document.getElementById('description').value;"
   "      "
   "      const response = await fetch('/api/todos', {"
   "        method: 'POST',"
   "        headers: { 'Content-Type': 'application/json' },"
   "        body: JSON.stringify({ title, description })"
   "      });"
   "      "
   "      if (response.ok) {"
   "        location.reload();"
   "      } else {"
   "        alert('添加失败');"
   "      }"
   "    });"
   "    "
   "    async function toggleTodo(id, completed) {"
   "      const response = await fetch(`/api/todos/${id}`, {"
   "        method: 'PUT',"
   "        headers: { 'Content-Type': 'application/json' },"
   "        body: JSON.stringify({ completed })"
   "      });"
   "      if (response.ok) location.reload();"
   "    }"
   "    "
   "    async function deleteTodo(id) {"
   "      if (confirm('确定删除？')) {"
   "        const response = await fetch(`/api/todos/${id}`, { method: 'DELETE' });"
   "        if (response.ok) location.reload();"
   "      }"
   "    }"
   "  </script>"
   "</body>"
   "</html>"))

;; 生成TODO项目的HTML
(define (generate-todos-html todos)
  (if (null? todos)
      "<p>暂无任务</p>"
      (apply string-append
             (map (lambda (todo)
                    (define id (vector-ref todo 0))
                    (define title (vector-ref todo 1))
                    (define description (vector-ref todo 2))
                    (define completed (= (vector-ref todo 3) 1)) ; 将数字转换为布尔值
                    (define created-at (vector-ref todo 4))
                    
                    (string-append
                     "<div class='todo-item " (if completed "completed" "") "'>"
                     "  <h3>" title "</h3>"
                     (if (and description (not (string=? description "")))
                         (string-append "<p>" description "</p>")
                         "")
                     "  <small>创建时间: " created-at "</small><br>"
                     "  <button onclick='toggleTodo(" (number->string id) ", " (if completed "false" "true") ")'>"
                     (if completed "标记未完成" "标记完成")
                     "  </button>"
                     "  <button onclick='deleteTodo(" (number->string id) ")'>删除</button>"
                     "</div>"))
                  todos))))

;; 处理获取所有TODO的API请求
(define (handle-get-todos-api request)
  (define todos (get-all-todos))
  (define json-todos
    (map (lambda (todo)
           (hash 'id (vector-ref todo 0)
                 'title (vector-ref todo 1)
                 'description (vector-ref todo 2)
                 'completed (vector-ref todo 3)
                 'created_at (vector-ref todo 4)
                 'updated_at (vector-ref todo 5)))
         todos))
  
  (response/full
   200 #"OK"
   (current-seconds)
   #"application/json; charset=utf-8"
   '()
   (list (string->bytes/utf-8 (jsexpr->string json-todos)))))

;; 处理添加TODO的API请求（带验证）
(define (handle-add-todo-api request)
  (define post-data (request-post-data/raw request))
  
  (if post-data
      (with-handlers ([exn:fail? (lambda (e) 
                                   (log-error (string-append "添加TODO失败: " (exn-message e)))
                                   (error-response 400 (exn-message e)))])
        (let* ([json-str (bytes->string/utf-8 post-data)]
               [json-data (string->jsexpr json-str)]
               [title (hash-ref json-data 'title "")]
               [description (hash-ref json-data 'description "")])
          
          ;; 尝试添加TODO（会自动验证）
          (let ([new-id (add-todo title description)])
            (log-info (string-append "成功添加TODO: ID=" (number->string new-id) ", 标题=" title))
            (response/full
             201 #"Created"
             (current-seconds)
             #"application/json; charset=utf-8"
             '()
             (list (string->bytes/utf-8 
                    (jsexpr->string (hash 'id new-id 
                                          'message "TODO添加成功" 
                                          'success #t))))))))
      (begin
        (log-warning "添加TODO失败: 请求数据为空")
        (error-response 400 "请求数据不能为空"))))

;; 处理更新TODO状态的API请求（带验证）
(define (handle-update-todo-api request)
  (define path-parts (string-split (get-path-string (request-uri request)) "/"))
  (define todo-id-str (last path-parts))
  
  (with-handlers ([exn:fail? (lambda (e) 
                               (log-error (string-append "更新TODO失败: " (exn-message e)))
                               (error-response 400 (exn-message e)))])
    (let ([todo-id (validate-todo-id todo-id-str)])
      (if (number? todo-id)
          (let* ([post-data (request-post-data/raw request)]
                 [json-str (bytes->string/utf-8 post-data)]
                 [json-data (string->jsexpr json-str)]
                 [completed (hash-ref json-data 'completed #f)]
                 [todo (get-todo-by-id todo-id)])
            
            (if todo
                (begin
                  (update-todo-status todo-id completed)
                  (log-info (string-append "成功更新TODO状态: ID=" (number->string todo-id) 
                                          ", 状态=" (if completed "已完成" "未完成")))
                  (response/full
                   200 #"OK"
                   (current-seconds)
                   #"application/json; charset=utf-8"
                   '()
                   (list (string->bytes/utf-8 
                          (jsexpr->string (hash 'message "TODO状态更新成功" 
                                                'success #t))))))
                (begin
                  (log-warning (string-append "更新TODO失败: TODO不存在, ID=" (number->string todo-id)))
                  (error-response 404 "TODO项目不存在"))))
          (begin
            (log-warning (string-append "更新TODO失败: 无效ID=" todo-id-str))
            (error-response 400 todo-id))))))

;; 处理删除TODO的API请求（带验证）
(define (handle-delete-todo-api request)
  (define path-parts (string-split (get-path-string (request-uri request)) "/"))
  (define todo-id-str (last path-parts))
  
  (with-handlers ([exn:fail? (lambda (e) 
                               (log-error (string-append "删除TODO失败: " (exn-message e)))
                               (error-response 400 (exn-message e)))])
    (let ([todo-id (validate-todo-id todo-id-str)])
      (if (number? todo-id)
          (let ([todo (get-todo-by-id todo-id)])
            (if todo
                (begin
                  (delete-todo todo-id)
                  (log-info (string-append "成功删除TODO: ID=" (number->string todo-id)))
                  (response/full
                   200 #"OK"
                   (current-seconds)
                   #"application/json; charset=utf-8"
                   '()
                   (list (string->bytes/utf-8 
                          (jsexpr->string (hash 'message "TODO删除成功" 
                                                'success #t))))))
                (begin
                  (log-warning (string-append "删除TODO失败: TODO不存在, ID=" (number->string todo-id)))
                  (error-response 404 "TODO项目不存在"))))
          (begin
            (log-warning (string-append "删除TODO失败: 无效ID=" todo-id-str))
            (error-response 400 todo-id))))))

;; 处理静态文件请求
(define (handle-static-file request)
  (handle-404))

;; 处理404错误
(define (handle-404)
  (response/full
   404 #"Not Found"
   (current-seconds)
   #"text/html; charset=utf-8"
   '()
   (list (string->bytes/utf-8 
          "<html><body><h1>404 - 页面未找到</h1></body></html>"))))

;; 启动Web服务器
(define (start-server)
  (displayln "正在启动Racket TODO Web服务器...")
  (displayln "服务器地址: http://localhost:8080")
  (serve/servlet todo-servlet
                 #:port 8080
                 #:servlet-path "/"
                 #:servlet-regexp #rx""
                 #:stateless? #f))