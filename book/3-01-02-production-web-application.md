<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-01-00-web-apps/">Real-World Web Applications</a></li>
  <li class="active">A Production Web Application</li>
</ol>

## Project 3.1.2

# A Production Web Application

<!-- Every transcript below was replayed on 2026-12-30 with SBCL 2.7.0, the 2026-12-26 Quicklisp dist, PostgreSQL 16.16, the standalone Tailwind CSS 4.3.5, Vue 3.5.48 and, for Stage 9, Caddy 2.6.2 from Ubuntu 24.04's packages, each stage against a snapshot of the project as it stands at the end of that stage, starting from an empty database.  Dates, times, session IDs and tokens in the transcripts will be different on your computer. -->

The notice board of Boondock, the settlement on Tertius, is where everyone posts what they've lost, what they're selling and when the next dance is.  In this Project, you'll build it as a web application that's ready for real traffic, in nine stages, each of which ends with something that works: first a single function that answers every request, and last an executable running under a process supervisor, behind a reverse proxy that serves it over TLS, with every piece of its data in PostgreSQL.

### Requirements

* Serves HTML pages and a JSON API from one Lisp image
* Keeps all of its data in PostgreSQL, so a restart loses nothing
* Gives users accounts, with passwords stored safely, and sessions that can't be forged
* Rejects cross-site request forgery on every request that changes data
* Pushes new notices to every open browser over WebSockets
* Generates its own front end: Tailwind styles built from the classes in its Lisp source, and Vue components written in Parenscript
* Has tests that run without a network or a browser
* Runs as an executable under a process supervisor, behind a reverse proxy that serves it over TLS, on a cloud server
* Starts again on its own after a crash or a reboot, and answers a health check

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.  The application is portable Common Lisp; the one implementation-specific piece, the hook that runs when the program is asked to stop, is marked as such in Stage 9.
* Open source: **Clack** and **Lack** (MIT), with **Hunchentoot** (BSD 2-Clause) underneath and **Woo** (MIT) as the alternative; **websocket-driver** (BSD 2-Clause); **Spinneret** (MIT) and **Parenscript** (BSD 3-Clause); **Tailwind CSS** (MIT), as its standalone executable, so you don't need Node.js; **Vue** (MIT), its production build served as a static file; **com.inuoe.jzon** (MIT); **Postmodern** (zlib) with **PostgreSQL** (the PostgreSQL Licence); **local-time** (BSD); **bordeaux-threads** (MIT); **Ironclad** (BSD 3-Clause) and **babel** (MIT); **cl-ppcre** (BSD) and **Trivia** (LLGPL); **FiveAM** (BSD); **Caddy** (Apache 2.0) as the reverse proxy; **systemd** (LGPL) as the process supervisor.
* Commercial: a cloud server with a public address, and a domain name that points at it (any provider).

Every library is in Quicklisp, and Stage 1 tells you where to put the project so that Quicklisp can find it.  You'll also need PostgreSQL from Stage 4 on, with the `you` role from Exercise 2.13.14, and the Tailwind executable from Stage 3 on.

### Building It

#### Stage 1: One Image, One Application

In Lack's view of the world, a web application is a function: it takes a request, in the form of a property list called the *environment*, and returns a response, in the form of a list of three things, the status code, a property list of headers, and a list of strings for the body.  That's all there is to it, and you'll build every other stage of the notice board on top of that one idea.  Clack's job is to start a server, such as Hunchentoot, which turns each request that arrives over the network into an environment, calls your function on it, and turns the list your function returns into a response.

Make a folder called `boondock` in `~/quicklisp/local-projects/`, where Quicklisp looks for your own projects, as you saw in Chapter 1.13, and a folder called `src` inside it.

##### In the File

In `~/quicklisp/local-projects/boondock/`, create `boondock.asd`:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")))))
```

In `src/`, create `package.lisp`:

```lisp
(defpackage #:boondock
  (:use #:cl)
  (:export #:start
           #:stop)
  (:documentation "The Boondock Notice Board, a web application."))
```

And `app.lisp`:

```lisp
(in-package #:boondock)

(defun app (env)
  "Answer every request to the notice board with the same greeting."
  (declare (ignore env))
  '(200 (:content-type "text/plain; charset=utf-8")
    ("Welcome to the Boondock Notice Board.")))

(defvar *server* nil
  "The handler of the running server, or NIL when the notice board is stopped.")

(defun start (&key (port 5000) (server :hunchentoot))
  "Start the notice board on PORT, with SERVER underneath, stopping it first if it's already running, and return its address."
  (when *server*
    (stop))
  (setf *server* (clack:clackup 'app :server server :port port :silent t))
  (format nil "http://localhost:~d/" port))

(defun stop ()
  "Stop the notice board, if it's running."
  (when *server*
    (clack:stop *server*)
    (setf *server* nil)))
```

##### In the REPL

```lisp
(ql:quickload "boondock" :silent t)

(boondock:start)
```

##### What You Should See

```lisp
* (ql:quickload "boondock" :silent t)
("boondock")

* (boondock:start)
"http://localhost:5000/"
```

##### On the Command Line

In a second terminal, ask the server for a page with `curl`, whose `-i` option shows you the response's status line and headers as well as its body:

```
$ curl -i http://localhost:5000/notices
```

##### What You Should See

```
$ curl -i http://localhost:5000/notices
HTTP/1.1 200 OK
Date: Wed, 30 Dec 2026 22:29:11 GMT
Server: Hunchentoot 1.3.1
Transfer-Encoding: chunked
Content-Type: text/plain; charset=utf-8

Welcome to the Boondock Notice Board.
```

Hunchentoot turned your list into a real HTTP response, adding the `Date`, `Server` and `Transfer-Encoding` headers itself, and the path you asked for made no difference, because `app` ignores its environment.  You passed `clackup` the symbol `app`, not the function `#'app`, and that matters more than it looks: Clack calls the symbol's function afresh for every request, so when you redefine `app`, the very next request gets the new definition, without a restart.  Redefine it now, at the REPL, to answer with the method and path of each request.

##### In the REPL

```lisp
(in-package #:boondock)

(defun app (env)
  "Answer every request with the method and path that it asked for."
  (list 200 '(:content-type "text/plain; charset=utf-8")
        (list (format nil "You asked for ~a ~a.~%"
                      (getf env :request-method)
                      (getf env :path-info)))))
```

##### What You Should See

```lisp
* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (defun app (env)
    "Answer every request with the method and path that it asked for."
    (list 200 '(:content-type "text/plain; charset=utf-8")
          (list (format nil "You asked for ~a ~a.~%"
                        (getf env :request-method)
                        (getf env :path-info)))))
APP
```

##### On the Command Line

```
$ curl http://localhost:5000/notices
```

##### What You Should See

```
$ curl http://localhost:5000/notices
You asked for GET /notices.
```

The environment carries the method as a keyword and the path as a string, under the keys `:request-method` and `:path-info`, along with everything else the server knows about the request, such as its headers and a stream for its body.  Changing a running server from the REPL like this is the interactive programming of Chapter 2.11, and it's the main reason to build a web application in Lisp; just remember that the definition you typed exists only in this image, so it's gone the next time you start the notice board from its source.

Since Clack stands between your application and the server, you can swap Hunchentoot for Woo with one argument.  Woo is built on libev, so install that first, with `sudo apt install libev4` on Debian or Ubuntu, or `brew install libev` on macOS.  The first time you start Woo, Quicklisp compiles it, and you'll see the output of your C compiler go by.

##### In the REPL

```lisp
(start :server :woo)
```

##### What You Should See

```lisp
* (start :server :woo)
"http://localhost:5000/"
```

##### On the Command Line

```
$ curl -i http://localhost:5000/
```

##### What You Should See

```
$ curl -i http://localhost:5000/
HTTP/1.1 200 OK
Date: Wed, 30 Dec 2026 22:29:13 GMT
Connection: keep-alive
Content-Type: text/plain; charset=utf-8
Transfer-Encoding: chunked

You asked for GET /.
```

Your application hasn't changed at all, but the headers have, since Woo sends a different set of them, and no `Server` header.  Clack loaded the Woo handler only when you asked for it, which is why `boondock.asd` only depends on `clack`.  Stop the server, and check that it's really gone.

##### In the REPL

```lisp
(stop)
```

##### What You Should See

```lisp
* (stop)
NIL
```

##### On the Command Line

```
$ curl http://localhost:5000/
```

##### What You Should See

```
$ curl http://localhost:5000/
curl: (7) Failed to connect to localhost port 5000 after 0 ms: Couldn't connect to server
```

#### Stage 2: Routing and Middleware

A notice board needs more than one page, so the next thing it needs is a *router*: a function that looks at each request's method and path, and decides which of your functions, called *handlers*, answers it.  You'll write a small one of your own, since it's only a few lines of Lisp, and it puts two tools from Chapter 1.21 to work: cl-ppcre scanners, compiled once from regular expressions, to match the paths, and Trivia, to take the environment apart.

The rest of the stage is *middleware*: a function that takes an application and returns a new application wrapped around it, which can look at or change each request on its way in, and each response on its way out.  Lack comes with middleware for serving static files and for printing errors, and you'll write one of your own, which times each request.

##### In the File

Replace `boondock.asd`, which now depends on Lack, cl-ppcre and Trivia, and defines a second system for the tests:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack"
               "lack" "lack-middleware-backtrace" "lack-middleware-static"
               "cl-ppcre" "trivia")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")
                             (:file "router"))))
  :in-order-to ((test-op (test-op "boondock/tests"))))

(defsystem "boondock/tests"
  :description "Tests for the Boondock Notice Board, run without a server."
  :author "Your Name <you@example.org>"
  :license "MIT"
  :depends-on ("boondock" "fiveam" "lack-test")
  :components ((:module "tests"
                :components ((:file "tests"))))
  :perform (test-op (operation component)
             (uiop:symbol-call :boondock/tests :run-tests)))
```

Replace `src/app.lisp`:

```lisp
(in-package #:boondock)

(defun text-response (status text &optional headers)
  "Return a response with STATUS whose body is TEXT, as plain text, with any extra HEADERS."
  (list status
        (list* :content-type "text/plain; charset=utf-8" headers)
        (list text)))

(defun time-requests (app)
  "Wrap APP in middleware that adds an X-Response-Time header to each response it finishes at once."
  (lambda (env)
    (let* ((start (get-internal-real-time))
           (response (funcall app env))
           (milliseconds (/ (* 1000.0 (- (get-internal-real-time) start))
                            internal-time-units-per-second)))
      (trivia:match response
        ((list status headers body)
         (list status
               (list* :x-response-time (format nil "~,1fms" milliseconds) headers)
               body))
        (_ response)))))

(defun static-root ()
  "Return the folder that the notice board serves its static files from."
  (asdf:system-relative-pathname "boondock" "static/"))

(defun make-app ()
  "Build the notice board: the router, wrapped in its middleware."
  (lack:builder
   :backtrace
   (:static :path "/static/" :root (static-root))
   #'time-requests
   'router))

(defvar *server* nil
  "The handler of the running server, or NIL when the notice board is stopped.")

(defun start (&key (port 5000) (server :hunchentoot) debug)
  "Start the notice board on PORT, with SERVER underneath, stopping it first if it's already running, and return its address.  With DEBUG, an error in a request enters the debugger instead of answering with a 500 response."
  (when *server*
    (stop))
  (setf *server* (clack:clackup (make-app) :server server :port port :debug debug :silent t))
  (format nil "http://localhost:~d/" port))

(defun stop ()
  "Stop the notice board, if it's running."
  (when *server*
    (clack:stop *server*)
    (setf *server* nil)))
```

Create `src/router.lisp`:

```lisp
(in-package #:boondock)

(defstruct route
  "A route from requests with METHOD whose path matches PATTERN, a regular expression, to HANDLER."
  (method :get :type keyword)
  (pattern "" :type string)
  (scanner nil)
  (handler nil :type symbol))

(defvar *routes* '()
  "The notice board's routes, in the order they're tried.")

(defun add-route (method pattern handler)
  "Route requests with METHOD whose whole path matches the regular expression PATTERN to the function named HANDLER, replacing any route with the same method and pattern, and return HANDLER."
  (let ((route (make-route :method method
                           :pattern pattern
                           :scanner (ppcre:create-scanner (format nil "^~a$" pattern))
                           :handler handler)))
    (setf *routes*
          (append (remove-if (lambda (old)
                               (and (eq (route-method old) method)
                                    (string= (route-pattern old) pattern)))
                             *routes*)
                  (list route)))
    handler))

(defun match-path (route path)
  "Return true, and the strings that the parenthesized groups in ROUTE's pattern matched in PATH, if PATH matches ROUTE."
  (multiple-value-bind (whole groups) (ppcre:scan-to-strings (route-scanner route) path)
    (values (and whole t) (coerce groups 'list))))

(defun router (env)
  "Call the handler of the first route that matches ENV's method and path, with ENV and the parts of the path its pattern picked out.  A HEAD request is answered like a GET request, and the server leaves out the body."
  (trivia:match env
    ((trivia:plist :request-method method :path-info path)
     (let ((wanted (if (eq method :head) :get method))
           (allowed '()))
       (dolist (route *routes*)
         (multiple-value-bind (matched groups) (match-path route path)
           (when matched
             (if (eq (route-method route) wanted)
                 (return-from router (apply (route-handler route) env groups))
                 (pushnew (route-method route) allowed)))))
       (if allowed
           (text-response 405 (format nil "~a isn't allowed here.~%" method)
                          (list :allow (format nil "~{~a~^, ~}" (reverse allowed))))
           (text-response 404 (format nil "There's no ~a here.~%" path)))))))

(defun home (env)
  "Greet visitors to the notice board."
  (declare (ignore env))
  (text-response 200 (format nil "Welcome to the Boondock Notice Board.~%")))

(defun show-notice (env id)
  "Show the notice numbered ID."
  (declare (ignore env))
  (text-response 200 (format nil "This will be notice number ~a.~%" id)))

(add-route :get "/" 'home)
(add-route :get "/notices/(\\d+)" 'show-notice)
```

Create a folder called `static` beside `src`, with a file called `readme.txt` inside it that says `The Boondock Notice Board serves its stylesheets and scripts from here.`  Then create a folder called `tests`, with `tests.lisp` inside it:

```lisp
(defpackage #:boondock/tests
  (:use #:cl #:fiveam)
  (:import-from #:lack/test #:generate-env)
  (:documentation "Tests for the Boondock Notice Board, run without a server."))

(in-package #:boondock/tests)

(def-suite boondock
  :description "Every test of the notice board.")

(in-suite boondock)

(defun request (path &rest args)
  "Send the notice board a made-up request for PATH, built from ARGS as GENERATE-ENV takes them, and return its response."
  (funcall (boondock::make-app) (apply #'generate-env path args)))

(test home-page
  (is (= 200 (first (request "/")))))

(test notice-by-number
  (is (= 200 (first (request "/notices/7"))))
  (is (= 404 (first (request "/notices/seven")))))

(test wrong-method
  (let ((response (request "/" :method :delete)))
    (is (= 405 (first response)))
    (is (string= "GET" (getf (second response) :allow)))))

(defun run-tests ()
  "Run every test."
  (run! 'boondock))
```

Each route is a structure that holds a method, the pattern it was made from, a scanner compiled from that pattern, and the name of a handler.  `add-route` wraps each pattern in `^` and `$`, so that it has to match the whole path, not just part of it, and replaces any route with the same method and pattern, so that you can redefine a route as freely as a function.  When a pattern has parenthesized groups, such as the `(\d+)` in `/notices/(\d+)`, `router` passes the strings they matched to the handler, after the environment, so `show-notice` gets the number of the notice it was asked for.  When the path matches a route but not its method, `router` answers 405 rather than 404, and lists the methods it does allow in an `Allow` header, as HTTP requires; a `HEAD` request is answered like a `GET` request, and the server leaves out the body.

`make-app` uses `lack:builder` to wrap `router` in its middleware, from the outside in: `:backtrace` prints the backtrace of any error to the terminal, `:static` serves anything under `/static/` from the `static` folder without ever calling `router`, and `time-requests` adds the time each request took as a header.  `time-requests` uses Trivia to check that the response is a list of three things before it changes it, because, as you'll see in Stage 7, a response can also be a function.  `start` now takes a `debug` option too: Clack's default would put you in the debugger, in the server's thread, whenever a handler signals an error, which is useful while you're writing a handler and dangerous on a live site, so the notice board answers with a 500 response unless you ask for the debugger.

##### In the REPL

```lisp
(ql:quickload "boondock" :silent t)

(boondock:start)
```

##### What You Should See

```lisp
* (ql:quickload "boondock" :silent t)
("boondock")

* (boondock:start)
"http://localhost:5000/"
```

##### On the Command Line

```
$ curl -i http://localhost:5000/notices/7
$ curl -i http://localhost:5000/notices/seven
$ curl -i -X DELETE http://localhost:5000/
$ curl -I http://localhost:5000/
$ curl http://localhost:5000/static/readme.txt
```

##### What You Should See

```
$ curl -i http://localhost:5000/notices/7
HTTP/1.1 200 OK
Date: Wed, 30 Dec 2026 22:29:15 GMT
Server: Hunchentoot 1.3.1
Transfer-Encoding: chunked
X-Response-Time: 0.0ms
Content-Type: text/plain; charset=utf-8

This will be notice number 7.

$ curl -i http://localhost:5000/notices/seven
HTTP/1.1 404 Not Found
Date: Wed, 30 Dec 2026 22:29:16 GMT
Server: Hunchentoot 1.3.1
Transfer-Encoding: chunked
X-Response-Time: 0.0ms
Content-Type: text/plain; charset=utf-8

There's no /notices/seven here.

$ curl -i -X DELETE http://localhost:5000/
HTTP/1.1 405 Method Not Allowed
Date: Wed, 30 Dec 2026 22:29:16 GMT
Server: Hunchentoot 1.3.1
Transfer-Encoding: chunked
Allow: GET
X-Response-Time: 0.0ms
Content-Type: text/plain; charset=utf-8

DELETE isn't allowed here.

$ curl -I http://localhost:5000/
HTTP/1.1 200 OK
Date: Wed, 30 Dec 2026 22:29:17 GMT
Server: Hunchentoot 1.3.1
Transfer-Encoding: chunked
X-Response-Time: 0.0ms
Content-Type: text/plain; charset=utf-8


$ curl http://localhost:5000/static/readme.txt
The Boondock Notice Board serves its stylesheets and scripts from here.
```

The response times will be different on your computer, and most will round to `0.0ms`, which says more about how little work a placeholder handler does than about the server.  Because the routes are data, in `*routes*`, you can add one to the running server just as you redefined `app` in Stage 1.

##### In the REPL

```lisp
(in-package #:boondock)

(defun about (env)
  "Say what the notice board is for."
  (declare (ignore env))
  (text-response 200 (format nil "Boondock's notice board, for everyone on Tertius.~%")))

(add-route :get "/about" 'about)
```

##### What You Should See

```lisp
* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (defun about (env)
    "Say what the notice board is for."
    (declare (ignore env))
    (text-response 200 (format nil "Boondock's notice board, for everyone on Tertius.~%")))
ABOUT

* (add-route :get "/about" 'about)
ABOUT
```

##### On the Command Line

```
$ curl http://localhost:5000/about
```

##### What You Should See

```
$ curl http://localhost:5000/about
Boondock's notice board, for everyone on Tertius.
```

The tests never start a server.  `generate-env`, from Lack's own test library, makes an environment just like the one a server would make, and `request` calls the whole application on it, middleware and all, so each test sees exactly what a browser would; that's the code that's easy to test, from Exercise 1.20.15, at the scale of a whole web application.  The system definition's `:perform` clause makes `asdf:test-system` call `run-tests`, as in Chapter 2.29.

##### In the REPL

```lisp
(asdf:test-system "boondock")

(stop)
```

##### What You Should See

```lisp
* (asdf:test-system "boondock")

Running test suite BOONDOCK
 Running test HOME-PAGE .
 Running test NOTICE-BY-NUMBER ..
 Running test WRONG-METHOD ..
 Did 5 checks.
    Pass: 5 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (stop)
NIL
```

#### Stage 3: Pages, Styles and Tailwind

The notice board's pages are written with Spinneret, which writes HTML from Lisp forms: each element is a list that starts with a keyword naming it, followed by its attributes as keyword arguments, and then its contents.  If you did Exercise 1.22.10, you've met it already.  For the styles, you'll use Tailwind's *utility classes*, small classes like `p-4` for padding and `bg-white` for a white background, which you combine on each element instead of writing a stylesheet by hand.  The Tailwind executable then scans your source for the classes you actually used, and writes a stylesheet with only those in it.

For now, the notices live in a list in memory, guarded by a lock, because every request runs in its own thread, as in Exercises 2.9.3 and 2.9.4.  That's enough to build the pages, and Stage 4 replaces it with PostgreSQL.

Download the standalone Tailwind executable for your platform from [Tailwind's releases on GitHub](https://github.com/tailwindlabs/tailwindcss/releases/latest): for Linux on Intel or AMD, it's `tailwindcss-linux-x64`, and for a Mac with Apple silicon, `tailwindcss-macos-arm64`.  Make it executable, and put it on your `PATH` as `tailwindcss`.

##### On the Command Line

```
$ curl -sSL -o tailwindcss https://github.com/tailwindlabs/tailwindcss/releases/latest/download/tailwindcss-linux-x64
$ chmod +x tailwindcss
$ sudo mv tailwindcss /usr/local/bin/
$ tailwindcss --help | head -1
```

##### What You Should See

```
$ tailwindcss --help | head -1
≈ tailwindcss v4.3.5
```

##### In the File

In `boondock.asd`, add `lack-request`, `bordeaux-threads`, `local-time` and `spinneret` to the dependencies of `"boondock"`, and `pages` to its files; the tests system stays the same:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack"
               "lack" "lack-request" "lack-middleware-backtrace" "lack-middleware-static"
               "cl-ppcre" "trivia" "bordeaux-threads" "local-time" "spinneret")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")
                             (:file "router")
                             (:file "pages"))))
  :in-order-to ((test-op (test-op "boondock/tests"))))
```

Create a folder called `assets` beside `src`, with a file called `app.css` inside it.  It's a configuration file for Tailwind, which tells it to include all of Tailwind and to look for classes in the files in `src`:

```css
@import "tailwindcss";
@source "../src";
```

The home page and the notice page move from `router.lisp` to `pages.lisp`, so in `src/router.lisp`, delete `home` and `show-notice`, and keep the two routes at the end:

```lisp
(add-route :get "/" 'home)
(add-route :get "/notices/(\\d+)" 'show-notice)
```

Create `src/pages.lisp`:

```lisp
(in-package #:boondock)

(defstruct notice
  "A notice on the board: who posted it, its title and body, and when."
  (id 0 :type integer)
  (author "" :type string)
  (title "" :type string)
  (body "" :type string)
  (posted (local-time:now)))

(defvar *notices* '()
  "Every notice on the board, newest first.  For now, they live only in memory.")

(defvar *notices-lock* (bt:make-lock "notices")
  "The lock that guards *NOTICES*, which every request thread can reach.")

(defun post-notice (author title body)
  "Put a new notice from AUTHOR on the board, and return it."
  (bt:with-lock-held (*notices-lock*)
    (let ((notice (make-notice :id (1+ (length *notices*)) :author author :title title :body body)))
      (push notice *notices*)
      notice)))

(defun html-response (status html)
  "Return a response with STATUS whose body is the string HTML."
  (list status '(:content-type "text/html; charset=utf-8") (list html)))

(defun redirect (location)
  "Return a response that sends the browser to LOCATION, with a GET request."
  (list 303 (list :location location) '()))

(defmacro with-page ((&key (title "Boondock Notice Board")) &body body)
  "Return a whole HTML page as a string, with TITLE and the board's stylesheet, whose main content is BODY, written for Spinneret."
  `(spinneret:with-html-string
     (:doctype)
     (:html :lang "en"
            (:head (:meta :charset "utf-8")
                   (:meta :name "viewport" :content "width=device-width, initial-scale=1")
                   (:title ,title)
                   (:link :rel "stylesheet" :href "/static/app.css"))
            (:body :class "bg-slate-100 text-slate-900"
                   (:main :class "mx-auto max-w-2xl p-6"
                          (:h1 :class "mb-6 text-3xl font-bold text-teal-800" ,title)
                          ,@body)))))

(defun notice-card (notice)
  "Write NOTICE as a card, inside WITH-PAGE."
  (spinneret:with-html
    (:article :class "mb-4 rounded-lg bg-white p-4 shadow"
              (:h2 :class "text-xl font-semibold" (notice-title notice))
              (:p :class "mt-2 whitespace-pre-line" (notice-body notice))
              (:p :class "mt-2 text-sm text-slate-500"
                  (format nil "Posted by ~a, ~a"
                          (notice-author notice)
                          (local-time:format-timestring nil (notice-posted notice)
                                                        :format '(:long-month " " :day ", " :year)))))))

(defun notice-form ()
  "Write the form for posting a notice, inside WITH-PAGE."
  (spinneret:with-html
    (:form :method "post" :action "/notices" :class "mb-8 space-y-2 rounded-lg bg-white p-4 shadow"
           (:input :name "author" :placeholder "Your name" :class "w-full rounded border p-2")
           (:input :name "title" :placeholder "Title" :class "w-full rounded border p-2")
           (:textarea :name "body" :placeholder "What's happening in Boondock?" :class "w-full rounded border p-2")
           (:button :type "submit" :class "rounded bg-teal-700 px-4 py-2 text-white" "Post"))))

(defun home (env)
  "Show the form for a new notice, and every notice on the board."
  (declare (ignore env))
  (html-response 200 (with-page ()
                       (notice-form)
                       (dolist (notice *notices*)
                         (notice-card notice)))))

(defun create-notice (env)
  "Post the notice in ENV's form, then send the browser back to the board."
  (let ((params (lack/request:request-body-parameters (lack/request:make-request env))))
    (flet ((param (name)
             (or (cdr (assoc name params :test #'string=)) "")))
      (post-notice (param "author") (param "title") (param "body"))
      (redirect "/"))))

(defun show-notice (env id)
  "Show the notice numbered ID, or say there's no such notice."
  (declare (ignore env))
  (let ((notice (find (parse-integer id) *notices* :key #'notice-id)))
    (if notice
        (html-response 200 (with-page (:title (notice-title notice))
                             (notice-card notice)))
        (text-response 404 (format nil "There's no notice number ~a.~%" id)))))

(add-route :post "/notices" 'create-notice)

(defun build-css ()
  "Build the board's stylesheet from assets/app.css, with Tailwind's standalone executable, which scans the Lisp source for the classes it uses."
  (let ((output (merge-pathnames "app.css" (static-root))))
    (uiop:run-program (list "tailwindcss"
                            "--input" (namestring (asdf:system-relative-pathname "boondock" "assets/app.css"))
                            "--output" (namestring output)
                            "--minify")
                      :output t :error-output :output)
    output))
```

In `tests/tests.lisp`, the placeholder for notice number 7 is gone, so change `notice-by-number`, and add two tests at the end:

```lisp
(test notice-by-number
  (is (= 404 (first (request "/notices/999999"))))
  (is (= 404 (first (request "/notices/seven")))))

(test posting-a-notice
  (let ((response (request "/notices" :method :post
                                      :content '(("author" . "Maureen") ("title" . "Lost cat")
                                                 ("body" . "Pixel, again.")))))
    (is (= 303 (first response)))
    (is (search "Lost cat" (first (third (request "/")))))))

(test escaping
  (request "/notices" :method :post
                      :content '(("author" . "Mallory") ("title" . "<script>alert(1)</script>") ("body" . "")))
  (let ((page (first (third (request "/")))))
    (is (search "&lt;script&gt;" page))
    (is (not (search "<script>alert" page)))))
```

`with-page` is a macro, because its body is Spinneret code that has to end up inside `spinneret:with-html-string`, where Spinneret can compile it.  `notice-card` and `notice-form` use `spinneret:with-html`, which writes into whatever page is being built when they're called, so you can call them from inside `with-page` like any other function.  Spinneret can also write classes in a shorthand, `(:main.p-6 ...)`, but Tailwind doesn't recognize the first class in a keyword like `:main.p-6`, because it can't tell where the tag ends and the class begins, so the notice board writes every class with `:class` instead.  `create-notice` reads the form with `lack/request`, and answers with a *303 See Other* response, which tells the browser to load the board with a `GET` request; then reloading the page doesn't post the notice twice.  `build-css` runs the Tailwind executable with `uiop:run-program`, as in Exercise 1.26.7, passing it a list of arguments rather than a string, so the shell never sees them.

##### In the REPL

```lisp
(ql:quickload "boondock" :silent t)

(in-package #:boondock)

(build-css)

(start)
```

##### What You Should See

```lisp
* (ql:quickload "boondock" :silent t)
("boondock")

* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (build-css)
≈ tailwindcss v4.3.5

Done in 51ms
#P"/home/you/quicklisp/local-projects/boondock/static/app.css"

* (start)
"http://localhost:5000/"
```

##### On the Command Line

Post a notice the way a browser does when someone fills in the form, then look at the board; then post a notice from someone with less friendly intentions, and look at it; then check that Tailwind found the button's class:

```
$ curl -i -d author=Maureen -d 'title=Lost cat' -d 'body=Pixel walked through a wall again.' http://localhost:5000/notices
$ curl -s http://localhost:5000/ | grep -A5 '<article'
$ curl -s -d author=Mallory --data-urlencode 'title=<script>alert(1)</script>' -d body=Hi http://localhost:5000/notices
$ curl -s http://localhost:5000/notices/2 | grep '<h2'
$ grep -o 'bg-teal-700{[^}]*}' static/app.css
```

##### What You Should See

```
$ curl -i -d author=Maureen -d 'title=Lost cat' -d 'body=Pixel walked through a wall again.' http://localhost:5000/notices
HTTP/1.1 303 See Other
Date: Wed, 30 Dec 2026 22:29:20 GMT
Server: Hunchentoot 1.3.1
Connection: Close
Location: /
X-Response-Time: 23.7ms
Content-Type: text/html; charset=utf-8


$ curl -s http://localhost:5000/ | grep -A5 '<article'
   <article
            class="mb-4 rounded-lg bg-white p-4 shadow">
    <h2 class="text-xl font-semibold">Lost cat</h2>
    <p class="mt-2 whitespace-pre-line">Pixel walked through a wall again.
    <p class="mt-2 text-sm text-slate-500">Posted by Maureen, December 30, 2026
   </article>

$ curl -s -d author=Mallory --data-urlencode 'title=<script>alert(1)</script>' -d body=Hi http://localhost:5000/notices

$ curl -s http://localhost:5000/notices/2 | grep '<h2'
    <h2 class="text-xl font-semibold">&lt;script&gt;alert(1)&lt;/script&gt;</h2>

$ grep -o 'bg-teal-700{[^}]*}' static/app.css
bg-teal-700{background-color:var(--color-teal-700)}
```

Mallory's title was a script, but it reached the page as text, because Spinneret escapes every string it writes into an element or an attribute; that's the most important security default on the Web, and it's one you get without asking.  Open [http://localhost:5000/](http://localhost:5000/) in your browser too, to see the board with its styles, and post a notice from the form.

##### In the REPL

```lisp
(asdf:test-system "boondock")

(stop)
```

##### What You Should See

```lisp
* (asdf:test-system "boondock")

Running test suite BOONDOCK
 Running test HOME-PAGE .
 Running test NOTICE-BY-NUMBER ..
 Running test WRONG-METHOD ..
 Running test POSTING-A-NOTICE ..
 Running test ESCAPING ..
 Did 9 checks.
    Pass: 9 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (stop)
NIL
```

Every notice you've posted is still in `*notices*`, and still on the board when you call `start` again, because stopping the server doesn't stop the image.  Quit the REPL, though, and they're all gone, which is no way to run a notice board.

#### Stage 4: Data That Outlives the Image

From now on, the notice board keeps its notices in PostgreSQL, through Postmodern, as the ledger did in Chapter 2.13.  Each request gets a connection to the database for as long as it runs, from a *pool* of open connections that Postmodern keeps, because opening a new connection for every request is slow.  Postmodern keeps the current connection in a special variable, `*database*`, and `with-connection` binds it, so each request's thread sees its own connection, as in Exercise 2.9.8.

As the notice board grows, its tables change, and the database on your server has to change with them, without losing what's in it.  Each change is a *migration*: a numbered list of S-SQL forms, applied in order, each in its own transaction, and recorded in a table of its own, so `migrate` applies only the ones the database hasn't seen.

Make the notice board's database, and one for its tests, as PostgreSQL's administrator, as you did in Exercise 2.13.14.

##### On the Command Line

```
$ createdb -U postgres --owner you boondock
$ createdb -U postgres --owner you boondock_test
```

##### In the File

In `boondock.asd`, add `postmodern` and `cl-postgres+local-time` to the dependencies of `"boondock"`, and `db` to its files, before `pages`:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack"
               "lack" "lack-request" "lack-middleware-backtrace" "lack-middleware-static"
               "cl-ppcre" "trivia" "bordeaux-threads" "local-time" "spinneret"
               "postmodern" "cl-postgres+local-time")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")
                             (:file "router")
                             (:file "db")
                             (:file "pages"))))
  :in-order-to ((test-op (test-op "boondock/tests"))))
```

In `src/package.lisp`, give Postmodern a nickname:

```lisp
(defpackage #:boondock
  (:use #:cl)
  (:local-nicknames (#:pomo #:postmodern))
  (:export #:start
           #:stop)
  (:documentation "The Boondock Notice Board, a web application."))
```

In `src/app.lisp`, add `with-database` to the middleware, after `:static`, so that static files don't use up a connection:

```lisp
(defun make-app ()
  "Build the notice board: the router, wrapped in its middleware."
  (lack:builder
   :backtrace
   (:static :path "/static/" :root (static-root))
   #'with-database
   #'time-requests
   'router))
```

Create `src/db.lisp`:

```lisp
(in-package #:boondock)

(local-time:set-local-time-cl-postgres-readers)

(defvar *database-spec* (list "boondock" "you" "secret" "localhost" :pooled-p t)
  "How to connect to the notice board's database: its name, the user and password, the host, and whether to pool connections.")

(defun with-database (app)
  "Wrap APP in middleware that gives each request a connection to the database, from the pool, for as long as the request takes."
  (lambda (env)
    (pomo:with-connection *database-spec*
      (funcall app env))))

(defparameter *migrations*
  '((1 (:create-table notices
        ((id :type serial :primary-key t)
         (author :type text)
         (title :type text)
         (body :type text)
         (posted :type timestamptz :default (:now))))))
  "Every change to the database's schema, numbered in the order it was made.  Add new ones at the end, and never change one that has been applied.")

(defun migrate ()
  "Apply every migration that the database hasn't seen yet, each in its own transaction, and return the numbers of the ones applied."
  (pomo:with-connection *database-spec*
    (unless (pomo:table-exists-p "migrations")
      (pomo:execute (:create-table 'migrations
                     ((version :type integer :primary-key t)
                      (applied :type timestamptz :default (:now))))))
    (loop for (version . forms) in *migrations*
          unless (pomo:query (:select 'version :from 'migrations :where (:= 'version '$1)) version :single)
            collect (pomo:with-transaction ()
                      (dolist (form forms)
                        (pomo:execute (s-sql:sql-compile form)))
                      (pomo:execute (:insert-into 'migrations :set 'version '$1) version)
                      version))))

(defclass notice ()
  ((id :col-type serial :reader notice-id
       :documentation "The notice's number, given to it by the database.")
   (author :col-type text :initarg :author :reader notice-author
           :documentation "The name of whoever posted it.")
   (title :col-type text :initarg :title :reader notice-title
          :documentation "Its title.")
   (body :col-type text :initarg :body :reader notice-body
         :documentation "What it says.")
   (posted :col-type timestamptz :col-default (:now) :reader notice-posted
           :documentation "When it was posted, as a LOCAL-TIME timestamp."))
  (:metaclass pomo:dao-class)
  (:keys id)
  (:table-name notices)
  (:documentation "A notice on the board, stored as a row of the NOTICES table."))

(define-condition invalid-input (error)
  ((field :initarg :field :reader invalid-field
          :documentation "The name of the field that was wrong.")
   (problem :initarg :problem :reader invalid-problem
            :documentation "What was wrong with it."))
  (:report (lambda (condition stream)
             (format stream "The ~a ~a."
                     (invalid-field condition)
                     (invalid-problem condition))))
  (:documentation "Signalled when input from a visitor doesn't fit what the notice board accepts."))

(defun check-text (field value &key (min 1) (max 200))
  "Return VALUE with the whitespace trimmed from both ends, or signal INVALID-INPUT naming FIELD if it isn't a string between MIN and MAX characters long."
  (let ((text (if (stringp value)
                  (string-trim '(#\Space #\Tab #\Newline #\Return) value)
                  "")))
    (cond ((< (length text) min)
           (error 'invalid-input :field field :problem "is missing"))
          ((> (length text) max)
           (error 'invalid-input :field field :problem (format nil "is longer than ~d characters" max)))
          (t text))))

(defun post-notice (author title body)
  "Check a new notice from AUTHOR, then store it in the database, and return it."
  (pomo:insert-dao (make-instance 'notice
                                  :author (check-text "name" author :max 60)
                                  :title (check-text "title" title :max 80)
                                  :body (check-text "notice" body :max 2000))))

(defun recent-notices (&optional (count 50))
  "Return the newest COUNT notices, newest first."
  (pomo:query-dao 'notice (:limit (:order-by (:select '* :from 'notices) (:desc 'id)) '$1) count))

(defun find-notice (id)
  "Return the notice numbered ID, or NIL if there isn't one."
  (pomo:get-dao 'notice id))
```

Replace `src/pages.lisp`, which no longer keeps the notices itself:

```lisp
(in-package #:boondock)

(defun html-response (status html)
  "Return a response with STATUS whose body is the string HTML."
  (list status '(:content-type "text/html; charset=utf-8") (list html)))

(defun redirect (location)
  "Return a response that sends the browser to LOCATION, with a GET request."
  (list 303 (list :location location) '()))

(defmacro with-page ((&key (title "Boondock Notice Board")) &body body)
  "Return a whole HTML page as a string, with TITLE and the board's stylesheet, whose main content is BODY, written for Spinneret."
  `(spinneret:with-html-string
     (:doctype)
     (:html :lang "en"
            (:head (:meta :charset "utf-8")
                   (:meta :name "viewport" :content "width=device-width, initial-scale=1")
                   (:title ,title)
                   (:link :rel "stylesheet" :href "/static/app.css"))
            (:body :class "bg-slate-100 text-slate-900"
                   (:main :class "mx-auto max-w-2xl p-6"
                          (:h1 :class "mb-6 text-3xl font-bold text-teal-800" ,title)
                          ,@body)))))

(defun notice-card (notice)
  "Write NOTICE as a card, inside WITH-PAGE."
  (spinneret:with-html
    (:article :class "mb-4 rounded-lg bg-white p-4 shadow"
              (:h2 :class "text-xl font-semibold" (notice-title notice))
              (:p :class "mt-2 whitespace-pre-line" (notice-body notice))
              (:p :class "mt-2 text-sm text-slate-500"
                  (format nil "Posted by ~a, ~a"
                          (notice-author notice)
                          (local-time:format-timestring nil (notice-posted notice)
                                                        :format '(:long-month " " :day ", " :year)))))))

(defun notice-form ()
  "Write the form for posting a notice, inside WITH-PAGE."
  (spinneret:with-html
    (:form :method "post" :action "/notices" :class "mb-8 space-y-2 rounded-lg bg-white p-4 shadow"
           (:input :name "author" :placeholder "Your name" :class "w-full rounded border p-2")
           (:input :name "title" :placeholder "Title" :class "w-full rounded border p-2")
           (:textarea :name "body" :placeholder "What's happening in Boondock?" :class "w-full rounded border p-2")
           (:button :type "submit" :class "rounded bg-teal-700 px-4 py-2 text-white" "Post"))))

(defun board-page (&optional problem)
  "Return the board's main page, with the form for a new notice, a PROBLEM with the last one if there was one, and the newest notices."
  (with-page ()
    (when problem
      (:p :class "mb-4 rounded bg-rose-100 p-3 text-rose-800" problem))
    (notice-form)
    (dolist (notice (recent-notices))
      (notice-card notice))))

(defun home (env)
  "Show the board's main page."
  (declare (ignore env))
  (html-response 200 (board-page)))

(defun create-notice (env)
  "Post the notice in ENV's form, then send the browser back to the board."
  (let ((params (lack/request:request-body-parameters (lack/request:make-request env))))
    (flet ((param (name)
             (or (cdr (assoc name params :test #'string=)) "")))
      (handler-case
          (progn
            (post-notice (param "author") (param "title") (param "body"))
            (redirect "/"))
        (invalid-input (problem)
          (html-response 422 (board-page (princ-to-string problem))))))))

(defun show-notice (env id)
  "Show the notice numbered ID, or say there's no such notice."
  (declare (ignore env))
  (let ((notice (find-notice (parse-integer id))))
    (if notice
        (html-response 200 (with-page (:title (notice-title notice))
                             (notice-card notice)))
        (text-response 404 (format nil "There's no notice number ~a.~%" id)))))

(add-route :post "/notices" 'create-notice)

(defun build-css ()
  "Build the board's stylesheet from assets/app.css, with Tailwind's standalone executable, which scans the Lisp source for the classes it uses."
  (let ((output (merge-pathnames "app.css" (static-root))))
    (uiop:run-program (list "tailwindcss"
                            "--input" (namestring (asdf:system-relative-pathname "boondock" "assets/app.css"))
                            "--output" (namestring output)
                            "--minify")
                      :output t :error-output :output)
    output))
```

In `tests/tests.lisp`, add a test for a notice without a title, and change `escaping`, whose notice now needs a body; then replace `run-tests`, so the tests use the test database, bringing it up to date first:

```lisp
(test missing-title
  (let ((response (request "/notices" :method :post
                                      :content '(("author" . "Lazarus") ("title" . "  ") ("body" . "Hi")))))
    (is (= 422 (first response)))
    (is (search "The title is missing." (first (third response))))))

(test escaping
  (request "/notices" :method :post
                      :content '(("author" . "Mallory") ("title" . "<script>alert(1)</script>") ("body" . "Hi")))
  (let ((page (first (third (request "/")))))
    (is (search "&lt;script&gt;" page))
    (is (not (search "<script>alert" page)))))

(defun run-tests ()
  "Run every test against the test database, bringing it up to date first, without touching the database that the notice board itself uses."
  (let ((boondock::*database-spec* (list "boondock_test" "you" "secret" "localhost" :pooled-p t)))
    (boondock::migrate)
    (run! 'boondock)))
```

`notice` is a database access object, from Exercise 2.13.16, whose slots match the columns of the `notices` table; `posted` gets its value from the database, which sets it to the current time, and `set-local-time-cl-postgres-readers` makes Postmodern read it back as a local-time timestamp, from Exercise 1.26.8.  `post-notice` checks every field with `check-text` before it stores anything, and signals `invalid-input`, a condition of your own, from Chapter 1.19, when a field won't do, so that `create-notice` can show the problem on the page, with a 422 status.  Every value from the browser reaches the database as a parameter, like the `$1` in `recent-notices`, never as part of the text of the query, and that's what keeps your queries safe from *SQL injection*, however strange the text someone sends.  `run-tests` binds `*database-spec*` only while the tests run, so they never touch the notice board's own data, and a server you start from the same REPL afterwards still uses the right database.

##### In the REPL

```lisp
(ql:quickload "boondock" :silent t)

(in-package #:boondock)

(migrate)

(migrate)

(start)
```

##### What You Should See

```lisp
* (ql:quickload "boondock" :silent t)
("boondock")

* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (migrate)
(1)

* (migrate)
NIL

* (start)
"http://localhost:5000/"
```

The first call to `migrate` made the `migrations` table and applied migration 1, and the second found nothing left to do; you can call it every time the notice board starts.

##### On the Command Line

```
$ curl -s -o /dev/null -w '%{http_code}\n' -d author=Maureen -d 'title=Lost cat' -d 'body=Pixel walked through a wall again.' http://localhost:5000/notices
$ curl -s -w '\n%{http_code}\n' -d author=Lazarus -d 'title= ' -d body=Hello http://localhost:5000/notices | grep -E 'missing|^[0-9]+$'
```

##### What You Should See

```
$ curl -s -o /dev/null -w '%{http_code}\n' -d author=Maureen -d 'title=Lost cat' -d 'body=Pixel walked through a wall again.' http://localhost:5000/notices
303

$ curl -s -w '\n%{http_code}\n' -d author=Lazarus -d 'title= ' -d body=Hello http://localhost:5000/notices | grep -E 'missing|^[0-9]+$'
      class="mb-4 rounded bg-rose-100 p-3 text-rose-800">The title is missing.
422
```

Now stop the server and start it again, and the notice is still there; you could quit the REPL instead, or restart your computer, and it would still be there.

##### In the REPL

```lisp
(stop)

(start)
```

##### What You Should See

```lisp
* (stop)
NIL

* (start)
"http://localhost:5000/"
```

##### On the Command Line

```
$ curl -s http://localhost:5000/notices/1 | grep '<h2'
```

##### What You Should See

```
$ curl -s http://localhost:5000/notices/1 | grep '<h2'
    <h2 class="text-xl font-semibold">Lost cat</h2>
```

Outside a request, nothing has bound `*database*`, so when you want the notices at the REPL, connect with `with-connection` yourself, just as the middleware does.

##### In the REPL

```lisp
(pomo:with-connection *database-spec*
  (mapcar #'notice-title (recent-notices)))

(asdf:test-system "boondock")

(stop)
```

##### What You Should See

```lisp
* (pomo:with-connection *database-spec*
    (mapcar #'notice-title (recent-notices)))
("Lost cat")

* (asdf:test-system "boondock")

Running test suite BOONDOCK
 Running test HOME-PAGE .
 Running test NOTICE-BY-NUMBER ..
 Running test WRONG-METHOD ..
 Running test POSTING-A-NOTICE ..
 Running test MISSING-TITLE ..
 Running test ESCAPING ..
 Did 11 checks.
    Pass: 11 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (stop)
NIL
```

#### Stage 5: A JSON API

Browsers read HTML, but other programs, including the front end you'll write in Stage 8, would rather read JSON.  The notice board's API answers under `/api/`, with the same notices as its pages, from the same functions underneath, written with jzon, as in Exercises 1.26.10 and 1.26.11.  An API also needs a way to report problems that a program can read, so each error becomes a JSON object with an `error` field and the right status code, through a handler that turns each kind of condition into its own response.

##### In the File

In `boondock.asd`, add `com.inuoe.jzon` to the dependencies, and `api` to the files, after `pages`:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack"
               "lack" "lack-request" "lack-middleware-backtrace" "lack-middleware-static"
               "cl-ppcre" "trivia" "bordeaux-threads" "local-time" "spinneret"
               "postmodern" "cl-postgres+local-time" "com.inuoe.jzon")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")
                             (:file "router")
                             (:file "db")
                             (:file "pages")
                             (:file "api"))))
  :in-order-to ((test-op (test-op "boondock/tests"))))
```

In `src/package.lisp`, give jzon a nickname too:

```lisp
(defpackage #:boondock
  (:use #:cl)
  (:local-nicknames (#:pomo #:postmodern)
                    (#:jzon #:com.inuoe.jzon))
  (:export #:start
           #:stop)
  (:documentation "The Boondock Notice Board, a web application."))
```

Create `src/api.lisp`:

```lisp
(in-package #:boondock)

(defun json-response (status data)
  "Return a response with STATUS whose body is DATA, written as JSON."
  (list status '(:content-type "application/json") (list (jzon:stringify data))))

(defun json-object (&rest keys-and-values)
  "Return a hash table that jzon writes as a JSON object, from alternating KEYS-AND-VALUES."
  (let ((object (make-hash-table :test 'equal)))
    (loop for (key value) on keys-and-values by #'cddr
          do (setf (gethash key object) value))
    object))

(defun json-error (status message)
  "Return a response with STATUS whose body is a JSON object holding MESSAGE as its error."
  (json-response status (json-object "error" message)))

(defun notice-json (notice)
  "Return NOTICE as a hash table, ready to be written as a JSON object."
  (json-object "id" (notice-id notice)
               "author" (notice-author notice)
               "title" (notice-title notice)
               "body" (notice-body notice)
               "posted" (local-time:format-rfc3339-timestring nil (notice-posted notice))))

(defun body-params (env)
  "Return the parameters in ENV's body, from a form or a JSON object, as an association list."
  (lack/request:request-body-parameters (lack/request:make-request env)))

(defmacro with-json-errors (&body body)
  "Run BODY, turning any INVALID-INPUT it signals into a 422 response, and any other error into a 500 response, both as JSON."
  `(handler-case (progn ,@body)
     (invalid-input (problem)
       (json-error 422 (princ-to-string problem)))
     (error ()
       (json-error 500 "Something went wrong on the notice board."))))

(defun list-notices-api (env)
  "Answer with the newest notices, as a JSON array."
  (declare (ignore env))
  (with-json-errors
    (json-response 200 (map 'vector #'notice-json (recent-notices)))))

(defun show-notice-api (env id)
  "Answer with the notice numbered ID, as a JSON object."
  (declare (ignore env))
  (with-json-errors
    (let ((notice (find-notice (parse-integer id))))
      (if notice
          (json-response 200 (notice-json notice))
          (json-error 404 (format nil "There's no notice number ~a." id))))))

(defun create-notice-api (env)
  "Post the notice in ENV's JSON body, and answer with it, as a JSON object."
  (with-json-errors
    (let ((params (body-params env)))
      (flet ((param (name)
               (cdr (assoc name params :test #'string=))))
        (if (and (search "application/json" (or (getf env :content-type) ""))
                 params)
            (json-response 201 (notice-json (post-notice (param "author") (param "title") (param "body"))))
            (json-error 400 "Send the notice as a JSON object."))))))

(add-route :get "/api/notices" 'list-notices-api)
(add-route :get "/api/notices/(\\d+)" 'show-notice-api)
(add-route :post "/api/notices" 'create-notice-api)
```

In `tests/tests.lisp`, add `(:local-nicknames (#:jzon #:com.inuoe.jzon))` to the `defpackage`, and two tests, with a function to post JSON, before `run-tests`:

```lisp
(defun post-json (path json)
  "Send the notice board a made-up POST request for PATH, with the string JSON as its body, and return its response."
  (request path :method :post :content json :headers '(("content-type" . "application/json"))))

(test api-round-trip
  (let* ((response (post-json "/api/notices" "{\"author\": \"Maureen\", \"title\": \"Dance on Saturday\", \"body\": \"At the grange hall.\"}"))
         (notice (jzon:parse (first (third response)))))
    (is (= 201 (first response)))
    (is (string= "Dance on Saturday" (gethash "title" notice)))
    (let ((again (jzon:parse (first (third (request (format nil "/api/notices/~d" (gethash "id" notice))))))))
      (is (string= "At the grange hall." (gethash "body" again))))))

(test api-errors
  (is (= 422 (first (post-json "/api/notices" "{\"author\": \"Maureen\", \"title\": \"\", \"body\": \"x\"}"))))
  (is (= 400 (first (post-json "/api/notices" "{\"title\": oops"))))
  (is (= 404 (first (request "/api/notices/999999")))))
```

jzon writes a hash table as a JSON object and a vector as an array, so `json-object` builds a hash table from its arguments, and `list-notices-api` turns the list of notices into a vector with `map`.  `with-json-errors` is a macro around `handler-case`, so that every handler in the API turns its conditions into responses the same way, and the last clause catches any other error, so that a bug never sends a program the backtrace of your server.  Lack parses the body of a request whose content type is JSON, just as it parses a form, but when the JSON is broken, it quietly returns no parameters at all, rather than signalling an error, so `create-notice-api` checks for that, and answers 400 with a message that says what to send.

##### In the REPL

```lisp
(ql:quickload '("boondock" "lack-test") :silent t)

(boondock:start)
```

##### What You Should See

```lisp
* (ql:quickload '("boondock" "lack-test") :silent t)
("boondock" "lack-test")

* (boondock:start)
"http://localhost:5000/"
```

##### On the Command Line

```
$ curl -s http://localhost:5000/api/notices
$ curl -i -H 'Content-Type: application/json' -d '{"author": "Lazarus", "title": "Ship for hire", "body": "Dora, with a navigator."}' http://localhost:5000/api/notices
$ curl -s -w '\n%{http_code}\n' -H 'Content-Type: application/json' -d '{"author": "Lazarus", "title": "", "body": "Hi"}' http://localhost:5000/api/notices
$ curl -s -w '\n%{http_code}\n' -H 'Content-Type: application/json' -d '{"title": oops' http://localhost:5000/api/notices
$ curl -s -w '\n%{http_code}\n' http://localhost:5000/api/notices/99
```

##### What You Should See

```
$ curl -s http://localhost:5000/api/notices
[{"id":1,"author":"Maureen","title":"Lost cat","body":"Pixel walked through a wall again.","posted":"2026-12-30T22:29:25.304167Z"}]

$ curl -i -H 'Content-Type: application/json' -d '{"author": "Lazarus", "title": "Ship for hire", "body": "Dora, with a navigator."}' http://localhost:5000/api/notices
HTTP/1.1 201 Created
Date: Wed, 30 Dec 2026 22:29:30 GMT
Server: Hunchentoot 1.3.1
Transfer-Encoding: chunked
X-Response-Time: 12.7ms
Content-Type: application/json

{"id":2,"author":"Lazarus","title":"Ship for hire","body":"Dora, with a navigator.","posted":"2026-12-30T22:29:30.015745Z"}

$ curl -s -w '\n%{http_code}\n' -H 'Content-Type: application/json' -d '{"author": "Lazarus", "title": "", "body": "Hi"}' http://localhost:5000/api/notices
{"error":"The title is missing."}
422

$ curl -s -w '\n%{http_code}\n' -H 'Content-Type: application/json' -d '{"title": oops' http://localhost:5000/api/notices
{"error":"Send the notice as a JSON object."}
400

$ curl -s -w '\n%{http_code}\n' http://localhost:5000/api/notices/99
{"error":"There's no notice number 99."}
404
```

The timestamps are in RFC 3339 format, in UTC, which every programming language can read.  Because the notice board is a function, you don't even need a server to use the API: call the application on an environment from `generate-env`, and read its answer with jzon.

##### In the REPL

```lisp
(in-package #:boondock)

(defparameter *response* (funcall (make-app) (lack/test:generate-env "/api/notices/2")))

(first *response*)

(defparameter *ship* (jzon:parse (first (third *response*))))

(gethash "title" *ship*)

(asdf:test-system "boondock")

(stop)
```

##### What You Should See

```lisp
* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (defparameter *response* (funcall (make-app) (lack/test:generate-env "/api/notices/2")))
*RESPONSE*

* (first *response*)
200

* (defparameter *ship* (jzon:parse (first (third *response*))))
*SHIP*

* (gethash "title" *ship*)
"Ship for hire"
T

* (asdf:test-system "boondock")

Running test suite BOONDOCK
 Running test HOME-PAGE .
 Running test NOTICE-BY-NUMBER ..
 Running test WRONG-METHOD ..
 Running test POSTING-A-NOTICE ..
 Running test MISSING-TITLE ..
 Running test ESCAPING ..
 Running test API-ROUND-TRIP ...
 Running test API-ERRORS ...
 Did 17 checks.
    Pass: 17 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (stop)
NIL
```

#### Stage 6: Accounts and Sessions

So far, anyone can post a notice under any name.  In this stage, the notice board gets accounts, with passwords stored as in Exercise 1.26.16, and *sessions*, which remember who has signed in from one request to the next: the server gives each browser a long random *session ID* in a cookie, and keeps what it knows about that browser under that ID.  Lack's session middleware does the work, and you give it a *store* of your own, which keeps each session in PostgreSQL, so that restarting the notice board signs nobody out.

Sessions bring their own attack.  Once a browser has a cookie, it sends it with every request to your server, even one that a page on another site made it send, so another site could post a notice in your name, if all it took were the cookie; that's *cross-site request forgery*, or CSRF.  Lack's CSRF middleware stops it by putting a random token in each session, which your forms carry in a hidden field, and rejecting every `POST`, `PUT`, `PATCH` or `DELETE` request that doesn't send the token back.  Another site can make your browser send its cookie, but it can't read your pages to learn the token.

##### In the File

In `boondock.asd`, add `lack-middleware-session`, `lack-middleware-csrf`, `babel` and `ironclad` to the dependencies, and `accounts` to the files, after `db`:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack"
               "lack" "lack-request" "lack-middleware-backtrace" "lack-middleware-static"
               "lack-middleware-session" "lack-middleware-csrf"
               "cl-ppcre" "trivia" "bordeaux-threads" "local-time" "spinneret"
               "postmodern" "cl-postgres+local-time" "com.inuoe.jzon" "babel" "ironclad")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")
                             (:file "router")
                             (:file "db")
                             (:file "accounts")
                             (:file "pages")
                             (:file "api"))))
  :in-order-to ((test-op (test-op "boondock/tests"))))
```

In `src/app.lisp`, add the session and CSRF middleware, after `with-database`, because the session store needs a connection:

```lisp
(defun make-app ()
  "Build the notice board: the router, wrapped in its middleware."
  (lack:builder
   :backtrace
   (:static :path "/static/" :root (static-root))
   #'with-database
   (:session :store (make-database-store) :state (session-state) :keep-empty nil)
   :csrf
   #'time-requests
   'router))
```

In `src/db.lisp`, add migration 2, which makes the tables for accounts and sessions, and connects each notice to the account that posted it.  Never change migration 1: on your server, it has already been applied.

```lisp
(defparameter *migrations*
  '((1 (:create-table notices
        ((id :type serial :primary-key t)
         (author :type text)
         (title :type text)
         (body :type text)
         (posted :type timestamptz :default (:now)))))
    (2 (:create-table accounts
        ((id :type serial :primary-key t)
         (name :type text :unique t)
         (password-hash :type text)
         (joined :type timestamptz :default (:now))))
       (:create-table sessions
        ((id :type text :primary-key t)
         (data :type text)
         (expires :type timestamptz)))
       (:alter-table notices :add-column account-id :type (or pomo:db-null integer)
        :references (accounts))))
  "Every change to the database's schema, numbered in the order it was made.  Add new ones at the end, and never change one that has been applied.")
```

Then add a slot to `notice`, after `posted`, for the account's number, which is `:null` for the notices posted before there were accounts:

```lisp
(defclass notice ()
  ((id :col-type serial :reader notice-id
       :documentation "The notice's number, given to it by the database.")
   (author :col-type text :initarg :author :reader notice-author
           :documentation "The name of whoever posted it.")
   (title :col-type text :initarg :title :reader notice-title
          :documentation "Its title.")
   (body :col-type text :initarg :body :reader notice-body
         :documentation "What it says.")
   (posted :col-type timestamptz :col-default (:now) :reader notice-posted
           :documentation "When it was posted, as a LOCAL-TIME timestamp.")
   (account-id :col-type (or pomo:db-null integer) :initarg :account-id :initform :null
               :reader notice-account-id
               :documentation "The number of the account that posted it, or :NULL for notices from before there were accounts."))
  (:metaclass pomo:dao-class)
  (:keys id)
  (:table-name notices)
  (:documentation "A notice on the board, stored as a row of the NOTICES table."))
```

And replace `post-notice`, which now takes an account instead of a name:

```lisp
(defun post-notice (account title body)
  "Check a new notice from ACCOUNT, then store it in the database, and return it."
  (pomo:insert-dao (make-instance 'notice
                                  :account-id (account-id account)
                                  :author (account-name account)
                                  :title (check-text "title" title :max 80)
                                  :body (check-text "notice" body :max 2000))))
```

Create `src/accounts.lisp`:

```lisp
(in-package #:boondock)

;;; Accounts

(defclass account ()
  ((id :col-type serial :reader account-id
       :documentation "The account's number, given to it by the database.")
   (name :col-type text :initarg :name :reader account-name
         :documentation "The name its owner signs in with, and posts under.")
   (password-hash :col-type text :initarg :password-hash :reader password-hash
                  :documentation "The password, stored with PBKDF2, never as it was typed.")
   (joined :col-type timestamptz :col-default (:now) :reader account-joined
           :documentation "When the account was made."))
  (:metaclass pomo:dao-class)
  (:keys id)
  (:table-name accounts)
  (:documentation "Someone who can sign in to the notice board, stored as a row of the ACCOUNTS table."))

(defun store-password (password)
  "Return a string that's safe to store, and that CHECK-PASSWORD can use."
  (ironclad:pbkdf2-hash-password-to-combined-string
   (babel:string-to-octets password)
   :salt (ironclad:make-random-salt)
   :digest :sha256
   :iterations 600000))

(defun check-password (password stored)
  "Return true if PASSWORD is the one that STORED was made from."
  (ironclad:pbkdf2-check-password (babel:string-to-octets password) stored))

(defun register-account (name password)
  "Make a new account called NAME, with PASSWORD, and return it, or signal INVALID-INPUT if either won't do."
  (let ((name (check-text "name" name :min 2 :max 30))
        (password (check-text "password" password :min 8 :max 200)))
    (handler-case
        (pomo:insert-dao (make-instance 'account :name name :password-hash (store-password password)))
      (cl-postgres-error:unique-violation ()
        (error 'invalid-input :field "name" :problem "is already taken")))))

(defun authenticate (name password)
  "Return the account called NAME if PASSWORD is its password, and NIL otherwise."
  (let ((account (first (pomo:query-dao 'account (:select '* :from 'accounts :where (:= 'name '$1)) name))))
    (and account
         (stringp password)
         (check-password password (password-hash account))
         account)))

;;; Sessions

(defstruct (database-store (:include lack/session/store:store))
  "A Lack session store that keeps each session as a JSON object in the SESSIONS table, so a restart signs nobody out.")

(defmethod lack/session/store:fetch-session ((store database-store) sid)
  (let ((data (pomo:query (:select 'data :from 'sessions
                           :where (:and (:= 'id '$1) (:> 'expires (:now))))
                          sid :single)))
    (and data (jzon:parse data))))

(defmethod lack/session/store:store-session ((store database-store) sid session)
  (pomo:execute (:insert-into 'sessions :set 'id '$1 'data '$2 'expires (:+ (:now) (:interval "14 days"))
                 :on-conflict-update 'id :update-set 'data '$2 'expires (:+ (:now) (:interval "14 days")))
                sid (jzon:stringify session)))

(defmethod lack/session/store:remove-session ((store database-store) sid)
  (pomo:execute (:delete-from 'sessions :where (:= 'id '$1)) sid))

(defvar *secure-cookies* nil
  "True when the session cookie may only travel over HTTPS, as it must once the board is deployed.")

(defun session-state ()
  "Return the settings for the session cookie: HttpOnly, so scripts can't read it, SameSite, so other sites can't send it, and Secure when *SECURE-COOKIES* is true."
  (lack/middleware/session/state/cookie:make-cookie-state
   :cookie-key "boondock.session"
   :httponly t
   :secure *secure-cookies*
   :samesite :lax
   :expires (* 14 24 60 60)))

(defun session (env)
  "Return ENV's session, a hash table."
  (getf env :lack.session))

(defun sign-in (env account)
  "Remember in ENV's session that ACCOUNT has signed in, under a new session ID."
  (setf (gethash "account" (session env)) (account-id account))
  (setf (getf (getf env :lack.session.options) :change-id) t))

(defun sign-out (env)
  "Forget ENV's session, and tell the browser to forget its cookie."
  (setf (getf (getf env :lack.session.options) :expire) t))

(defun current-account (env)
  "Return the account signed in to ENV's session, or NIL."
  (let ((id (gethash "account" (session env))))
    (and id (pomo:get-dao 'account id))))

(define-condition not-signed-in (error)
  ()
  (:report "Nobody is signed in.")
  (:documentation "Signalled when a request needs an account and its session doesn't have one."))

(defun require-account (env)
  "Return the account signed in to ENV's session, or signal NOT-SIGNED-IN."
  (or (current-account env)
      (error 'not-signed-in)))

(defun csrf-token (env)
  "Return the token that a form in ENV's session has to send back with it."
  (lack/middleware/csrf:csrf-token (session env)))
```

Replace `src/pages.lisp`, whose pages now know who's signed in:

```lisp
(in-package #:boondock)

(defun html-response (status html)
  "Return a response with STATUS whose body is the string HTML."
  (list status '(:content-type "text/html; charset=utf-8") (list html)))

(defun redirect (location)
  "Return a response that sends the browser to LOCATION, with a GET request."
  (list 303 (list :location location) '()))

(defun body-param (env name)
  "Return the parameter called NAME in ENV's body, from a form or a JSON object, or NIL."
  (cdr (assoc name (lack/request:request-body-parameters (lack/request:make-request env))
              :test #'string=)))

(defun csrf-field (env)
  "Write the hidden field that carries ENV's CSRF token, inside a form."
  (spinneret:with-html
    (:input :type "hidden" :name "_csrf_token" :value (csrf-token env))))

(defun navigation (env)
  "Write the links for signing in, or the name of whoever is signed in and a button for signing out."
  (let ((account (current-account env)))
    (spinneret:with-html
      (:nav :class "mb-6 flex items-center justify-between text-sm"
            (:a :href "/" :class "font-semibold text-teal-800" "Boondock")
            (if account
                (:form :method "post" :action "/logout" :class "flex items-center gap-3"
                       (csrf-field env)
                       (:span (format nil "Signed in as ~a" (account-name account)))
                       (:button :type "submit" :class "text-teal-700 underline" "Sign out"))
                (:span :class "flex gap-3"
                       (:a :href "/login" :class "text-teal-700 underline" "Sign in")
                       (:a :href "/register" :class "text-teal-700 underline" "Make an account")))))))

(defmacro with-page ((env &key (title "Boondock Notice Board")) &body body)
  "Return a whole HTML page as a string for ENV's request, with TITLE, the board's stylesheet and its navigation, whose main content is BODY, written for Spinneret."
  `(spinneret:with-html-string
     (:doctype)
     (:html :lang "en"
            (:head (:meta :charset "utf-8")
                   (:meta :name "viewport" :content "width=device-width, initial-scale=1")
                   (:title ,title)
                   (:link :rel "stylesheet" :href "/static/app.css"))
            (:body :class "bg-slate-100 text-slate-900"
                   (:main :class "mx-auto max-w-2xl p-6"
                          (navigation ,env)
                          (:h1 :class "mb-6 text-3xl font-bold text-teal-800" ,title)
                          ,@body)))))

(defun problem-box (problem)
  "Write PROBLEM, if there is one, in a box the reader can't miss."
  (when problem
    (spinneret:with-html
      (:p :class "mb-4 rounded bg-rose-100 p-3 text-rose-800" problem))))

(defun notice-card (notice)
  "Write NOTICE as a card, inside WITH-PAGE."
  (spinneret:with-html
    (:article :class "mb-4 rounded-lg bg-white p-4 shadow"
              (:h2 :class "text-xl font-semibold" (notice-title notice))
              (:p :class "mt-2 whitespace-pre-line" (notice-body notice))
              (:p :class "mt-2 text-sm text-slate-500"
                  (format nil "Posted by ~a, ~a"
                          (notice-author notice)
                          (local-time:format-timestring nil (notice-posted notice)
                                                        :format '(:long-month " " :day ", " :year)))))))

(defun notice-form (env)
  "Write the form for posting a notice, inside WITH-PAGE."
  (spinneret:with-html
    (:form :method "post" :action "/notices" :class "mb-8 space-y-2 rounded-lg bg-white p-4 shadow"
           (csrf-field env)
           (:input :name "title" :placeholder "Title" :class "w-full rounded border p-2")
           (:textarea :name "body" :placeholder "What's happening in Boondock?" :class "w-full rounded border p-2")
           (:button :type "submit" :class "rounded bg-teal-700 px-4 py-2 text-white" "Post"))))

(defun board-page (env &optional problem)
  "Return the board's main page for ENV's request, with a PROBLEM with the last notice if there was one, the form for a new notice if someone is signed in, and the newest notices."
  (with-page (env)
    (problem-box problem)
    (if (current-account env)
        (notice-form env)
        (:p :class "mb-8" "Sign in to post a notice."))
    (dolist (notice (recent-notices))
      (notice-card notice))))

(defun home (env)
  "Show the board's main page."
  (html-response 200 (board-page env)))

(defun create-notice (env)
  "Post the notice in ENV's form as whoever is signed in, then send the browser back to the board."
  (handler-case
      (progn
        (post-notice (require-account env) (body-param env "title") (body-param env "body"))
        (redirect "/"))
    (not-signed-in ()
      (redirect "/login"))
    (invalid-input (problem)
      (html-response 422 (board-page env (princ-to-string problem))))))

(defun show-notice (env id)
  "Show the notice numbered ID, or say there's no such notice."
  (let ((notice (find-notice (parse-integer id))))
    (if notice
        (html-response 200 (with-page (env :title (notice-title notice))
                             (notice-card notice)))
        (text-response 404 (format nil "There's no notice number ~a.~%" id)))))

(defun account-page (env title action button &optional problem)
  "Return a page for ENV's request with TITLE and a form for a name and password, which sends them to ACTION with BUTTON, and a PROBLEM if there was one."
  (with-page (env :title title)
    (problem-box problem)
    (:form :method "post" :action action :class "space-y-2 rounded-lg bg-white p-4 shadow"
           (csrf-field env)
           (:input :name "name" :placeholder "Name" :class "w-full rounded border p-2")
           (:input :name "password" :type "password" :placeholder "Password" :class "w-full rounded border p-2")
           (:button :type "submit" :class "rounded bg-teal-700 px-4 py-2 text-white" button))))

(defun register-page (env)
  "Show the form for making an account."
  (html-response 200 (account-page env "Make an account" "/register" "Make it")))

(defun register (env)
  "Make the account in ENV's form, sign it in, and send the browser to the board."
  (handler-case
      (progn
        (sign-in env (register-account (body-param env "name") (body-param env "password")))
        (redirect "/"))
    (invalid-input (problem)
      (html-response 422 (account-page env "Make an account" "/register" "Make it"
                                       (princ-to-string problem))))))

(defun login-page (env)
  "Show the form for signing in."
  (html-response 200 (account-page env "Sign in" "/login" "Sign in")))

(defun login (env)
  "Sign in the account named in ENV's form, if its password is right, and send the browser to the board."
  (let ((account (authenticate (body-param env "name") (body-param env "password"))))
    (cond (account
           (sign-in env account)
           (redirect "/"))
          (t
           (html-response 401 (account-page env "Sign in" "/login" "Sign in"
                                            "That name and password don't match an account."))))))

(defun logout (env)
  "Sign out, and send the browser to the board."
  (sign-out env)
  (redirect "/"))

(add-route :post "/notices" 'create-notice)
(add-route :get "/register" 'register-page)
(add-route :post "/register" 'register)
(add-route :get "/login" 'login-page)
(add-route :post "/login" 'login)
(add-route :post "/logout" 'logout)

(defun build-css ()
  "Build the board's stylesheet from assets/app.css, with Tailwind's standalone executable, which scans the Lisp source for the classes it uses."
  (let ((output (merge-pathnames "app.css" (static-root))))
    (uiop:run-program (list "tailwindcss"
                            "--input" (namestring (asdf:system-relative-pathname "boondock" "assets/app.css"))
                            "--output" (namestring output)
                            "--minify")
                      :output t :error-output :output)
    output))
```

In `src/api.lisp`, delete `body-params`, since `pages.lisp` now has `body-param`, and replace `with-json-errors` and `create-notice-api`, so that a notice from the API needs an account too:

```lisp
(defmacro with-json-errors (&body body)
  "Run BODY, turning any NOT-SIGNED-IN it signals into a 401 response, any INVALID-INPUT into a 422 response, and any other error into a 500 response, all as JSON."
  `(handler-case (progn ,@body)
     (not-signed-in ()
       (json-error 401 "Sign in first."))
     (invalid-input (problem)
       (json-error 422 (princ-to-string problem)))
     (error ()
       (json-error 500 "Something went wrong on the notice board."))))

(defun create-notice-api (env)
  "Post the notice in ENV's JSON body as whoever is signed in, and answer with it, as a JSON object."
  (with-json-errors
    (let ((account (require-account env)))
      (if (search "application/json" (or (getf env :content-type) ""))
          (json-response 201 (notice-json (post-notice account (body-param env "title") (body-param env "body"))))
          (json-error 400 "Send the notice as a JSON object.")))))
```

Replace `tests/tests.lisp`.  The tests now act like a browser: `request` keeps the session cookie that the notice board sends, and sends it back, and `submit` fills in a form with its CSRF token, just as a browser would send it.

```lisp
(defpackage #:boondock/tests
  (:use #:cl #:fiveam)
  (:import-from #:lack/test #:generate-env)
  (:local-nicknames (#:jzon #:com.inuoe.jzon))
  (:documentation "Tests for the Boondock Notice Board, run without a server."))

(in-package #:boondock/tests)

(def-suite boondock
  :description "Every test of the notice board.")

(in-suite boondock)

(defvar *cookie* nil
  "The session cookie that the made-up browser sends back, or NIL before it has one.")

(defun request (path &rest args &key method content headers)
  "Send the notice board a made-up request for PATH, with the session cookie if there is one, and return its response, keeping any new session cookie it sets."
  (declare (ignore method content headers))
  (let* ((env (apply #'generate-env path
                     (if *cookie*
                         (list* :cookies (list (cons "boondock.session" *cookie*)) args)
                         args)))
         (response (funcall (boondock::make-app) env))
         (set-cookie (getf (second response) :set-cookie)))
    (when set-cookie
      (setf *cookie* (ppcre:register-groups-bind (value) ("boondock.session=([^;]*)" set-cookie)
                       value)))
    response))

(defun page (path)
  "Return the body of the page at PATH."
  (first (third (request path))))

(defun token (path)
  "Return the CSRF token from the form on the page at PATH."
  (ppcre:register-groups-bind (value) ("name=_csrf_token\\s+value=([^\\s>]+)" (page path))
    (string-trim "\"" value)))

(defun submit (path form &key (from path))
  "Fill in the form on the page FROM with the alist FORM and its CSRF token, and send it to PATH."
  (request path :method :post :content (acons "_csrf_token" (token from) form)))

(defmacro with-new-browser (&body body)
  "Run BODY as a browser that has never visited the notice board."
  `(let ((*cookie* nil))
     ,@body))

(defvar *names* (make-random-state t)
  "A random state seeded afresh in each image, so the names of test accounts don't repeat from one run to the next.")

(defun unique-name (base)
  "Return BASE followed by a random number, for accounts that mustn't clash with the ones made by earlier runs."
  (format nil "~a~d" base (random 1000000000 *names*)))

(test home-page
  (with-new-browser
    (is (= 200 (first (request "/"))))))

(test notice-by-number
  (with-new-browser
    (is (= 404 (first (request "/notices/999999"))))
    (is (= 404 (first (request "/notices/seven"))))))

(test wrong-method
  (with-new-browser
    (let ((response (request "/register" :method :put :content (list (cons "_csrf_token" (token "/register"))))))
      (is (= 405 (first response)))
      (is (string= "GET, POST" (getf (second response) :allow))))))

(test csrf
  (with-new-browser
    (is (= 400 (first (request "/login" :method :post :content '(("name" . "x") ("password" . "y"))))))))

(test accounts
  (with-new-browser
    (let ((name (unique-name "Maureen")))
      (is (= 303 (first (submit "/register" `(("name" . ,name) ("password" . "Tertius-1882"))))))
      (let ((page (page "/")))
        (is (search name page))
        (is (search "Sign out" page)))
      (is (= 303 (first (submit "/logout" '() :from "/"))))
      (is (search "Sign in to post a notice." (page "/")))
      (is (= 401 (first (submit "/login" `(("name" . ,name) ("password" . "wrong password"))))))
      (is (= 303 (first (submit "/login" `(("name" . ,name) ("password" . "Tertius-1882"))))))
      (is (= 422 (first (with-new-browser
                          (submit "/register" `(("name" . ,name) ("password" . "Tertius-1882")))))))
      (is (= 422 (first (with-new-browser
                          (submit "/register" `(("name" . ,(unique-name "Lazarus")) ("password" . "short"))))))))))

(defun sign-up ()
  "Make a new account in the current browser, and sign it in."
  (submit "/register" `(("name" . ,(unique-name "Lazarus")) ("password" . "Tertius-1882"))))

(test posting-a-notice
  (with-new-browser
    (let ((body (unique-name "Pixel walked through a wall, number ")))
      (is (= 303 (first (submit "/notices" `(("title" . "Lost cat") ("body" . ,body)) :from "/login"))))
      (is (not (search body (page "/"))))
      (sign-up)
      (is (= 303 (first (submit "/notices" `(("title" . "Lost cat") ("body" . ,body)) :from "/"))))
      (is (search body (page "/"))))))

(test missing-title
  (with-new-browser
    (sign-up)
    (let ((response (submit "/notices" '(("title" . "  ") ("body" . "Hi")) :from "/")))
      (is (= 422 (first response)))
      (is (search "The title is missing." (first (third response)))))))

(test escaping
  (with-new-browser
    (sign-up)
    (submit "/notices" '(("title" . "<script>alert(1)</script>") ("body" . "Hi")) :from "/")
    (let ((page (page "/")))
      (is (search "&lt;script&gt;" page))
      (is (not (search "<script>alert" page))))))

(defun post-json (path json)
  "Send the notice board a made-up POST request for PATH, with the string JSON as its body, and return its response."
  (request path :method :post :content json :headers '(("content-type" . "application/json"))))

(defun notice-json (title body)
  "Return a JSON object for a notice with TITLE and BODY, carrying the current browser's CSRF token, which the sign-in form always has."
  (let ((object (make-hash-table :test 'equal)))
    (setf (gethash "title" object) title
          (gethash "body" object) body
          (gethash "_csrf_token" object) (token "/login"))
    (jzon:stringify object)))

(test api-round-trip
  (with-new-browser
    (sign-up)
    (let* ((response (post-json "/api/notices" (notice-json "Dance on Saturday" "At the grange hall.")))
           (notice (jzon:parse (first (third response)))))
      (is (= 201 (first response)))
      (is (string= "Dance on Saturday" (gethash "title" notice)))
      (let ((again (jzon:parse (page (format nil "/api/notices/~d" (gethash "id" notice))))))
        (is (string= "At the grange hall." (gethash "body" again)))))))

(test api-errors
  (with-new-browser
    (is (= 401 (first (post-json "/api/notices" (notice-json "Hello" "Is anyone there?")))))
    (is (= 400 (first (post-json "/api/notices" "{\"title\": \"no token\"}"))))
    (sign-up)
    (is (= 422 (first (post-json "/api/notices" (notice-json "" "x")))))
    (is (= 404 (first (request "/api/notices/999999"))))))

(defun run-tests ()
  "Run every test against the test database, bringing it up to date first, without touching the database that the notice board itself uses."
  (let ((boondock::*database-spec* (list "boondock_test" "you" "secret" "localhost" :pooled-p t)))
    (boondock::migrate)
    (run! 'boondock)))
```

`register-account` doesn't check whether a name is taken before it stores an account; it lets the database's `unique` constraint, from migration 2, reject the duplicate, and turns PostgreSQL's error into `invalid-input`.  Checking first would leave a gap between the check and the insert, in which another request could take the same name.  `database-store` includes Lack's `store` structure, and specializes the three generic functions that Lack calls to fetch, store and remove a session, storing each session's hash table as a JSON object.  `session-state` sets three flags on the cookie: `HttpOnly`, so that no script on any page can read it, `SameSite`, so that browsers don't send it with requests from other sites in the first place, and `Secure`, so that it only ever travels over HTTPS, which you'll turn on in Stage 9, when there is HTTPS.  `sign-in` asks Lack for a new session ID once someone has signed in, so that an ID an attacker might have planted in a browser beforehand is worth nothing afterwards; that attack is called *session fixation*.  Lastly, `:keep-empty nil` tells Lack not to store a session for a request that never puts anything in it, so that API calls and health checks don't fill the `sessions` table with empty rows.

##### In the REPL

```lisp
(ql:quickload "boondock" :silent t)

(in-package #:boondock)

(migrate)

(pomo:with-connection *database-spec*
  (account-name (register-account "Maureen" "Tertius-1882")))

(pomo:with-connection *database-spec*
  (handler-case (register-account "Maureen" "another password")
    (invalid-input (problem)
      (princ-to-string problem))))

(pomo:with-connection *database-spec*
  (list (account-name (authenticate "Maureen" "Tertius-1882"))
        (authenticate "Maureen" "tertius-1882")))

(start)
```

##### What You Should See

```lisp
* (ql:quickload "boondock" :silent t)
("boondock")

* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (migrate)
(2)

* (pomo:with-connection *database-spec*
    (account-name (register-account "Maureen" "Tertius-1882")))
"Maureen"

* (pomo:with-connection *database-spec*
    (handler-case (register-account "Maureen" "another password")
      (invalid-input (problem)
        (princ-to-string problem))))
"The name is already taken."

* (pomo:with-connection *database-spec*
    (list (account-name (authenticate "Maureen" "Tertius-1882"))
          (authenticate "Maureen" "tertius-1882")))
("Maureen" NIL)

* (start)
"http://localhost:5000/"
```

Migration 2 was applied, and migration 1 wasn't applied again.  Each call to `register-account` and `authenticate` takes a moment, since PBKDF2 runs its hash function 600,000 times for each password, on purpose, so that anyone guessing passwords has to wait just as long for each guess.

##### On the Command Line

```
$ curl -si http://localhost:5000/login | grep -i '^set-cookie'
$ curl -i -d name=Maureen -d password=Tertius-1882 http://localhost:5000/login
```

##### What You Should See

```
$ curl -si http://localhost:5000/login | grep -i '^set-cookie'
Set-Cookie: boondock.session=28e4023ce3bfca38372b5bea16ca789ec457384e; path=/; expires=Wed, 13 Jan 2027 22:29:38 GMT; HttpOnly; SameSite=Lax

$ curl -i -d name=Maureen -d password=Tertius-1882 http://localhost:5000/login
HTTP/1.1 400 Bad Request
Date: Wed, 30 Dec 2026 22:29:39 GMT
Server: Hunchentoot 1.3.1
Content-Length: 31
Content-Type: text/plain

Bad Request: invalid CSRF token
```

The sign-in page put a CSRF token in a new session, so the notice board sent a cookie for it, with the `HttpOnly` and `SameSite` flags, and a new session ID will be different on your computer.  Signing in without a token was rejected before it ever reached `login`.  To sign in properly from the REPL, use the browser from your tests, which reads the token from the form, the way a browser does.

##### In the REPL

```lisp
(asdf:load-system "boondock/tests")

(in-package #:boondock/tests)

(with-new-browser
  (page "/login")
  (let ((before *cookie*))
    (list (first (submit "/login" '(("name" . "Maureen") ("password" . "Tertius-1882"))))
          (string= before *cookie*)
          (and (search "Sign out" (page "/")) t))))

(pomo:with-connection boondock::*database-spec*
  (pomo:query "select data from sessions where data like '%account%'" :single))

(asdf:test-system "boondock")

(boondock:stop)
```

##### What You Should See

```lisp
* (asdf:load-system "boondock/tests")
T

* (in-package #:boondock/tests)
#<PACKAGE "BOONDOCK/TESTS">

* (with-new-browser
    (page "/login")
    (let ((before *cookie*))
      (list (first (submit "/login" '(("name" . "Maureen") ("password" . "Tertius-1882"))))
            (string= before *cookie*)
            (and (search "Sign out" (page "/")) t))))
(303 NIL T)

* (pomo:with-connection boondock::*database-spec*
    (pomo:query "select data from sessions where data like '%account%'" :single))
"{\"_csrf_token\":\"e860c3e3eb70469868cf8e4dba67cc3b27683342\",\"account\":1}"
1

* (asdf:test-system "boondock")

Running test suite BOONDOCK
 Running test HOME-PAGE .
 Running test NOTICE-BY-NUMBER ..
 Running test WRONG-METHOD ..
 Running test CSRF .
 Running test ACCOUNTS .........
 Running test POSTING-A-NOTICE ....
 Running test MISSING-TITLE ..
 Running test ESCAPING ..
 Running test API-ROUND-TRIP ...
 Running test API-ERRORS ....
 Did 30 checks.
    Pass: 30 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (boondock:stop)
NIL
```

Signing in answered with a redirect to the board, the board showed the button for signing out, and the session cookie was a different one after signing in, so session fixation is no use against the notice board.  The session itself is a row in PostgreSQL, whose data is a JSON object with the CSRF token and the number of Maureen's account; `query` also returns the number of rows it found.  Open the board in your browser, make an account, and post a notice under it.

#### Stage 7: Live Updates over WebSockets

A page in a browser has no way to know that someone else has just posted a notice, unless it asks the server again and again.  A *WebSocket* lets the server tell it instead: the browser asks for an ordinary HTTP request to be *upgraded* to a WebSocket, and then the same connection stays open, and either side can send the other a message at any time.  websocket-driver does this on top of Clack, and the notice board keeps the connection of every browser that's watching it, so that it can send each new notice to all of them.

A WebSocket is also why `time-requests` checked the shape of each response in Stage 2.  Instead of a list, `live` returns a function, a *delayed response*, which Clack calls once the middleware has finished with the request, passing it a function for sending the response; `live`'s ignores that, and hands the connection to websocket-driver instead, which keeps it for as long as it stays open.

##### In the File

In `boondock.asd`, add `websocket-driver-server` and `parenscript` to the dependencies, and `live` to the files, after `api`:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack"
               "lack" "lack-request" "lack-middleware-backtrace" "lack-middleware-static"
               "lack-middleware-session" "lack-middleware-csrf"
               "cl-ppcre" "trivia" "bordeaux-threads" "local-time" "spinneret"
               "postmodern" "cl-postgres+local-time" "com.inuoe.jzon" "babel" "ironclad"
               "websocket-driver-server" "parenscript")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")
                             (:file "router")
                             (:file "db")
                             (:file "accounts")
                             (:file "pages")
                             (:file "api")
                             (:file "live"))))
  :in-order-to ((test-op (test-op "boondock/tests"))))
```

In `src/package.lisp`, give websocket-driver a nickname:

```lisp
(defpackage #:boondock
  (:use #:cl)
  (:local-nicknames (#:pomo #:postmodern)
                    (#:jzon #:com.inuoe.jzon)
                    (#:wsd #:websocket-driver))
  (:export #:start
           #:stop)
  (:documentation "The Boondock Notice Board, a web application."))
```

Create `src/live.lisp`:

```lisp
(in-package #:boondock)

(defvar *listeners* '()
  "The WebSocket connections of every browser that's watching the board.")

(defvar *listeners-lock* (bt:make-lock "listeners")
  "The lock that guards *LISTENERS*, which every request thread can reach.")

(defun live (env)
  "Open a WebSocket connection to ENV's browser, and keep it in *LISTENERS* until it closes."
  (let ((ws (wsd:make-server env)))
    (wsd:on :open ws
            (lambda ()
              (bt:with-lock-held (*listeners-lock*)
                (push ws *listeners*))))
    (wsd:on :close ws
            (lambda (&key code reason)
              (declare (ignore code reason))
              (bt:with-lock-held (*listeners-lock*)
                (setf *listeners* (remove ws *listeners*)))))
    (lambda (responder)
      (declare (ignore responder))
      (wsd:start-connection ws))))

(defun broadcast (notice)
  "Send NOTICE, as JSON, to every browser that's watching the board, and return how many there were."
  (let ((message (jzon:stringify (notice-json notice)))
        (listeners (bt:with-lock-held (*listeners-lock*)
                     (copy-list *listeners*))))
    (dolist (ws listeners)
      (ignore-errors (wsd:send ws message)))
    (length listeners)))

(defun publish-notice (account title body)
  "Post a new notice from ACCOUNT, send it to every browser that's watching the board, and return it."
  (let ((notice (post-notice account title body)))
    (broadcast notice)
    notice))

(defun live-script ()
  "Return the JavaScript that opens a WebSocket to the board, and puts each new notice at the top of the page as it arrives."
  (ps:ps
    (let ((socket (ps:new (*web-socket (+ (if (= (ps:@ location protocol) "https:") "wss://" "ws://")
                                          (ps:@ location host)
                                          "/live")))))
      (setf (ps:@ socket onmessage)
            (lambda (event)
              (let ((notice (ps:chain *json* (parse (ps:@ event data))))
                    (card (ps:chain document (create-element "article"))))
                (setf (ps:@ card class-name) "mb-4 rounded-lg bg-white p-4 shadow"
                      (ps:@ card text-content) (+ (ps:@ notice title) ": " (ps:@ notice body)))
                (ps:chain document (get-element-by-id "notices") (prepend card))))))))

(add-route :get "/live" 'live)
```

Both ways of posting a notice now go through `publish-notice`, so in `src/pages.lisp`, replace `create-notice` and `board-page`, which puts the notices in a section the script can find, and adds the script to the page:

```lisp
(defun board-page (env &optional problem)
  "Return the board's main page for ENV's request, with a PROBLEM with the last notice if there was one, the form for a new notice if someone is signed in, and the newest notices."
  (with-page (env)
    (problem-box problem)
    (if (current-account env)
        (notice-form env)
        (:p :class "mb-8" "Sign in to post a notice."))
    (:section :id "notices"
              (dolist (notice (recent-notices))
                (notice-card notice)))
    (:script (:raw (live-script)))))

(defun create-notice (env)
  "Post the notice in ENV's form as whoever is signed in, then send the browser back to the board."
  (handler-case
      (progn
        (publish-notice (require-account env) (body-param env "title") (body-param env "body"))
        (redirect "/"))
    (not-signed-in ()
      (redirect "/login"))
    (invalid-input (problem)
      (html-response 422 (board-page env (princ-to-string problem))))))
```

And in `src/api.lisp`, replace `create-notice-api`:

```lisp
(defun create-notice-api (env)
  "Post the notice in ENV's JSON body as whoever is signed in, and answer with it, as a JSON object."
  (with-json-errors
    (let ((account (require-account env)))
      (if (search "application/json" (or (getf env :content-type) ""))
          (json-response 201 (notice-json (publish-notice account (body-param env "title") (body-param env "body"))))
          (json-error 400 "Send the notice as a JSON object.")))))
```

Every request runs in its own thread, so `*listeners*` is shared state, and every change to it happens while its lock is held, as in Exercise 2.9.4.  `broadcast` holds the lock only long enough to copy the list, and sends the messages after it lets go, because sending can be slow, and every browser that connects or disconnects in the meantime would be kept waiting for the lock.  A browser can close its connection between the copy and the send, so each send is wrapped in `ignore-errors`, and one browser that has gone away can't stop the others from hearing about the notice.  In `live-script`, Parenscript turns `*web-socket` into `WebSocket` and `*json*` into `JSON`, and the script puts each new notice on the page with `textContent`, never with HTML, so even a notice from Mallory reaches the page as text, as Spinneret's did in Stage 3.

To try the WebSocket from the REPL, load websocket-driver's client too, and watch the board as a browser would.

##### In the REPL

```lisp
(ql:quickload '("boondock" "websocket-driver-client") :silent t)

(in-package #:boondock)

(start)

(defvar *heard* '())

(defun hear (message)
  "Keep MESSAGE, which arrived over the WebSocket."
  (push message *heard*))

(defvar *client* (wsd:make-client "ws://localhost:5000/live"))

(wsd:on :message *client* 'hear)

(wsd:start-connection *client*)

(sleep 0.5)

(length *listeners*)
```

##### What You Should See

```lisp
* (ql:quickload '("boondock" "websocket-driver-client") :silent t)
("boondock" "websocket-driver-client")

* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (start)
"http://localhost:5000/"

* (defvar *heard* '())
*HEARD*

* (defun hear (message)
    "Keep MESSAGE, which arrived over the WebSocket."
    (push message *heard*))
HEAR

* (defvar *client* (wsd:make-client "ws://localhost:5000/live"))
*CLIENT*

* (wsd:on :message *client* 'hear)
#(#S(EVENT-EMITTER::LISTENER :FUNCTION HEAR :ONCE NIL))

* (wsd:start-connection *client*)
#<WEBSOCKET-DRIVER.WS.CLIENT:CLIENT {1206475983}>

* (sleep 0.5)
NIL

* (length *listeners*)
1
```

The client is connected, so the board has one listener.  Post a notice as Maureen, and the client hears about it at once, as JSON; then close the connection, and the board has no listeners left.

##### In the REPL

```lisp
(pomo:with-connection *database-spec*
  (notice-id (publish-notice (authenticate "Maureen" "Tertius-1882")
                             "Dance on Saturday" "At the grange hall, after the harvest.")))

(sleep 0.5)

*heard*

(wsd:close-connection *client*)

(sleep 0.5)

(length *listeners*)
```

##### What You Should See

```lisp
* (pomo:with-connection *database-spec*
    (notice-id (publish-notice (authenticate "Maureen" "Tertius-1882")
                               "Dance on Saturday" "At the grange hall, after the harvest.")))
3

* (sleep 0.5)
NIL

* *heard*
("{\"id\":3,\"author\":\"Maureen\",\"title\":\"Dance on Saturday\",\"body\":\"At the grange hall, after the harvest.\",\"posted\":\"2026-12-30T22:29:55.315295Z\"}")

* (wsd:close-connection *client*)
T

* (sleep 0.5)
NIL

* (length *listeners*)
0
```

The script that `live-script` writes for the page is ordinary JavaScript.  You'll see a line in it that assigns `__PS_MV_REG`, Parenscript's way of returning Lisp's multiple values; it's harmless in a script like this one, and you can ignore it.

##### In the REPL

```lisp
(subseq (live-script) 0 120)

(asdf:test-system "boondock")

(stop)
```

##### What You Should See

```lisp
* (subseq (live-script) 0 120)
"(function () {
    var socket = new WebSocket((location.protocol === 'https:' ? 'wss://' : 'ws://') + location.host + '/"

* (asdf:test-system "boondock")

Running test suite BOONDOCK
 Running test HOME-PAGE .
 Running test NOTICE-BY-NUMBER ..
 Running test WRONG-METHOD ..
 Running test CSRF .
 Running test ACCOUNTS .........
 Running test POSTING-A-NOTICE ....
 Running test MISSING-TITLE ..
 Running test ESCAPING ..
 Running test API-ROUND-TRIP ...
 Running test API-ERRORS ....
 Did 30 checks.
    Pass: 30 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (stop)
NIL
```

Open the board in two browser windows, post a notice in one, and watch it appear at the top of the other, without a reload.

#### Stage 8: A Vue Front End Generated by Lisp

The script from Stage 7 can only add a card to the top of the page.  For a front end that can do more, the notice board uses Vue, which keeps the page in step with its data: you describe what the page looks like for any state of the data, and Vue redraws the parts that change whenever the data changes.  Vue usually describes a page with a *template*, a kind of HTML that Vue's compiler turns into JavaScript, but you can also write a component's *render function* directly, as calls to Vue's `h` function, which makes a *virtual DOM node* from a tag, its *props* and its children.  Vue's runtime-only build, which leaves out the compiler, is about a third smaller than the full build, and render functions are all it needs.

Writing calls to `h` by hand is tedious, but in Parenscript, you can write a macro that writes them for you, from the same kind of forms that Spinneret reads; then the front end, like the pages, comes from the Lisp image, and Tailwind finds its classes in your source along with all the others.  The page still has the list of notices that the server writes, so anyone without JavaScript still sees the board, and Vue replaces it with its own when the script runs.

Download Vue's runtime-only production build into the `static` folder.

##### On the Command Line

```
$ curl -s -o static/vue.js https://unpkg.com/vue@3.5.48/dist/vue.runtime.global.prod.js
```

<!-- TODO(verify): the workspace blocks unpkg.com, so this download wasn't run there; the file used for the transcripts below came from the same version's npm package, vue-3.5.48.tgz, dist/vue.runtime.global.prod.js. -->

##### In the File

In `boondock.asd`, add `front-end` to the files, after `live`; the dependencies stay the same:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack"
               "lack" "lack-request" "lack-middleware-backtrace" "lack-middleware-static"
               "lack-middleware-session" "lack-middleware-csrf"
               "cl-ppcre" "trivia" "bordeaux-threads" "local-time" "spinneret"
               "postmodern" "cl-postgres+local-time" "com.inuoe.jzon" "babel" "ironclad"
               "websocket-driver-server" "parenscript")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")
                             (:file "router")
                             (:file "db")
                             (:file "accounts")
                             (:file "pages")
                             (:file "api")
                             (:file "live")
                             (:file "front-end"))))
  :in-order-to ((test-op (test-op "boondock/tests"))))
```

Create `src/front-end.lisp`:

```lisp
(in-package #:boondock)

(ps:defpsmacro vnode (form)
  "Turn FORM, an element written the way Spinneret writes HTML, into a call to Vue's h function, which makes a virtual DOM node.  A list that starts with a keyword is an element, whose keyword arguments are its props and whose other arguments are its children; anything else is left as it is."
  (if (and (consp form) (keywordp (first form)))
      (let ((tag (string-downcase (first form)))
            (props '())
            (children (rest form)))
        (loop while (and children (keywordp (first children)))
              do (push (intern (symbol-name (pop children)) '#:boondock) props)
                 (push (pop children) props))
        `(ps:chain *vue (h ,tag
                           (ps:create ,@(reverse props))
                           (list ,@(mapcar (lambda (child) `(vnode ,child)) children)))))
      form))

(defun front-end-js ()
  "Return the JavaScript for the board's Vue front end: a form for a new notice, and the list of notices, which reads the JSON API and stays up to date over a WebSocket."
  (ps:ps
    (ps:var board (ps:chain document (get-element-by-id "board")))
    (ps:var signed-in (= (ps:@ board dataset signed-in) "yes"))
    (ps:var notices (ps:chain *vue (ref (list))))
    (ps:var title (ps:chain *vue (ref "")))
    (ps:var body (ps:chain *vue (ref "")))
    (ps:var problem (ps:chain *vue (ref "")))

    (defun load-notices ()
      (ps:chain (fetch "/api/notices")
                (then (lambda (response) (ps:chain response (json))))
                (then (lambda (data) (setf (ps:@ notices value) data)))))

    (defun listen-for-notices ()
      (let ((socket (ps:new (*web-socket (+ (if (= (ps:@ location protocol) "https:") "wss://" "ws://")
                                            (ps:@ location host)
                                            "/live")))))
        (setf (ps:@ socket onmessage)
              (lambda (event)
                (ps:chain (ps:@ notices value) (unshift (ps:chain *json* (parse (ps:@ event data)))))))))

    (defun send-notice (event)
      (ps:chain event (prevent-default))
      (ps:chain (fetch "/api/notices"
                       (ps:create method "POST"
                                  headers (ps:create "Content-Type" "application/json")
                                  body (ps:chain *json* (stringify (ps:create "title" (ps:@ title value)
                                                                              "body" (ps:@ body value)
                                                                              "_csrf_token" (ps:@ board dataset csrf-token))))))
                (then (lambda (response)
                        (if (ps:@ response ok)
                            (setf (ps:@ title value) ""
                                  (ps:@ body value) ""
                                  (ps:@ problem value) "")
                            (ps:chain response (json)
                                      (then (lambda (data)
                                              (setf (ps:@ problem value) (ps:@ data error))))))))))

    (defun notice-card (notice)
      (vnode (:article :key (ps:@ notice id) :class "mb-4 rounded-lg bg-white p-4 shadow"
                       (:h2 :class "text-xl font-semibold" (ps:@ notice title))
                       (:p :class "mt-2 whitespace-pre-line" (ps:@ notice body))
                       (:p :class "mt-2 text-sm text-slate-500"
                           (+ "Posted by " (ps:@ notice author) ", "
                              (ps:chain (ps:new (*date (ps:@ notice posted))) (to-locale-date-string)))))))

    (defun notice-form ()
      (vnode (:form :class "mb-8 space-y-2 rounded-lg bg-white p-4 shadow" :on-submit send-notice
                    (when (ps:@ problem value)
                      (vnode (:p :class "rounded bg-rose-100 p-3 text-rose-800" (ps:@ problem value))))
                    (:input :class "w-full rounded border p-2" :placeholder "Title"
                            :value (ps:@ title value)
                            :on-input (lambda (event) (setf (ps:@ title value) (ps:@ event target value))))
                    (:textarea :class "w-full rounded border p-2" :placeholder "What's happening in Boondock?"
                               :value (ps:@ body value)
                               :on-input (lambda (event) (setf (ps:@ body value) (ps:@ event target value))))
                    (:button :type "submit" :class "rounded bg-teal-700 px-4 py-2 text-white" "Post"))))

    (defun render ()
      (vnode (:div (if signed-in
                       (notice-form)
                       (vnode (:p :class "mb-8" "Sign in to post a notice.")))
                   (ps:chain (ps:@ notices value) (map notice-card)))))

    (load-notices)
    (listen-for-notices)
    (ps:chain *vue (create-app (ps:create render render)) (mount board))))

(defun build-front-end ()
  "Write the board's Vue front end to app.js, and build its stylesheet, in the static folder."
  (with-open-file (out (merge-pathnames "app.js" (static-root))
                       :direction :output :if-exists :supersede)
    (write-string (front-end-js) out))
  (build-css))
```

In `src/live.lisp`, delete `live-script`, which Vue replaces.  In `src/pages.lisp`, replace `board-page`, which now gives Vue a place to start, with the CSRF token and whether someone is signed in in its `data-` attributes, and loads Vue and the front end:

```lisp
(defun board-page (env &optional problem)
  "Return the board's main page for ENV's request, with a PROBLEM with the last notice if there was one, the form for a new notice if someone is signed in, and the newest notices."
  (let ((account (current-account env)))
    (with-page (env)
      (problem-box problem)
      (:div :id "board" :data-csrf-token (csrf-token env) :data-signed-in (if account "yes" "no")
            (if account
                (notice-form env)
                (:p :class "mb-8" "Sign in to post a notice."))
            (dolist (notice (recent-notices))
              (notice-card notice)))
      (:script :src "/static/vue.js")
      (:script :src "/static/app.js"))))
```

In `tests/tests.lisp`, add a test before `run-tests`:

```lisp
(test front-end
  (let ((js (boondock::front-end-js)))
    (is (search "Vue.createApp" js))
    (is (search "Vue.h('article'" js))
    (is (search "onSubmit" js))))
```

`vnode` is a Parenscript macro, defined with `ps:defpsmacro`, so it's expanded while Parenscript compiles your code to JavaScript, not by Lisp, and it builds its expansion with the same tools as any macro from Chapter 1.11.  It turns each prop's keyword into an ordinary symbol, because Parenscript writes a keyword as a string as it is, while it writes a symbol like `on-submit` as `onSubmit`, the name Vue expects for the handler of a `submit` event.  The front end itself is a handful of Parenscript functions: `load-notices` reads the JSON API from Stage 5, `listen-for-notices` puts each notice from the WebSocket of Stage 7 at the start of the list, `send-notice` posts a new notice to the API, with the CSRF token from the page, and `render` draws the form and the list from the current state.  Vue's `ref` makes each piece of state *reactive*, so Vue knows to call `render` again whenever one of them changes.

##### In the REPL

```lisp
(ql:quickload "boondock" :silent t)

(in-package #:boondock)

(ps:ps (vnode (:p :class "mb-8" "Sign in to post a notice.")))

(ps:ps (vnode (:button :type "submit" :on-click send-notice "Post")))
```

##### What You Should See

```lisp
* (ql:quickload "boondock" :silent t)
("boondock")

* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (ps:ps (vnode (:p :class "mb-8" "Sign in to post a notice.")))
"Vue.h('p', { 'class' : 'mb-8' }, ['Sign in to post a notice.']);"

* (ps:ps (vnode (:button :type "submit" :on-click send-notice "Post")))
"Vue.h('button', { type : 'submit', onClick : sendNotice }, ['Post']);"
```

`build-front-end` writes the whole front end to `static/app.js`, then builds the stylesheet, so that Tailwind finds the classes in `front-end.lisp` as well.

##### In the REPL

```lisp
(build-front-end)

(start)
```

##### What You Should See

```lisp
* (build-front-end)
≈ tailwindcss v4.3.5

Done in 39ms
#P"/home/you/quicklisp/local-projects/boondock/static/app.css"

* (start)
"http://localhost:5000/"
```

##### On the Command Line

```
$ head -c 300 static/app.js
$ curl -s http://localhost:5000/ | grep -A1 'id=board'
```

##### What You Should See

```
$ head -c 300 static/app.js
var board = document.getElementById('board');
var signedIn = board.dataset.signedIn === 'yes';
var notices = Vue.ref([]);
var title = Vue.ref('');
var body = Vue.ref('');
var problem = Vue.ref('');
function loadNotices() {
    __PS_MV_REG = [];
    return fetch('/api/notices').then(function (respons

$ curl -s http://localhost:5000/ | grep -A1 'id=board'
   <div id=board
        data-csrf-token=41e0362c74046902f80766eb299f9497f1e7954e
```

Open the board in your browser: the cards now come from Vue, which writes each date in your browser's own format, while the server's page wrote it out in words.  Sign in, post a notice from the form, and watch Vue clear the form and put the new notice at the top, as soon as the WebSocket brings it back.

##### In the REPL

```lisp
(asdf:test-system "boondock")

(stop)
```

##### What You Should See

```lisp
* (asdf:test-system "boondock")

Running test suite BOONDOCK
 Running test HOME-PAGE .
 Running test NOTICE-BY-NUMBER ..
 Running test WRONG-METHOD ..
 Running test CSRF .
 Running test ACCOUNTS .........
 Running test POSTING-A-NOTICE ....
 Running test MISSING-TITLE ..
 Running test ESCAPING ..
 Running test API-ROUND-TRIP ...
 Running test API-ERRORS ....
 Running test FRONT-END ...
 Did 33 checks.
    Pass: 33 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (stop)
NIL
```

#### Stage 9: Deploying to the Cloud

Up to now, you've started the notice board from the REPL, with its settings written into its source.  On a server, it has to start as a program, with its settings, and above all its passwords, coming from its environment, under a process supervisor that starts it at boot and starts it again whenever it dies, behind a reverse proxy that serves it over HTTPS.  You'll build it as an executable with ASDF's `program-op`, which saves an image of SBCL with the notice board already loaded in it; if you did Exercise 1.23.11, you've done this before.

An executable can't load anything with Quicklisp once it's running, so `boondock.asd` now depends on the Hunchentoot handler for Clack directly, where up to now Clack loaded it when you asked for it.  The executable also loads a few shared libraries when it starts, such as OpenSSL, which Hunchentoot uses for its own TLS support; most Linux servers have them already, and if yours doesn't, the error message names the one it's missing.

##### In the File

Replace `boondock.asd`, whose new options tell ASDF to build a program called `boondock`, starting at `boondock:main`:

```lisp
(defsystem "boondock"
  :description "The Boondock Notice Board, a web application."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("clack" "clack-handler-hunchentoot"
               "lack" "lack-request" "lack-middleware-backtrace" "lack-middleware-static"
               "lack-middleware-session" "lack-middleware-csrf" "lack-middleware-accesslog"
               "cl-ppcre" "trivia" "bordeaux-threads" "local-time" "spinneret"
               "postmodern" "cl-postgres+local-time" "com.inuoe.jzon" "babel" "ironclad"
               "websocket-driver-server" "parenscript")
  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "app")
                             (:file "router")
                             (:file "db")
                             (:file "accounts")
                             (:file "pages")
                             (:file "api")
                             (:file "live")
                             (:file "front-end")
                             (:file "main"))))
  :build-operation "program-op"
  :build-pathname "boondock"
  :entry-point "boondock:main"
  :in-order-to ((test-op (test-op "boondock/tests"))))

(defsystem "boondock/tests"
  :description "Tests for the Boondock Notice Board, run without a server."
  :author "Your Name <you@example.org>"
  :license "MIT"
  :depends-on ("boondock" "fiveam" "lack-test")
  :components ((:module "tests"
                :components ((:file "tests"))))
  :perform (test-op (operation component)
             (uiop:symbol-call :boondock/tests :run-tests)))
```

In `src/package.lisp`, export `main`:

```lisp
(defpackage #:boondock
  (:use #:cl)
  (:local-nicknames (#:pomo #:postmodern)
                    (#:jzon #:com.inuoe.jzon)
                    (#:wsd #:websocket-driver))
  (:export #:start
           #:stop
           #:main)
  (:documentation "The Boondock Notice Board, a web application."))
```

In `src/app.lisp`, replace `static-root`, so that the program can find the `static` folder wherever you put it:

```lisp
(defvar *static-root* nil
  "The folder that the notice board serves its static files from, or NIL for the static folder of its source.")

(defun static-root ()
  "Return the folder that the notice board serves its static files from."
  (or *static-root*
      (asdf:system-relative-pathname "boondock" "static/")))
```

Create `src/main.lisp`:

```lisp
(in-package #:boondock)

(defun setting (name default)
  "Return the environment variable NAME, or DEFAULT if it isn't set."
  (or (uiop:getenv name) default))

(defun configure ()
  "Set the notice board up from its environment, so that nothing secret is ever written in its source."
  (setf *database-spec* (list (setting "BOONDOCK_DATABASE" "boondock")
                              (setting "BOONDOCK_DATABASE_USER" "boondock")
                              (setting "BOONDOCK_DATABASE_PASSWORD" "")
                              (setting "BOONDOCK_DATABASE_HOST" "localhost")
                              :pooled-p t)
        *secure-cookies* (string= (setting "BOONDOCK_SECURE_COOKIES" "yes") "yes")
        *static-root* (uiop:ensure-directory-pathname
                       (setting "BOONDOCK_STATIC" (uiop:merge-pathnames* "static/" (uiop:getcwd))))))

(defun shut-down ()
  "Close the database connections in the pool, and say so, as the program exits."
  (pomo:clear-connection-pool)
  (format t "~&The notice board has stopped.~%")
  (finish-output))

(defun health (env)
  "Answer a health check: ok, if the database answers too."
  (declare (ignore env))
  (if (eql 1 (pomo:query "select 1" :single))
      (text-response 200 (format nil "ok~%"))
      (text-response 503 (format nil "The database isn't answering.~%"))))

(add-route :get "/health" 'health)

(defun main ()
  "Run the notice board as a program: set it up from the environment, bring the database up to date, and serve on 127.0.0.1, for the reverse proxy in front of it, until asked to stop."
  (configure)
  (let ((port (parse-integer (setting "BOONDOCK_PORT" "5000")))
        (applied (migrate)))
    (format t "~&Applied migrations: ~:[none~;~:*~{~d~^, ~}~].~%" applied)
    (format t "Serving the notice board on 127.0.0.1:~d.~%" port)
    (finish-output)
    #+sbcl (push 'shut-down sb-ext:*exit-hooks*)
    (clack:clackup (lack:builder :accesslog (make-app))
                   :server :hunchentoot :address "127.0.0.1" :port port
                   :use-thread nil :debug nil :silent t)))
```

`main` reads every setting with `setting`, which looks in the environment, so nothing secret ever goes into your source.  Cookies are `Secure` unless you say otherwise, and the static folder is the one in the folder you start the program from, unless you say otherwise.  The server listens on `127.0.0.1` only, so nothing on the Internet can reach it except through the reverse proxy, which is where the TLS is, and it runs with `:use-thread nil`, so `clackup` keeps the program's main thread until the program is asked to stop.  `main` also wraps the application in Lack's access log, which writes a line for each request to standard output, where systemd keeps it.

When systemd stops the notice board, it sends it the signal `SIGTERM`, and SBCL handles that by exiting, which runs every function in `sb-ext:*exit-hooks*` first, so `shut-down` closes the connections in the pool on the way out.  That's the one implementation-specific piece of the notice board, marked with `#+sbcl`; other implementations have hooks of their own.  `health` gives the reverse proxy, or anything that watches the server, a page to check, which only answers `ok` when the database answers too.

Build the executable, with the front end, and copy it and the `static` folder into a folder of their own; that's what you'll put on your server.

##### On the Command Line

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "boondock" :silent t)' --eval '(boondock::build-front-end)' --eval '(asdf:make "boondock")'
$ mkdir -p ~/release && cp boondock ~/release/ && cp -r static ~/release/
```

##### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "boondock" :silent t)' --eval '(boondock::build-front-end)' --eval '(asdf:make "boondock")'
≈ tailwindcss v4.3.5

Done in 38ms

$ mkdir -p ~/release && cp boondock ~/release/ && cp -r static ~/release/
```

Try the program on your own computer first, with its settings in the environment, and without `Secure` cookies, since there's no HTTPS yet.  Start it in one terminal, check it from a second one, with `curl`, and then stop it from the second terminal with `kill`, which sends `SIGTERM`, just as systemd will.

##### On the Command Line

In the first terminal:

```
$ cd ~/release
$ BOONDOCK_DATABASE_USER=you BOONDOCK_DATABASE_PASSWORD=secret BOONDOCK_SECURE_COOKIES=no ./boondock
```

In the second terminal:

```
$ curl -i http://localhost:5000/health
$ curl -I http://localhost:5000/
$ pkill -TERM -x boondock
```

##### What You Should See

In the second terminal:

```
$ curl -i http://localhost:5000/health
HTTP/1.1 200 OK
Date: Wed, 30 Dec 2026 22:30:29 GMT
Server: Hunchentoot 1.3.1
Transfer-Encoding: chunked
X-Response-Time: 0.4ms
Content-Type: text/plain; charset=utf-8

ok

$ curl -I http://localhost:5000/
HTTP/1.1 200 OK
Date: Wed, 30 Dec 2026 22:30:29 GMT
Server: Hunchentoot 1.3.1
Transfer-Encoding: chunked
X-Response-Time: 26.3ms
Content-Type: text/html; charset=utf-8
Set-Cookie: boondock.session=b019ab0cb980bed041c346bd92b0448adaae2303; path=/; expires=Wed, 13 Jan 2027 22:30:29 GMT; HttpOnly; SameSite=Lax


$ pkill -TERM -x boondock
```

And in the first:

```
Applied migrations: none.
Serving the notice board on 127.0.0.1:5000.
127.0.0.1 - [30/Dec/2026:22:30:29 +00:00] "GET /health HTTP/1.1" 200 3 "-" "curl/8.5.0"
127.0.0.1 - [30/Dec/2026:22:30:29 +00:00] "HEAD / HTTP/1.1" 200 1891 "-" "curl/8.5.0"
The notice board has stopped.
```

The health check didn't make a session, but the board's page did, for the CSRF token that it gives the front end, and since you turned `Secure` cookies off, the cookie has no `Secure` flag yet.  The program said which migrations it applied, which were none, since you applied them all from the REPL, and it closed its connections and said so when `SIGTERM` arrived.

Now set up your server.  On the server, install PostgreSQL, and make a role and a database for the notice board, with a password of its own; install Caddy, following [its own instructions for your system](https://caddyserver.com/docs/install); make a user called `boondock` to run the program, since it needs no privileges of its own; and copy the release folder to `/opt/boondock`.  Then point your domain name at the server, and write three configuration files.  Put the notice board's settings in `/etc/boondock.env`, readable only by root, since it holds the database password:

```
BOONDOCK_DATABASE=boondock
BOONDOCK_DATABASE_USER=boondock
BOONDOCK_DATABASE_PASSWORD=choose-a-long-random-password
BOONDOCK_PORT=5000
```

Describe the service to systemd in `/etc/systemd/system/boondock.service`.  `Restart=always` is what brings it back when it dies, and `WantedBy=multi-user.target` is what starts it at boot:

```
[Unit]
Description=Boondock Notice Board
After=network.target postgresql.service

[Service]
User=boondock
WorkingDirectory=/opt/boondock
EnvironmentFile=/etc/boondock.env
ExecStart=/opt/boondock/boondock
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
```

And tell Caddy, in `/etc/caddy/Caddyfile`, to serve your domain from the notice board.  That's the whole file, because Caddy gets a certificate for your domain from Let's Encrypt, renews it, and redirects every request over HTTP to HTTPS, on its own, and passes WebSocket connections through without being told to:

```
boondock.example.org {
	reverse_proxy 127.0.0.1:5000
}
```

<!-- TODO(verify): Stage 9 needs a real server.  The steps on the server, the systemd service, the Caddyfile for a real domain with a certificate from Let's Encrypt, and the restart after a crash and after a reboot below weren't run in the workspace, which has neither systemd nor a public address; verify them on a server before the chapter is published.  The executable, SIGTERM, the local Caddyfile, the backup and the restore were run there. -->

Then start both, and check the notice board from your own computer, over HTTPS.

##### On the Command Line

On the server:

```
$ sudo systemctl daemon-reload
$ sudo systemctl enable --now boondock
$ sudo systemctl reload caddy
```

On your own computer:

```
$ curl https://boondock.example.org/health
```

You can try the same arrangement on your own computer first, with Caddy's own certificate authority standing in for Let's Encrypt, since Let's Encrypt can't give a certificate for `localhost`.  Start the notice board as before, and in a second terminal, write this Caddyfile in `~/release`, start Caddy with it, and in a third terminal, check the board over HTTPS, with `-k`, since `curl` doesn't trust Caddy's own certificate authority:

```
localhost:8443 {
	tls internal
	reverse_proxy 127.0.0.1:5000
}
```

##### On the Command Line

```
$ caddy run --config Caddyfile --adapter caddyfile
$ curl -k https://localhost:8443/health
$ curl -sk -I https://localhost:8443/ | grep -i '^server'
```

##### What You Should See

```
$ curl -k https://localhost:8443/health
ok

$ curl -sk -I https://localhost:8443/ | grep -i '^server'
server: Caddy
server: Hunchentoot 1.3.1
```

Both servers added their name to the response: Caddy, which answered the browser over HTTPS, and Hunchentoot, which answered Caddy over plain HTTP, on a connection that never left the computer.

Last, prove the requirements.  Kill the program on your server as a crash would, with `sudo pkill -KILL -x boondock`, and within two seconds, `sudo systemctl status boondock` shows a new process, and the board is back, with every notice still on it.  Reboot the server, and the board comes back once the server has.  And back up the database, then restore the backup into a new database, to prove that it holds everything; a backup you've never restored is only a hope.

##### On the Command Line

```
$ pg_dump --format=custom -h localhost -U you boondock > boondock.dump
$ createdb -U postgres --owner you boondock_restored
$ pg_restore -h localhost -U you -d boondock_restored boondock.dump
$ psql -h localhost -U you -c 'select id, title from notices' boondock_restored
```

##### What You Should See

```
$ pg_dump --format=custom -h localhost -U you boondock > boondock.dump

$ createdb -U postgres --owner you boondock_restored

$ pg_restore -h localhost -U you -d boondock_restored boondock.dump

$ psql -h localhost -U you -c 'select id, title from notices' boondock_restored
 id |       title       
----+-------------------
  1 | Lost cat
  2 | Ship for hire
  3 | Dance on Saturday
(3 rows)
```

Each of these commands asks for the password of your `you` role, unless you keep it in a `~/.pgpass` file.  On your server, run `pg_dump` from a timer every night, as the `boondock` role, and copy each backup somewhere other than the server it came from.

<ul class="pager">
  <li class="previous"><a href="/book/3-01-01-serving-real-traffic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-01-03-boondock-notice-board/">Next &raquo;</a><li>
</ul>
