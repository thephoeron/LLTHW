<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-22-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Regex Dispatchers: Pattern Matching on URLs</li>
</ol>

## Exercise 1.22.7

# Regex Dispatchers: Pattern Matching on URLs

A prefix is a blunt way to describe a path.  With a regular expression, from Chapter 1.21, you can say exactly what the whole path has to look like.  `^/member/[a-z-]+$` matches `/member/`, followed by one or more lower-case letters or hyphens, and nothing else.

Hunchentoot uses `cl-ppcre`, too, and loads it for you.  `create-regex-dispatcher` works like `create-prefix-dispatcher`, but answers the requests whose path matches a regex.

### In the REPL

```lisp
(ql:quickload "hunchentoot" :silent t)

(defparameter *acceptor*
  (make-instance 'hunchentoot:easy-acceptor :port 4242))

(hunchentoot:start *acceptor*)

(cl-ppcre:scan "^/member/[a-z-]+$" "/member/mary-sperling")

(cl-ppcre:scan "^/member/[a-z-]+$" "/member/Mary-Sperling")

(cl-ppcre:scan "^/member/[a-z-]+$" "/member/")

(defun member-page ()
  (setf (hunchentoot:content-type*) "text/plain")
  (let ((slug (subseq (hunchentoot:script-name*) (length "/member/"))))
    (format nil "The record of ~a."
            (string-capitalize (substitute #\Space #\- slug)))))

(push (hunchentoot:create-regex-dispatcher "^/member/[a-z-]+$" 'member-page)
      hunchentoot:*dispatch-table*)
```

### On the Command Line

```
$ curl http://localhost:4242/member/lazarus-long
The record of Lazarus Long.
$ curl http://localhost:4242/member/zaccur-barstow
The record of Zaccur Barstow.
$ curl http://localhost:4242/member/Lazarus
<html><head><title>404 Not Found</title></head><body><h1>Not Found</h1>The requested URL /member/Lazarus was not found on this server.<p><hr><address><a href='http://weitz.de/hunchentoot/'>Hunchentoot 1.3.1</a> <a href='http://www.sbcl.org/'>(SBCL 2.6.11)</a> at 127.0.0.1:4242</address></p></body></html>
$ curl http://localhost:4242/member/lazarus/long
<html><head><title>404 Not Found</title></head><body><h1>Not Found</h1>The requested URL /member/lazarus/long was not found on this server.<p><hr><address><a href='http://weitz.de/hunchentoot/'>Hunchentoot 1.3.1</a> <a href='http://www.sbcl.org/'>(SBCL 2.6.11)</a> at 127.0.0.1:4242</address></p></body></html>
```

Then stop the server:

```lisp
(hunchentoot:stop *acceptor*)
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

* (cl-ppcre:scan "^/member/[a-z-]+$" "/member/mary-sperling")
0
21
#()
#()

* (cl-ppcre:scan "^/member/[a-z-]+$" "/member/Mary-Sperling")
NIL

* (cl-ppcre:scan "^/member/[a-z-]+$" "/member/")
NIL

* (defun member-page ()
    (setf (hunchentoot:content-type*) "text/plain")
    (let ((slug (subseq (hunchentoot:script-name*) (length "/member/"))))
      (format nil "The record of ~a."
              (string-capitalize (substitute #\Space #\- slug)))))
MEMBER-PAGE

* (push (hunchentoot:create-regex-dispatcher "^/member/[a-z-]+$" 'member-page)
        hunchentoot:*dispatch-table*)
(#<FUNCTION (LAMBDA (HUNCHENTOOT:REQUEST)
              :IN
              HUNCHENTOOT:CREATE-REGEX-DISPATCHER) {1201C4F7DB}>
 HUNCHENTOOT:DISPATCH-EASY-HANDLERS)

* (hunchentoot:stop *acceptor*)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 4242)>
```

Trying the regex with `scan` first shows you what it lets through.  `Mary-Sperling` fails because `[a-z-]` allows only lower-case letters, and `/member/` alone fails because `+` needs at least one character after the slash.

The dispatcher uses the same test on every request's path.  `member-page` then takes the rest of the path after `/member/`, the part people call a *slug*, with `subseq`, which you met in Exercise 1.3.6, turns its hyphens into spaces with `substitute`, and capitalizes each word with `string-capitalize`.  `/member/lazarus/long` doesn't match, because a slash isn't in `[a-z-]`, so unlike the prefix dispatcher, this one can't be fooled by extra parts on the end of a path.

### Your Own Web App

Choose a URL pattern for the individual pages of your own site, and write a regex dispatcher for it.  Test your regex with `cl-ppcre:scan` at the REPL first, on paths it should match and paths it shouldn't.  If your page needs more than one part of the path, put each part in a register, and use `register-groups-bind`, from Exercise 1.21.6, in place of `subseq`.

<ul class="pager">
  <li class="previous"><a href="/book/1-22-06-dispatchers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-22-08-static-files/">Next &raquo;</a><li>
</ul>
