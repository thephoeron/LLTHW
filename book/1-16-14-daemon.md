<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Your Web App as a Daemon</li>
</ol>

## Exercise 1.16.14

# Your Web App as a Daemon

A web application has to keep running after you close your terminal, without anyone watching it.  A program like that, working in the background and serving whoever asks, is called a *daemon*.  Traditional Unix daemons went to a lot of trouble to detach themselves from the terminal that started them, but modern systems leave that job to a *service manager*, which starts the program, keeps it running, and collects what it writes.  So the program itself only has to do three things: start without help, keep serving until it's told to stop, and write its messages to standard error.

Your web application from Chapter 1.14 already starts and stops with `start` and `stop`.  The daemon needs a `main` that reads a port from its command-line, starts the server, and then waits.  Hunchentoot answers requests in threads of its own, so the main thread only has to stay alive, and a `loop` that sleeps does that; when the main thread ends, the program ends.  You'll learn about threads in Chapter 2.12.

Service managers often pass settings to the programs they run in *environment variables*, so the port option reads one of those as well, with `:env-vars`.

### In the File

In `~/quicklisp/local-projects/howard-records/`, replace `howard-records.asd`:

```lisp
(defsystem "howard-records"
  :description "Records of the Howard Families, a first web application."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("hunchentoot" "spinneret" "lass" "parenscript" "3bmd" "clingon")
  :serial t
  :components ((:file "package")
               (:file "records")
               (:file "pages")
               (:file "server")
               (:file "daemon"))
  :build-operation "program-op"
  :build-pathname "howard-records"
  :entry-point "howard-records:main")
```

In `package.lisp`, export `main` as well:

```lisp
(defpackage :howard-records
  (:use :cl)
  (:export #:start #:stop #:main))
```

Create `daemon.lisp`:

```lisp
(in-package :howard-records)

(defun daemon/options ()
  (list
   (clingon:make-option :integer
                        :description "the port to listen on"
                        :short-name #\p
                        :long-name "port"
                        :env-vars '("HOWARD_RECORDS_PORT")
                        :initial-value 4242
                        :key :port)))

(defun daemon/handler (command)
  (let ((port (clingon:getopt command :port)))
    (start :port port)
    (format *error-output* "Serving the Howard Families on port ~D.~%" port)
    (finish-output *error-output*)
    (loop (sleep 60))))

(defun daemon/command ()
  (clingon:make-command
   :name "howard-records"
   :description "serve the records of the Howard Families"
   :version "1.0.0"
   :authors (list "Your Name <you@example.org>")
   :license "MIT"
   :options (daemon/options)
   :handler #'daemon/handler))

(defun main ()
  (clingon:run (daemon/command)))
```

### On the Command Line

Build the daemon and copy it to your `cli` folder.  Start it, and while it's running, run the two `curl` commands in a second terminal; then press Control-C in the first.  Then try it with an environment variable, requesting the home page again on port 9090 before you stop it, and with a bad port:

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "howard-records" :silent t)' --eval '(asdf:make "howard-records")'
$ cp ~/quicklisp/local-projects/howard-records/howard-records .
$ ./howard-records --help
$ ./howard-records --port 8080
$ curl http://localhost:8080/static/founding.txt
$ curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/
$ HOWARD_RECORDS_PORT=9090 ./howard-records
$ ./howard-records --port eighty
```

### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "howard-records" :silent t)' --eval '(asdf:make "howard-records")'
$ cp ~/quicklisp/local-projects/howard-records/howard-records .
$ ./howard-records --help
NAME:
  howard-records - serve the records of the Howard Families

USAGE:
  howard-records [options] [arguments ...]

OPTIONS:
      --help        display usage information and exit
      --version     display version and exit
  -p, --port <INT>  the port to listen on [default: 4242] [env: $HOWARD_RECORDS_PORT]

AUTHORS:
  Your Name <you@example.org>

LICENSE:
  MIT

$ ./howard-records --port 8080
Serving the Howard Families on port 8080.
127.0.0.1 - [2026-12-11 09:48:11] "GET /static/founding.txt HTTP/1.1" 200 73 "-" "curl/8.5.0"
127.0.0.1 - [2026-12-11 09:48:11] "GET / HTTP/1.1" 200 720 "-" "curl/8.5.0"
^CReceived SIGINT, exiting.
$ echo $?
130
```

In the second terminal:

```
$ curl http://localhost:8080/static/founding.txt
The Howard Foundation was established in 1875 by the will of Ira Howard.
$ curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/
200
```

And back in the first:

```
$ HOWARD_RECORDS_PORT=9090 ./howard-records
Serving the Howard Families on port 9090.
127.0.0.1 - [2026-12-11 09:48:14] "GET / HTTP/1.1" 200 720 "-" "curl/8.5.0"
^CReceived SIGINT, exiting.
$ ./howard-records --port eighty
Cannot parse eighty as integer
```

Your site runs as a program of its own, with no REPL and no Lisp to load.  Every message goes to standard error: the start-up line from `daemon/handler`, and the access log, one line per request, which Hunchentoot writes there by default.  The dates in your log will be different.  The second `curl` command throws the page away with `-o /dev/null`, and prints only the HTTP status code, `200`.  `^C` is how your terminal shows Control-C, and `130` is the exit code `clingon:run` gives for it.

The `:integer` kind turns the port's string into an integer, and complains when it can't.  `:initial-value` sets the default, and `:env-vars` lists the environment variables to read when the option isn't given on the command-line; the help page shows both.  Writing `NAME=value` before a command, as in the second run, sets an environment variable for that command only, in Bash and Zsh.

There are two things the executable still needs from the computer it was built on.  `*records-folder*` was set when the system was loaded, before the image was saved, so it holds the full path of your `records` folder, and the static folder is found the same way.  And Hunchentoot loads the OpenSSL libraries, through CL+SSL, every time the program starts, even though `ldd` doesn't list them, because they're loaded by Lisp code rather than by the operating system.  So the daemon runs where you built it, which is all it needs to do in the next exercise; Extra Credit Exercise 1.16.18 shows how to ship it somewhere else.

### Your Own Web App

Give your own web app a `main` with a port option, build it, and run it from your `cli` folder.  Visit every page while it's running, and read the access log.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-13-text-adventure/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-15-services/">Next &raquo;</a><li>
</ul>
