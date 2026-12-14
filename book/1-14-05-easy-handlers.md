<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Hunchentoot's Easy Handlers</li>
</ol>

## Exercise 1.14.5

# Hunchentoot's Easy Handlers

A *handler* is a function that answers a request.  Whatever string it returns becomes the body of the response.  The `define-easy-handler` macro defines a handler and connects it to a path on your site in one form: you give it a name, a `:uri`, and a list of parameters, and it does the rest.

The parameters are the interesting part.  A URL can end with a *query string*, a `?` followed by `name=value` pairs, as in `/member?name=Mary`.  Each parameter you list in `define-easy-handler` is bound to the value of the query-string parameter of the same name, or to `nil` if there isn't one.  The parameter list looks like a lambda list from Chapter 1.9, with each parameter either a symbol or a list of a symbol and keyword options.

### In the REPL

```lisp
(ql:quickload "hunchentoot" :silent t)

(defparameter *acceptor*
  (make-instance 'hunchentoot:easy-acceptor :port 4242))

(hunchentoot:start *acceptor*)

(hunchentoot:define-easy-handler (home :uri "/") ()
  (setf (hunchentoot:content-type*) "text/plain")
  "The Howard Families: records of the Howard Foundation.")

(hunchentoot:define-easy-handler (member-record :uri "/member") (name)
  (setf (hunchentoot:content-type*) "text/plain")
  (if name
      (format nil "The record of ~a." name)
      "Which member?"))

(hunchentoot:define-easy-handler (generation :uri "/generation")
    ((n :parameter-type 'integer))
  (setf (hunchentoot:content-type*) "text/plain")
  (format nil "Generation: ~s" n))
```

### On the Command Line

Leave the server running.  In a URL, a space is written `%20`:

```
$ curl http://localhost:4242/
The Howard Families: records of the Howard Foundation.
$ curl http://localhost:4242/member
Which member?
$ curl "http://localhost:4242/member?name=Mary%20Sperling"
The record of Mary Sperling.
$ curl "http://localhost:4242/generation?n=3"
Generation: 3
$ curl "http://localhost:4242/generation?n=three"
Generation: NIL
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

* (hunchentoot:define-easy-handler (home :uri "/") ()
    (setf (hunchentoot:content-type*) "text/plain")
    "The Howard Families: records of the Howard Foundation.")
HOME

* (hunchentoot:define-easy-handler (member-record :uri "/member") (name)
    (setf (hunchentoot:content-type*) "text/plain")
    (if name
        (format nil "The record of ~a." name)
        "Which member?"))
MEMBER-RECORD

* (hunchentoot:define-easy-handler (generation :uri "/generation")
      ((n :parameter-type 'integer))
    (setf (hunchentoot:content-type*) "text/plain")
    (format nil "Generation: ~s" n))
GENERATION

* (hunchentoot:stop *acceptor*)
#<HUNCHENTOOT:EASY-ACCEPTOR (host *, port 4242)>
```

Notice that you defined the handlers after starting the server, and it used them right away.  You can redefine a handler while the server runs, too, and the next request gets the new version.  You never have to restart your server to change your site---the same live programming you've been doing at the REPL all along.

Each handler sets the response's content type with `(setf (hunchentoot:content-type*) ...)`.  Hunchentoot assumes you're sending HTML, but these handlers return plain text.  The `*` at the end of `content-type*` is Hunchentoot's way of saying that it works on the current request or reply, the one being handled right now, so you don't have to pass it in.

`member-record` shows a parameter being bound from the query string, and `nil` when it's missing.  Query-string values are always strings, but `generation` asks for an integer with `:parameter-type 'integer`, so `n` is bound to the number `3`; the `~s` directive prints it without quotes.  The value `three` can't be read as an integer, and Hunchentoot quietly binds `n` to `NIL` rather than signalling an error.  Your handlers should always be ready for a parameter that's missing or wrong, because anyone can type anything into a URL.

### Your Own Web App

Define a home page handler for your own site at `/`, and a handler with a parameter that answers a question about your subject.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-04-hunchentoot/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-06-dispatchers/">Next &raquo;</a><li>
</ul>
