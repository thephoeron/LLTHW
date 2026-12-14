<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Regex Dispatchers: Pattern Matching on URLs</li>
</ol>

## Exercise 1.14.7

# Regex Dispatchers: Pattern Matching on URLs

A *regular expression*, or *regex*, is a pattern that a piece of text either matches or doesn't.  You may have used regexes in another language already; if not, you only need a few pieces of the pattern language for now.  Most characters in a pattern match themselves, so `/member/` matches those eight characters.  `[a-z-]` matches any one lower-case letter or a hyphen, and a `+` after it means "one or more of those".  `^` matches the start of the text, and `$` matches the end, so a pattern between them must match the whole text, not just part of it.

Put together, `^/member/[a-z-]+$` matches a path that is `/member/` followed by one or more lower-case letters and hyphens, and nothing else.  Hunchentoot uses the CL-PPCRE library for regexes, and loads it for you.  `create-regex-dispatcher` works like `create-prefix-dispatcher`, but answers the requests whose path matches a regex.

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

`cl-ppcre:scan` tries a regex on a string.  When it matches, the first two of its four values say where the match starts and ends, positions `0` and `21`, which here is the whole string; you'll learn what the other two values are for in Chapter 2.2.  When it doesn't match, it returns `NIL`.  `Mary-Sperling` fails because `[a-z-]` allows only lower-case letters, and `/member/` alone fails because `+` needs at least one character after the slash.

The dispatcher uses the same test on every request's path.  `member-page` then takes the rest of the path after `/member/`, the part people call a *slug*, with `subseq`, which you met in Exercise 1.3.6, turns its hyphens into spaces with `substitute`, and capitalizes each word with `string-capitalize`.  `/member/lazarus/long` doesn't match, because a slash isn't in `[a-z-]`, so unlike the prefix dispatcher, this one can't be fooled by extra parts on the end of a path.

That's all the regex you need for this chapter.  Regular expressions can do much more: match any character, repeat a pattern a fixed number of times, choose between alternatives, and pick out the parts of a match for you so you don't need `subseq`.  Chapter 2.2 covers them, and CL-PPCRE, properly.

### Your Own Web App

Choose a URL pattern for the individual pages of your own site, and write a regex dispatcher for it.  Test your regex with `cl-ppcre:scan` at the REPL first, on paths it should match and paths it shouldn't.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-06-dispatchers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-08-static-files/">Next &raquo;</a><li>
</ul>
