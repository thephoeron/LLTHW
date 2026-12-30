<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-22-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">More Sockets: A Simple Echo Server</li>
</ol>

## Exercise 1.22.2

# More Sockets: A Simple Echo Server

A real server waits for clients it has never met.  In this exercise, you'll write an *echo server*: it waits for one client to connect, repeats back every line the client sends, and says goodbye when the client types `bye`.  The client will be a separate program, `nc` (netcat), which connects to a port and lets you type into the connection from your terminal.

`echo-lines` reads the connection line by line with `do`, exactly as you read a file line by line in Exercise 1.2.16: the stream doesn't care whether its lines come from a disk or a network.

### In the REPL

```lisp
(ql:quickload "usocket" :silent t)

(defun echo-lines (stream)
  (do ((line (read-line stream nil nil) (read-line stream nil nil)))
      ((or (null line) (string-equal line "bye"))
       (write-line "Goodbye." stream)
       (finish-output stream))
    (format stream "You said: ~a~%" line)
    (finish-output stream)))

(defun echo-server (port)
  (let* ((listener (usocket:socket-listen "127.0.0.1" port
                                          :reuse-address t))
         (connection (usocket:socket-accept listener)))
    (format t "Connection from ~a~%"
            (usocket:get-peer-address connection))
    (echo-lines (usocket:socket-stream connection))
    (usocket:socket-close connection)
    (usocket:socket-close listener)
    :done))

(echo-server 4242)
```

### On the Command Line

The last form doesn't return; your REPL is waiting in `socket-accept`.  Open a second terminal, connect with `nc`, and type the three lines that follow the command:

```
$ nc 127.0.0.1 4242
Hello, Eunice.
You said: Hello, Eunice.
The Smith Companies
You said: The Smith Companies
bye
Goodbye.
```

### What You Should See

```lisp
* (ql:quickload "usocket" :silent t)
("usocket")

* (defun echo-lines (stream)
    (do ((line (read-line stream nil nil) (read-line stream nil nil)))
        ((or (null line) (string-equal line "bye"))
         (write-line "Goodbye." stream)
         (finish-output stream))
      (format stream "You said: ~a~%" line)
      (finish-output stream)))
ECHO-LINES

* (defun echo-server (port)
    (let* ((listener (usocket:socket-listen "127.0.0.1" port
                                            :reuse-address t))
           (connection (usocket:socket-accept listener)))
      (format t "Connection from ~a~%"
              (usocket:get-peer-address connection))
      (echo-lines (usocket:socket-stream connection))
      (usocket:socket-close connection)
      (usocket:socket-close listener)
      :done))
ECHO-SERVER

* (echo-server 4242)
Connection from #(127 0 0 1)
:DONE
```

`echo-server` opens a listening socket, as in the last exercise, and then `socket-accept` waits.  As soon as `nc` connects, it returns the connection, and the server prints where it came from: `get-peer-address` returns the client's address as a vector of four numbers.

In `echo-lines`, each pass through the `do` loop reads a line and writes it back with `You said:` in front.  The loop ends in either of two ways: the client types `bye`, compared with `string-equal` so that `BYE` works too, or the client hangs up, and `read-line` returns `nil` at the end of the stream.  Either way, the server says `Goodbye.`, closes both sockets, and returns `:DONE`.  Notice the `finish-output` after every reply; without it, your typing in `nc` would seem to vanish into a void.

This server has two limits worth noticing.  It serves one client and then quits; and while it's waiting, your REPL can do nothing else.  Real servers accept connection after connection, and handle several at once.  You'll see how Hunchentoot does that in Exercise 1.22.4.

If `nc` isn't on your computer, install it with your system's package manager.  On Windows, you can enable the Telnet Client in Windows Features and use `telnet 127.0.0.1 4242` instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-22-01-sockets/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-22-03-http/">Next &raquo;</a><li>
</ul>
