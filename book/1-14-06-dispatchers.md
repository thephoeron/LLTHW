<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Dispatchers and the Dispatch Table</li>
</ol>

## Exercise 1.14.6

# Dispatchers and the Dispatch Table

How did Hunchentoot know which easy handler to call?  An `easy-acceptor` keeps a list of *dispatchers* in the variable `hunchentoot:*dispatch-table*`.  A dispatcher is a function of one argument, the request.  If it wants to handle the request, it returns a handler, a function of no arguments; if not, it returns `nil`.  For each request, Hunchentoot calls the dispatchers in order, and calls the handler from the first one that answers.  The easy handlers you defined in the last exercise are all found by one dispatcher, `dispatch-easy-handlers`.

You can add your own dispatchers, and Hunchentoot will make them for you.  `create-prefix-dispatcher` takes a prefix and a handler, and returns a dispatcher that answers every request whose path starts with that prefix.

### In the REPL

```lisp
(ql:quickload "hunchentoot" :silent t)

(defparameter *acceptor*
  (make-instance 'hunchentoot:easy-acceptor :port 4242))

(hunchentoot:start *acceptor*)

hunchentoot:*dispatch-table*

(defun families-page ()
  (setf (hunchentoot:content-type*) "text/plain")
  (format nil "Families index, at ~a" (hunchentoot:script-name*)))

(defparameter *families-dispatcher*
  (hunchentoot:create-prefix-dispatcher "/families" 'families-page))

(functionp *families-dispatcher*)

(push *families-dispatcher* hunchentoot:*dispatch-table*)
```

### On the Command Line

```
$ curl http://localhost:4242/families
Families index, at /families
$ curl http://localhost:4242/families/barstow
Families index, at /families/barstow
$ curl http://localhost:4242/familiesxyz
Families index, at /familiesxyz
$ curl http://localhost:4242/family
<html><head><title>404 Not Found</title></head><body><h1>Not Found</h1>The requested URL /family was not found on this server.<p><hr><address><a href='http://weitz.de/hunchentoot/'>Hunchentoot 1.3.1</a> <a href='http://www.sbcl.org/'>(SBCL 2.6.11)</a> at 127.0.0.1:4242</address></p></body></html>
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

* hunchentoot:*dispatch-table*
(HUNCHENTOOT:DISPATCH-EASY-HANDLERS)

* (defun families-page ()
    (setf (hunchentoot:content-type*) "text/plain")
    (format nil "Families index, at ~a" (hunchentoot:script-name*)))
FAMILIES-PAGE

* (defparameter *families-dispatcher*
    (hunchentoot:create-prefix-dispatcher "/families" 'families-page))
*FAMILIES-DISPATCHER*

* (functionp *families-dispatcher*)
T

* (push *families-dispatcher* hunchentoot:*dispatch-table*)
(#<FUNCTION (LAMBDA (HUNCHENTOOT:REQUEST)
              :IN
              HUNCHENTOOT:CREATE-PREFIX-DISPATCHER) {1204EE649B}>
 HUNCHENTOOT:DISPATCH-EASY-HANDLERS)

* (hunchentoot:stop *acceptor*)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 4242)>
```

The dispatch table starts with a single entry, the symbol `DISPATCH-EASY-HANDLERS`; a symbol is a function designator, as you saw in Exercise 1.9.4, so Hunchentoot can call it just as it would call a function object.  `families-page` is an ordinary function of no arguments; `script-name*` returns the path of the current request, so you can see which request it's answering.

`create-prefix-dispatcher` returns a function, and the printed form tells you what kind: an anonymous `LAMBDA` of one argument, `REQUEST`, created inside `CREATE-PREFIX-DISPATCHER`.  It's a closure, like the ones you wrote in Chapter 1.10: each dispatcher it makes remembers its own prefix and handler.  The number in braces is the function's address in memory, and yours will be different.  `push` puts the new dispatcher at the front of the table, so it's asked first.  Order matters: when two dispatchers would both answer a request, the first one in the table wins.

The counterexamples show exactly what *prefix* means.  `/family` doesn't start with `/families`, so nothing answers it.  But `/familiesxyz` does start with `/families`, so the dispatcher answers it too, which is almost certainly not what you meant.  A prefix knows nothing about where one part of a path ends and the next begins; for that, you need a pattern, which is the next exercise.

### Your Own Web App

Add a prefix dispatcher for one section of your own site, and try a few paths that it answers and a few that it doesn't.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-05-easy-handlers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-07-regex-dispatchers/">Next &raquo;</a><li>
</ul>
