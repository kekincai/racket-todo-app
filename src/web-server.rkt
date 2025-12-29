#lang racket

;; 带用户认证的Web服务器模块
;; 处理HTTP请求和响应，提供Web界面和用户认证

(require web-server/servlet
         web-server/servlet-env
         web-server/http/request-structs
         web-server/http/response-structs
         web-server/http/bindings
         net/url
         json
         "database.rkt"
         "logger.rkt"
         "auth.rkt")

;; 导出的函数
(provide start-server)

;; 简单的会话存储（内存中）
(define sessions (make-hash))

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

;; 从请求中获取会话ID（从URL参数获取）
(define (get-session-id request)
  (define uri (request-uri request))
  (define query (url-query uri))
  (log-info (string-append "查询参数: " (if query (format "~a" query) "无")))
  (if (and query (not (null? query)))
      (let ([first-param (car query)])
        (log-info (string-append "第一个参数: " (format "~a" first-param)))
        (log-info (string-append "参数的car: " (format "~a" (car first-param))))
        (if (and first-param (eq? (car first-param) 'session_id))
            (let ([session-id (cdr first-param)])
              (log-info (string-append "找到会话ID: " (format "~a" session-id)))
              (format "~a" session-id))
            (begin
              (log-info "第一个参数不是session_id")
              #f)))
      (begin
        (log-info "无查询参数")
        #f)))

;; 从请求中获取当前用户ID
(define (get-current-user-id request)
  (define session-id (get-session-id request))
  (log-info (string-append "会话ID: " (if session-id session-id "无")))
  (if session-id
      (let ([user-id (hash-ref sessions session-id #f)])
        (log-info (string-append "用户ID: " (if user-id (number->string user-id) "无")))
        user-id)
      #f))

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

;; 获取项目根目录
(define project-root 
  (let ([dir (or (current-load-relative-directory) 
                 (current-directory))])
    (define root-path
      (if (path? dir)
          (simplify-path (build-path dir ".."))  ; 从src目录向上一级到项目根目录
          (current-directory)))
    (log-info (string-append "项目根目录: " (path->string root-path)))
    root-path))

;; 处理静态文件请求
(define (handle-static-file file-name content-type)
  ;; 使用绝对路径直接指向racket-todo-app/static目录
  (define full-path (build-path "/Users/kejincai/dev/racket-todo-app/static" file-name))
  
  (log-info (string-append "尝试读取静态文件: " (path->string full-path)))
  (log-info (string-append "文件是否存在: " (if (file-exists? full-path) "是" "否")))
  
  (if (file-exists? full-path)
      (response/full
       200 #"OK"
       (current-seconds)
       content-type
       '()
       (list (file->bytes full-path)))
      (begin
        (log-warning (string-append "静态文件不存在: " (path->string full-path)))
        (handle-404))))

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
      
      ;; 用户登录页面
      [(and (equal? method #"GET") 
            (equal? path-string "/login"))
       (handle-login-page request)]
      
      ;; API: 用户登录
      [(and (equal? method #"POST") 
            (equal? path-string "/api/login"))
       (handle-login-api request)]
      
      ;; API: 用户登出
      [(and (equal? method #"POST") 
            (equal? path-string "/api/logout"))
       (handle-logout-api request)]
      ;; API: 获取所有TODO项目（需要登录）
      [(and (equal? method #"GET") 
            (equal? path-string "/api/todos"))
       (handle-get-todos-api request)]
      
      ;; API: 添加新的TODO项目（需要登录）
      [(and (equal? method #"POST") 
            (equal? path-string "/api/todos"))
       (handle-add-todo-api request)]
      
      ;; API: 更新TODO项目状态（需要登录）
      [(and (equal? method #"PUT") 
            (string-prefix? path-string "/api/todos/"))
       (handle-update-todo-api request)]
      
      ;; API: 删除TODO项目（需要登录）
      [(and (equal? method #"DELETE") 
            (string-prefix? path-string "/api/todos/"))
       (handle-delete-todo-api request)]
      
      ;; 静态文件: CSS
      [(and (equal? method #"GET") 
            (equal? path-string "/static/style.css"))
       (handle-static-file "style.css" #"text/css")]
      
      ;; 静态文件: JavaScript
      [(and (equal? method #"GET") 
            (equal? path-string "/static/app.js"))
       (handle-static-file "app.js" #"application/javascript")]
      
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
  (define user-id (get-current-user-id request))
  (if user-id
      ;; 已登录用户显示TODO管理界面
      (let ([todos (get-all-todos user-id)])
        (define html-content (generate-todo-html todos user-id))
        (response/full
         200 #"OK"
         (current-seconds)
         #"text/html; charset=utf-8"
         '()
         (list (string->bytes/utf-8 html-content))))
      ;; 未登录用户显示登录界面
      (let ([html-content (generate-welcome-html)])
        (response/full
         200 #"OK"
         (current-seconds)
         #"text/html; charset=utf-8"
         '()
         (list (string->bytes/utf-8 html-content))))))

;; 生成欢迎页面HTML（未登录用户）
(define (generate-welcome-html)
  (string-append
   "<!DOCTYPE html>\n"
   "<html lang='zh-CN'>\n"
   "<head>\n"
   "  <meta charset='UTF-8'>\n"
   "  <meta name='viewport' content='width=device-width, initial-scale=1.0'>\n"
   "  <title>Racket TODO 应用</title>\n"
   "  <link rel='stylesheet' href='/static/style.css'>\n"
   "</head>\n"
   "<body>\n"
   "  <div class='container'>\n"
   "    <div class='welcome'>\n"
   "      <h1>欢迎使用 Racket TODO 应用</h1>\n"
   "      <p>请登录以开始管理您的任务</p>\n"
   "    </div>\n"
   "    <div class='login-form'>\n"
   "      <h2>用户登录</h2>\n"
   "      <form id='login-form'>\n"
   "        <div class='form-group'>\n"
   "          <input type='text' id='username' class='form-control' placeholder='用户名' required>\n"
   "        </div>\n"
   "        <div class='form-group'>\n"
   "          <input type='password' id='password' class='form-control' placeholder='密码' required>\n"
   "        </div>\n"
   "        <button type='submit' class='btn btn-primary'>登录</button>\n"
   "      </form>\n"
   "      <div id='error-message' class='error'></div>\n"
   "      <p style='text-align: center; margin-top: 20px;'>\n"
   "        <small>测试账号: testuser / test123</small>\n"
   "      </p>\n"
   "    </div>\n"
   "  </div>\n"
   "  <script src='/static/app.js'></script>\n"
   "</body>\n"
   "</html>"))

;; 生成TODO管理页面HTML（已登录用户）
(define (generate-todo-html todos user-id)
  (string-append
   "<!DOCTYPE html>\n"
   "<html lang='zh-CN'>\n"
   "<head>\n"
   "  <meta charset='UTF-8'>\n"
   "  <meta name='viewport' content='width=device-width, initial-scale=1.0'>\n"
   "  <title>Racket TODO 应用</title>\n"
   "  <link rel='stylesheet' href='/static/style.css'>\n"
   "</head>\n"
   "<body>\n"
   "  <div class='container'>\n"
   "    <div class='header'>\n"
   "      <h1>Racket TODO 应用</h1>\n"
   "      <div class='header-controls'>\n"
   "        <button id='theme-toggle' class='theme-toggle'>🌙 深色模式</button>\n"
   "        <span>欢迎回来！</span>\n"
   "        <button onclick='logout()' class='btn btn-secondary'>登出</button>\n"
   "      </div>\n"
   "    </div>\n"
   "    <div>\n"
   "      <h2>添加新任务</h2>\n"
   "      <form id='add-form'>\n"
   "        <div class='form-group'>\n"
   "          <input type='text' id='title' class='form-control' placeholder='任务标题' required maxlength='100'>\n"
   "          <div id='title-counter' class='char-counter'>0/100</div>\n"
   "        </div>\n"
   "        <div class='form-group'>\n"
   "          <textarea id='description' class='form-control' placeholder='任务描述' maxlength='500'></textarea>\n"
   "          <div id='description-counter' class='char-counter'>0/500</div>\n"
   "        </div>\n"
   "        <button type='submit' class='btn btn-primary'>添加任务</button>\n"
   "      </form>\n"
   "    </div>\n"
   "    <div class='todo-list'>\n"
   "      <h2>任务列表</h2>\n"
   "      <div id='todos'>\n"
   (generate-todos-html todos)
   "      </div>\n"
   "    </div>\n"
   "  </div>\n"
   "  <!-- 键盘快捷键提示 -->\n"
   "  <div id='keyboard-shortcuts' class='keyboard-shortcuts'>\n"
   "    <h4>键盘快捷键</h4>\n"
   "    <ul>\n"
   "      <li><kbd>Ctrl+N</kbd> 新建任务</li>\n"
   "      <li><kbd>Ctrl+Enter</kbd> 提交表单</li>\n"
   "      <li><kbd>Ctrl+D</kbd> 切换主题</li>\n"
   "      <li><kbd>F1</kbd> 显示/隐藏帮助</li>\n"
   "      <li><kbd>Esc</kbd> 关闭帮助</li>\n"
   "    </ul>\n"
   "  </div>\n"
   "  <script src='/static/app.js'></script>\n"
   "</body>\n"
   "</html>"))

;; 生成TODO项目的HTML
(define (generate-todos-html todos)
  (if (null? todos)
      "<p class='text-muted'>暂无任务，点击上方添加新任务开始吧！</p>"
      (apply string-append
             (map (lambda (todo)
                    (define id (vector-ref todo 0))
                    (define title (vector-ref todo 1))
                    (define description (vector-ref todo 2))
                    (define completed (= (vector-ref todo 3) 1))
                    (define created-at (vector-ref todo 4))
                    
                    (string-append
                     "<div class='todo-item " (if completed "completed" "") "' draggable='true'>"
                     "  <div class='todo-content'>"
                     "    <div class='todo-info'>"
                     "      <div class='todo-title'>" title "</div>"
                     (if (and description (not (string=? description "")))
                         (string-append "      <div class='todo-description'>" description "</div>")
                         "")
                     "      <div class='todo-meta'>"
                     "        <span>创建时间: " created-at "</span>"
                     "        <span>状态: " (if completed "已完成" "进行中") "</span>"
                     "      </div>"
                     "    </div>"
                     "    <div class='todo-actions'>"
                     "      <button onclick='toggleTodo(" (number->string id) ", " (if completed "false" "true") ")' "
                     "              class='btn " (if completed "btn-secondary" "btn-success") "'>"
                     (if completed "重新激活" "标记完成")
                     "      </button>"
                     "      <button onclick='deleteTodo(" (number->string id) ")' class='btn btn-danger'>删除</button>"
                     "    </div>"
                     "  </div>"
                     "</div>"))
                  todos))))

;; 处理登录页面（重定向到首页）
(define (handle-login-page request)
  (response/full
   302 #"Found"
   (current-seconds)
   #"text/html"
   (list (make-header #"Location" #"/"))
   '()))

;; 处理用户登录API
(define (handle-login-api request)
  (define post-data (request-post-data/raw request))
  
  (if post-data
      (with-handlers ([exn:fail? (lambda (e) 
                                   (log-error (string-append "用户登录失败: " (exn-message e)))
                                   (error-response 400 (exn-message e)))])
        (let* ([json-str (bytes->string/utf-8 post-data)]
               [json-data (string->jsexpr json-str)]
               [username (hash-ref json-data 'username "")]
               [password (hash-ref json-data 'password "")])
          
          (let ([user (authenticate-user username password)])
            (if user
                (let ([session-id (number->string (random 1000000))]
                      [user-id (hash-ref user 'id)])
                  ;; 存储会话
                  (hash-set! sessions session-id user-id)
                  (log-info (string-append "用户登录成功: " username))
                  ;; 返回会话ID，让前端通过URL参数传递
                  (response/full
                   200 #"OK"
                   (current-seconds)
                   #"application/json; charset=utf-8"
                   '()
                   (list (string->bytes/utf-8 
                          (jsexpr->string (hash 'success #t 
                                                'message "登录成功" 
                                                'session_id session-id))))))
                (begin
                  (log-warning (string-append "用户登录失败: " username))
                  (error-response 401 "用户名或密码错误"))))))
      (error-response 400 "请求数据不能为空")))

;; 处理用户登出API
(define (handle-logout-api request)
  (define session-id (get-session-id request))
  (when session-id
    (hash-remove! sessions session-id)
    (log-info (string-append "用户登出: 会话ID " session-id)))
  
  (response/full
   200 #"OK"
   (current-seconds)
   #"application/json; charset=utf-8"
   (list (make-header #"Set-Cookie" #"session_id=; Path=/; HttpOnly; Max-Age=0"))
   (list (string->bytes/utf-8 
          (jsexpr->string (hash 'success #t 'message "登出成功"))))))

;; 处理获取所有TODO的API请求（需要登录）
(define (handle-get-todos-api request)
  (define user-id (get-current-user-id request))
  (if user-id
      (let ([todos (get-all-todos user-id)])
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
      (error-response 401 "请先登录")))

;; 处理添加TODO的API请求（需要登录）
(define (handle-add-todo-api request)
  (define user-id (get-current-user-id request))
  (if user-id
      (let ([post-data (request-post-data/raw request)])
        (if post-data
            (with-handlers ([exn:fail? (lambda (e) 
                                         (log-error (string-append "添加TODO失败: " (exn-message e)))
                                         (error-response 400 (exn-message e)))])
              (let* ([json-str (bytes->string/utf-8 post-data)]
                     [json-data (string->jsexpr json-str)]
                     [title (hash-ref json-data 'title "")]
                     [description (hash-ref json-data 'description "")])
                
                (let ([new-id (add-todo title description user-id)])
                  (log-info (string-append "成功添加TODO: ID=" (number->string new-id) 
                                          ", 标题=" title ", 用户ID=" (number->string user-id)))
                  (success-response (hash 'id new-id 'message "TODO添加成功")))))
            (error-response 400 "请求数据不能为空")))
      (error-response 401 "请先登录")))

;; 处理更新TODO状态的API请求（需要登录）
(define (handle-update-todo-api request)
  (define user-id (get-current-user-id request))
  (if user-id
      (let ([path-parts (string-split (get-path-string (request-uri request)) "/")]
            [post-data (request-post-data/raw request)])
        (define todo-id-str (last path-parts))
        
        (with-handlers ([exn:fail? (lambda (e) 
                                     (log-error (string-append "更新TODO失败: " (exn-message e)))
                                     (error-response 400 (exn-message e)))])
          (let ([todo-id (validate-todo-id todo-id-str)])
            (if (number? todo-id)
                (let* ([json-str (bytes->string/utf-8 post-data)]
                       [json-data (string->jsexpr json-str)]
                       [completed (hash-ref json-data 'completed #f)]
                       [todo (get-todo-by-id todo-id user-id)])
                  
                  (if todo
                      (begin
                        (update-todo-status todo-id completed user-id)
                        (log-info (string-append "成功更新TODO状态: ID=" (number->string todo-id) 
                                                ", 状态=" (if completed "已完成" "未完成")
                                                ", 用户ID=" (number->string user-id)))
                        (success-response (hash 'message "TODO状态更新成功")))
                      (error-response 404 "TODO项目不存在或无权限访问")))
                (error-response 400 todo-id)))))
      (error-response 401 "请先登录")))

;; 处理删除TODO的API请求（需要登录）
(define (handle-delete-todo-api request)
  (define user-id (get-current-user-id request))
  (if user-id
      (let ([path-parts (string-split (get-path-string (request-uri request)) "/")])
        (define todo-id-str (last path-parts))
        
        (with-handlers ([exn:fail? (lambda (e) 
                                     (log-error (string-append "删除TODO失败: " (exn-message e)))
                                     (error-response 400 (exn-message e)))])
          (let ([todo-id (validate-todo-id todo-id-str)])
            (if (number? todo-id)
                (let ([todo (get-todo-by-id todo-id user-id)])
                  (if todo
                      (begin
                        (delete-todo todo-id user-id)
                        (log-info (string-append "成功删除TODO: ID=" (number->string todo-id)
                                                ", 用户ID=" (number->string user-id)))
                        (success-response (hash 'message "TODO删除成功")))
                      (error-response 404 "TODO项目不存在或无权限访问")))
                (error-response 400 todo-id)))))
      (error-response 401 "请先登录")))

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
  (displayln "正在启动Racket TODO Web服务器（带用户认证）...")
  (displayln "服务器地址: http://localhost:8080")
  (serve/servlet todo-servlet
                 #:port 8080
                 #:servlet-path "/"
                 #:servlet-regexp #rx""
                 #:stateless? #f))