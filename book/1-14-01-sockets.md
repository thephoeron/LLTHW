<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Sockets and Streams</li>
</ol>

## Exercise 1.14.1

# Sockets and Streams

Every web server, and every browser, talks over *sockets*.  A socket is one end of a network connection: a program on one side writes bytes into its socket, and they come out of the socket on the other side.  One side, the *server*, opens a *listening socket* on a *port*, a number from 1 to 65535 that tells the computer which program a connection is for, and waits.  The other side, the *client*, connects to that port, and the server *accepts* the connection, which gives each side its own socket for the conversation.

The ANSI Standard doesn't define sockets, so every implementation has its own interface.  The usocket library wraps them all in one portable interface, and its best feature for us is that each connected socket has an ordinary Lisp stream.  Everything you learned about streams in Exercises 1.2.15 and 1.2.16 works on a network connection too.  In this exercise, your REPL plays both parts, server and client, connected to itself.

### In the REPL

```lisp
(ql:quickload "usocket" :silent t)

(defparameter *listener*
  (usocket:socket-listen "127.0.0.1" 4242 :reuse-address t))

(defparameter *client* (usocket:socket-connect "127.0.0.1" 4242))

(defparameter *server* (usocket:socket-accept *listener*))

(streamp (usocket:socket-stream *client*))

(let ((out (usocket:socket-stream *client*)))
  (write-line "Lazarus Long, reporting." out)
  (finish-output out))

(read-line (usocket:socket-stream *server*))

(format (usocket:socket-stream *server*) "Welcome back, ~a.~%" "Lazarus")

(finish-output (usocket:socket-stream *server*))

(read-line (usocket:socket-stream *client*))

(usocket:socket-close *client*)

(read-line (usocket:socket-stream *server*) nil :closed)

(usocket:socket-close *server*)

(usocket:socket-close *listener*)

(usocket:socket-connect "127.0.0.1" 4242)
```

### What You Should See

```lisp
* (ql:quickload "usocket" :silent t)
("usocket")

* (defparameter *listener*
    (usocket:socket-listen "127.0.0.1" 4242 :reuse-address t))
*LISTENER*

* (defparameter *client* (usocket:socket-connect "127.0.0.1" 4242))
*CLIENT*

* (defparameter *server* (usocket:socket-accept *listener*))
*SERVER*

* (streamp (usocket:socket-stream *client*))
T

* (let ((out (usocket:socket-stream *client*)))
    (write-line "Lazarus Long, reporting." out)
    (finish-output out))
NIL

* (read-line (usocket:socket-stream *server*))
"Lazarus Long, reporting."
NIL

* (format (usocket:socket-stream *server*) "Welcome back, ~a.~%" "Lazarus")
NIL

* (finish-output (usocket:socket-stream *server*))
NIL

* (read-line (usocket:socket-stream *client*))
"Welcome back, Lazarus."
NIL

* (usocket:socket-close *client*)
T

* (read-line (usocket:socket-stream *server*) nil :closed)
:CLOSED
T

* (usocket:socket-close *server*)
T

* (usocket:socket-close *listener*)
T

* (usocket:socket-connect "127.0.0.1" 4242)
;; Error (ERROR): Condition USOCKET:CONNECTION-REFUSED-ERROR was signalled.
```

`127.0.0.1` is the address every computer uses for itself, so nothing here leaves your machine.  `socket-listen` opens the listening socket on port 4242; `:reuse-address t` lets you open it again right away if you repeat the exercise.  `socket-connect` connects the client, and `socket-accept` hands the server its side of the connection.  Usually `socket-accept` waits for a client to arrive, but our client connected first, so it returns at once.

From there on, it's all streams.  `socket-stream` returns each side's stream, `streamp` confirms that it really is one, and `write-line`, `format` and `read-line` work just as they did on files.  `read-line` returns two values, as you saw in Exercise 1.3.1: the line, and `NIL` because it ended with a newline.

The most important form here is `finish-output`.  A stream may collect what you write in a buffer and send it later, and over a network, later can mean never: if you leave out the `finish-output` after `format`, the client's `read-line` waits for a line that is still sitting in the server's buffer, and your REPL hangs until you interrupt it.  Whenever you write to a socket and expect an answer, finish the output first.

When the client closes its socket, the server's next `read-line` reaches the end of the stream, and returns `:CLOSED`, the value you asked for in its third argument.  Once the listening socket is closed too, nothing is listening on port 4242, so the last `socket-connect` is refused.  usocket signals its own condition, `CONNECTION-REFUSED-ERROR`, a subtype of `ERROR`.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-00-simple-web-app/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-02-echo-server/">Next &raquo;</a><li>
</ul>
