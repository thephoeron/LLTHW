<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Serving Static Files</li>
</ol>

## Exercise 1.14.8

# Serving Static Files

Not every page needs a handler.  Images, downloads, and text that never changes are *static files*: the server reads them from disk and sends them as they are.  Hunchentoot's `create-folder-dispatcher-and-handler` makes a dispatcher that answers every path under a prefix by sending the file with the same name from a folder.  It's built on `create-prefix-dispatcher`, from Exercise 1.14.6, so the prefix rules you learned there apply here too.

### In the File

In your home folder, create a folder named `howard`, and inside it a folder named `static`.  In `howard/static/`, create a file named `founding.txt` containing this line:

```
The Howard Foundation was established in 1875 by the will of Ira Howard.
```

<!-- To be verified by the author (2026-12-11): the founding year and Ira Howard's will are from Methuselah's Children as Claude recalls it, and have not been checked against the book. -->

### In the REPL

```lisp
(ql:quickload "hunchentoot" :silent t)

(defparameter *acceptor*
  (make-instance 'hunchentoot:easy-acceptor :port 4242))

(hunchentoot:start *acceptor*)

(defparameter *static-folder*
  (merge-pathnames "howard/static/" (user-homedir-pathname)))

(push (hunchentoot:create-folder-dispatcher-and-handler "/static/" *static-folder*)
      hunchentoot:*dispatch-table*)

(hunchentoot:create-folder-dispatcher-and-handler
 "/static/" (merge-pathnames "howard/static" (user-homedir-pathname)))
```

### On the Command Line

The last request uses curl's `--path-as-is` option, which sends the `..` in its path to the server unchanged, instead of tidying it away first as curl, and every browser, normally does:

```
$ curl -i http://localhost:4242/static/founding.txt
HTTP/1.1 200 OK
Date: Fri, 11 Dec 2026 12:20:10 GMT
Server: Hunchentoot 1.3.1
Content-Length: 73
Accept-Ranges: bytes
Last-Modified: Fri, 11 Dec 2026 12:12:20 GMT
Content-Type: text/plain; charset=utf-8

The Howard Foundation was established in 1875 by the will of Ira Howard.

$ curl -i http://localhost:4242/static/missing.txt
HTTP/1.1 404 Not Found
Content-Length: 309
Date: Fri, 11 Dec 2026 12:20:10 GMT
Server: Hunchentoot 1.3.1
Content-Type: text/html; charset=iso-8859-1

<html><head><title>404 Not Found</title></head><body><h1>Not Found</h1>The requested URL /static/missing.txt was not found on this server.<p><hr><address><a href='http://weitz.de/hunchentoot/'>Hunchentoot 1.3.1</a> <a href='http://www.sbcl.org/'>(SBCL 2.6.11)</a> at 127.0.0.1:4242</address></p></body></html>

$ curl -i --path-as-is http://localhost:4242/static/../.bashrc
HTTP/1.1 403 Forbidden
Content-Length: 312
Date: Fri, 11 Dec 2026 12:20:10 GMT
Server: Hunchentoot 1.3.1
Content-Type: text/html; charset=iso-8859-1

<html><head><title>403 Forbidden</title></head><body><h1>Forbidden</h1>You don't have permission to access /static/../.bashrc on this server.<p><hr><address><a href='http://weitz.de/hunchentoot/'>Hunchentoot 1.3.1</a> <a href='http://www.sbcl.org/'>(SBCL 2.6.11)</a> at 127.0.0.1:4242</address></p></body></html>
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

* (defparameter *static-folder*
    (merge-pathnames "howard/static/" (user-homedir-pathname)))
*STATIC-FOLDER*

* (push (hunchentoot:create-folder-dispatcher-and-handler "/static/" *static-folder*)
        hunchentoot:*dispatch-table*)
(#<FUNCTION (LAMBDA (HUNCHENTOOT:REQUEST)
              :IN
              HUNCHENTOOT:CREATE-PREFIX-DISPATCHER) {1204DEE23B}>
 HUNCHENTOOT:DISPATCH-EASY-HANDLERS)

* (hunchentoot:create-folder-dispatcher-and-handler
   "/static/" (merge-pathnames "howard/static" (user-homedir-pathname)))
;; Error (ERROR): #P"/home/you/howard/static" is supposed to denote a directory.

* (hunchentoot:stop *acceptor*)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 4242)>
```

`*static-folder*` builds the folder's pathname with `merge-pathnames`, which fills in the parts of a pathname you leave out from a second pathname: here, `user-homedir-pathname` supplies your home folder, the way your Quicklisp configuration did in Exercise 1.1.8.  The pathname in the error message will show your own home folder.  The dispatcher's printed form shows that it really is a prefix dispatcher, made inside `CREATE-PREFIX-DISPATCHER`.  A request for `/static/founding.txt` is answered with the file `founding.txt` from the folder, and Hunchentoot works out the `Content-Type` from the file's extension, and adds a `Last-Modified` header from the file's date, so browsers know when they can reuse a copy they already have.  Your dates will be different.

The counterexamples matter.  A file that doesn't exist gets a 404.  The `..` request tries to climb out of the static folder to reach a file elsewhere in your home folder, and Hunchentoot refuses it with `403 Forbidden`.  Never serve a folder with a handler you wrote yourself unless it guards against this, or anyone could read any file your Lisp can.

The error is about the difference between a folder and a file.  A pathname's parts, which you took apart in Exercise 1.2.14, include a directory and a name, and a namestring that ends without a slash puts its last part in the name, so `howard/static` names a file called `static`, not a folder, and Hunchentoot rejects it.  Its condition type is its own, `PARAMETER-ERROR`, a subtype of `ERROR`.

### Your Own Web App

Make a `static` folder for your own site, put a file in it that belongs with your subject, and serve it under `/static/`.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-07-regex-dispatchers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-09-dsls/">Next &raquo;</a><li>
</ul>
