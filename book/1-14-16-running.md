<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Running Your Web Application</li>
</ol>

## Exercise 1.14.16

# Running Your Web Application

The last piece is the server: a dispatch table that connects each path to its page, and two functions, `start` and `stop`, to run it.  This time, all the dispatchers are made at once and the dispatch table is set to exactly that list, instead of pushing them onto whatever was there before, so the site always has the same table however often you start it.

### In the File

Add `(:file "server")` to the end of the `:components` list in `howard-records.asd`:

```lisp
  :components ((:file "package")
               (:file "records")
               (:file "pages")
               (:file "server")))
```

Create `server.lisp`:

```lisp
(in-package :howard-records)

(defvar *acceptor* nil)

(defun serve-home ()
  (home-page))

(defun serve-style ()
  (setf (hunchentoot:content-type*) "text/css")
  (style-sheet))

(defun serve-member ()
  (let ((slug (subseq (hunchentoot:script-name*) (length "/member/"))))
    (or (member-page slug)
        (progn
          (setf (hunchentoot:return-code*) hunchentoot:+http-not-found+)
          (with-page (:title "Not Found")
            (:h1 "No Such Member"))))))

(defun start (&key (port 4242))
  (stop)
  (setf hunchentoot:*dispatch-table*
        (list (hunchentoot:create-regex-dispatcher "^/$" 'serve-home)
              (hunchentoot:create-regex-dispatcher "^/style\\.css$" 'serve-style)
              (hunchentoot:create-regex-dispatcher "^/member/[a-z-]+$" 'serve-member)
              (hunchentoot:create-folder-dispatcher-and-handler
               "/static/"
               (asdf:system-relative-pathname "howard-records" "static/"))))
  (setf *acceptor* (make-instance 'hunchentoot:easy-acceptor :port port))
  (hunchentoot:start *acceptor*))

(defun stop ()
  (when *acceptor*
    (hunchentoot:stop *acceptor*)
    (setf *acceptor* nil)))
```

Then make a `static` folder inside `howard-records`, and copy `founding.txt` into it from the `howard/static/` folder you made in Exercise 1.14.8.

### In the REPL

```lisp
(ql:quickload "howard-records" :silent t)

(howard-records:start)
```

### On the Command Line

Open `http://localhost:4242/` in your browser, and follow the links to each member's page.  Your pages are styled by your LASS style sheet, and the footer counts the years since 1875 by itself.  From a terminal:

```
$ curl http://localhost:4242/
<!DOCTYPE html>
<html lang=en>
 <head>
  <meta charset=utf-8>
  <title>Members | The Howard Families</title>
  <link rel=stylesheet href="/style.css">
 </head>
 <body>
  <header>
   <a href="/">The Howard Families</a>
  </header>
  <main>
   <h1>Members</h1>
   <ul>
    <li><a href="/member/lazarus-long">Lazarus Long</a>
    <li><a href="/member/mary-sperling">Mary Sperling</a>
    <li><a href="/member/zaccur-barstow">Zaccur Barstow</a>
   </ul>
  </main>
  <footer>
   <span id=founded>The Howard Foundation, founded 1875.</span>
  </footer>
  <script>document.getElementById('founded').textContent = 'The Howard Foundation, founded ' + ((new Date()).getFullYear() - 1875) + ' years ago.';</script>
 </body>
</html>
$ curl -i http://localhost:4242/member/ira-howard
HTTP/1.1 404 Not Found
Content-Length: 538
Date: Fri, 11 Dec 2026 12:23:04 GMT
Server: Hunchentoot 1.3.1
Content-Type: text/html; charset=utf-8

<!DOCTYPE html>
<html lang=en>
 <head>
  <meta charset=utf-8>
  <title>Not Found | The Howard Families</title>
  <link rel=stylesheet href="/style.css">
 </head>
 <body>
  <header>
   <a href="/">The Howard Families</a>
  </header>
  <main>
   <h1>No Such Member</h1>
  </main>
  <footer>
   <span id=founded>The Howard Foundation, founded 1875.</span>
  </footer>
  <script>document.getElementById('founded').textContent = 'The Howard Foundation, founded ' + ((new Date()).getFullYear() - 1875) + ' years ago.';</script>
 </body>
</html>
$ curl http://localhost:4242/static/founding.txt
The Howard Foundation was established in 1875 by the will of Ira Howard.
```

Then, back in the REPL:

```lisp
(howard-records:start :port 8080)

(howard-records:stop)

(howard-records:stop)
```

### What You Should See

```lisp
* (ql:quickload "howard-records" :silent t)
("howard-records")

* (howard-records:start)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 4242)>

* (howard-records:start :port 8080)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 8080)>

* (howard-records:stop)
NIL

* (howard-records:stop)
NIL
```

Each dispatcher in `start` uses a regex with `^` and `$`, so each answers exactly one kind of path.  In `^/style\\.css$`, the backslash makes the `.` match only a dot, since in a regex a plain `.` matches any character; the backslash is doubled because a single backslash inside a Lisp string escapes the character after it.  `serve-member` uses the `NIL` from `member-page` to tell a missing member from a real one, and answers the missing one with a proper `404 Not Found` status and a page in your site's own style, rather than Hunchentoot's.

`start` calls `stop` first, so starting the site again, here on port 8080, replaces the server that was running instead of leaving it running with nothing pointing to it.  `stop` checks `*acceptor*` before stopping it, so stopping twice is harmless.  These two checks guard against a real mistake: without them, a second `start` would lose track of the first server, and you couldn't stop it without quitting Lisp.

### On the Command Line, Again

You don't have to start your site from a REPL you're working in.  This command starts a fresh SBCL, loads your system, starts the server, and leaves you at a REPL where Hunchentoot logs each request; with another Lisp, use the same forms with its own option for evaluating them:

```
$ sbcl --eval '(ql:quickload "howard-records" :silent t)' --eval '(howard-records:start)'
```

To keep your site running on its own, after you close the terminal, you'll turn it into a standalone program that runs as a *daemon*, a background service, in Chapter 1.16.

### Your Own Web App

Add a server to your own site with its own `start` and `stop`, start it, and visit every page in your browser.  Then show it to someone.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-15-web-application/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-17-nginx/">Next &raquo;</a><li>
</ul>
