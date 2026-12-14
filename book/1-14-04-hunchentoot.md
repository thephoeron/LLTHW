<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Introducing Hunchentoot</li>
</ol>

## Exercise 1.14.4

# Introducing Hunchentoot

Hunchentoot is a web server written in Common Lisp, and a toolkit for building websites.  It does everything the last exercise skipped: it reads the whole request, keeps accepting connections, handles many clients at once, counts bytes correctly, and answers with a proper error page when it has nothing to give.

You run Hunchentoot by making an *acceptor*, an object that listens on a port and accepts connections, and starting it.  We'll use an `easy-acceptor`, the kind that knows how to find the handlers you'll define in the next exercises.

### In the REPL

```lisp
(ql:quickload "hunchentoot" :silent t)

(defparameter *acceptor*
  (make-instance 'hunchentoot:easy-acceptor :port 4242))

(hunchentoot:start *acceptor*)

(hunchentoot:started-p *acceptor*)

(hunchentoot:start *acceptor*)
```

### On the Command Line

Your REPL is free again as soon as the server starts.  Leave the server running, and ask it for two pages from a second terminal:

```
$ curl -i http://localhost:4242/no-such-page
HTTP/1.1 404 Not Found
Content-Length: 303
Date: Fri, 11 Dec 2026 12:10:45 GMT
Server: Hunchentoot 1.3.1
Content-Type: text/html; charset=iso-8859-1

<html><head><title>404 Not Found</title></head><body><h1>Not Found</h1>The requested URL /no-such-page was not found on this server.<p><hr><address><a href='http://weitz.de/hunchentoot/'>Hunchentoot 1.3.1</a> <a href='http://www.sbcl.org/'>(SBCL 2.6.11)</a> at 127.0.0.1:4242</address></p></body></html>

$ curl http://localhost:4242/
<html><head><title>404 Not Found</title></head><body><h1>Not Found</h1>The requested URL / was not found on this server.<p><hr><address><a href='http://weitz.de/hunchentoot/'>Hunchentoot 1.3.1</a> <a href='http://www.sbcl.org/'>(SBCL 2.6.11)</a> at 127.0.0.1:4242</address></p></body></html>
```

Then stop the server, back in the REPL:

```lisp
(hunchentoot:stop *acceptor*)

(hunchentoot:started-p *acceptor*)
```

### What You Should See

```lisp
* (ql:quickload "hunchentoot" :silent t)
("hunchentoot")

* (defparameter *acceptor*
    (make-instance 'hunchentoot:easy-acceptor :port 4242))
*ACCEPTOR*

* (hunchentoot:start *acceptor*)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 4242)>

* (hunchentoot:started-p *acceptor*)
T

* (hunchentoot:start *acceptor*)
;; Error (ERROR): acceptor #<EASY-ACCEPTOR (host *, port 4242)> is already listening

* (hunchentoot:stop *acceptor*)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 4242)>

* (hunchentoot:started-p *acceptor*)
NIL
```

While the server runs, Hunchentoot also writes a line to your REPL for each request, in the format most web servers use for their access logs:

```
127.0.0.1 - [2026-12-11 07:10:45] "GET /no-such-page HTTP/1.1" 404 303 "-" "curl/8.5.0"
```

`hunchentoot:start` returns at once, because Hunchentoot listens and serves in *threads* of its own: separate lines of execution that run alongside your REPL.  You'll learn about threads in Chapter 2.12.  For now, it's enough to know that the server keeps running while you go on typing at the REPL, and that this is how it can serve many clients at once.

You haven't told the server about any pages yet, so it answers every request with the status `404 Not Found` and a small error page.  That's still a complete, correct HTTP response, with the headers your server in Exercise 1.14.3 wrote by hand: notice the `Content-Length` and `Content-Type`.  Your dates, and the versions of Hunchentoot and your Lisp, will be different.

Starting an acceptor that's already running is an error, and so is starting a second acceptor on a port another one is using; only one program at a time can listen on a port.  `hunchentoot:stop` stops the server and returns the acceptor, which you can start again later.

### Your Own Web App

Start an acceptor for your own site, on a port of your choosing, and check with `curl` that it answers.  Keep the port in mind; your site will use it from now on.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-03-http/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-05-easy-handlers/">Next &raquo;</a><li>
</ul>
