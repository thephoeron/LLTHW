<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Clingon: Commands and Handlers</li>
</ol>

## Exercise 1.16.8

# Clingon: Commands and Handlers

A Clingon command does its work in a *handler*: a function of one argument, the command, filled in with the options and arguments it was given.  Your handler reads them with `clingon:getopt` and `clingon:command-arguments`, and does the job.  `clingon:run` puts it all together: it parses the program's command-line, calls the handler, and then ends the program with exit code `0`.  If anything goes wrong, it reports the error on standard error and exits with a non-zero code; and if you press Control-C, it says so and exits with code `130`, the Unix convention for a program stopped that way.  So `clingon:run` takes over the job of handling errors at the top level of your program, which you started by hand in Exercise 1.16.5.

The handler for `lwc` brings back the counting loop from your script.  `complain` and `count-file` come along unchanged, and `lwc/flags` turns the three flags back into the list of counts that `print-counts` expects, using `remove-if-not`, the opposite of `remove-if` from Exercise 1.3.8, with a `lambda` from Exercise 1.9.1.  When some files couldn't be counted, the handler ends the program itself with `clingon:exit`, so that `clingon:run` doesn't report success.

### In the File

Replace the contents of `main.lisp` with:

```lisp
(in-package :lwc)

(defun lwc/options ()
  (list
   (clingon:make-option :flag
                        :description "count lines"
                        :short-name #\l
                        :long-name "lines"
                        :key :lines)
   (clingon:make-option :flag
                        :description "count words"
                        :short-name #\w
                        :long-name "words"
                        :key :words)
   (clingon:make-option :flag
                        :description "count characters"
                        :short-name #\c
                        :long-name "chars"
                        :key :chars)))

(defun complain (control &rest arguments)
  (format *error-output* "lwc: ")
  (apply #'format *error-output* control arguments)
  (terpri *error-output*))

(defun count-file (file)
  (handler-case (with-open-file (stream file)
                  (count-stream stream))
    (error (condition)
      (complain "~A: ~A" file condition)
      nil)))

(defun print-counts (counts flags name)
  (when (member :lines flags) (format t "~8D" (first counts)))
  (when (member :words flags) (format t "~8D" (second counts)))
  (when (member :chars flags) (format t "~8D" (third counts)))
  (format t " ~A~%" name))

(defun lwc/flags (command)
  (or (remove-if-not (lambda (flag) (clingon:getopt command flag))
                     (list :lines :words :chars))
      (list :lines :words :chars)))

(defun lwc/handler (command)
  (let ((flags (lwc/flags command))
        (files (clingon:command-arguments command))
        (total (list 0 0 0))
        (status 0))
    (if files
        (dolist (file files)
          (let ((counts (count-file file)))
            (if counts
                (progn
                  (print-counts counts flags file)
                  (setf total (mapcar #'+ total counts)))
                (setf status 1))))
        (print-counts (count-stream *standard-input*) flags ""))
    (when (> (length files) 1)
      (print-counts total flags "total"))
    (unless (zerop status)
      (clingon:exit status))))

(defun lwc/command ()
  (clingon:make-command
   :name "lwc"
   :options (lwc/options)
   :handler #'lwc/handler))

(defun main ()
  (clingon:run (lwc/command)))
```

### In the REPL

In a fresh REPL, started in your `cli` folder:

```lisp
(ql:quickload "lwc" :silent t)

(in-package :lwc)

(lwc/flags (clingon:parse-command-line (lwc/command) '("-c" "-w")))

(lwc/flags (clingon:parse-command-line (lwc/command) '()))

(lwc/handler (clingon:parse-command-line (lwc/command) '("radiogram.txt" "packing-list.txt")))

(lwc/handler (clingon:parse-command-line (lwc/command) '("-l" "radiogram.txt")))
```

### On the Command Line

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options -wl radiogram.txt packing-list.txt
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options radiogram.txt nosuch.txt
$ echo $?
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options -x radiogram.txt
$ echo $?
```

### What You Should See

```lisp
* (ql:quickload "lwc" :silent t)
("lwc")

* (in-package :lwc)
#<PACKAGE "LWC">

* (lwc/flags (clingon:parse-command-line (lwc/command) '("-c" "-w")))
(:WORDS :CHARS)

* (lwc/flags (clingon:parse-command-line (lwc/command) '()))
(:LINES :WORDS :CHARS)

* (lwc/handler (clingon:parse-command-line (lwc/command) '("radiogram.txt" "packing-list.txt")))
       4      21     108 radiogram.txt
       4       9      66 packing-list.txt
       8      30     174 total
NIL

* (lwc/handler (clingon:parse-command-line (lwc/command) '("-l" "radiogram.txt")))
       4 radiogram.txt
NIL

```

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options -wl radiogram.txt packing-list.txt
       4      21 radiogram.txt
       4       9 packing-list.txt
       8      30 total
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options radiogram.txt nosuch.txt
       4      21     108 radiogram.txt
lwc: nosuch.txt: The file #P"/home/you/cli/nosuch.txt" does not exist:
                   No such file or directory
       4      21     108 total
$ echo $?
1
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(lwc:main)' --end-toplevel-options -x radiogram.txt
Unknown option -x of kind SHORT
$ echo $?
1
```

In the REPL, you test the handler by calling it on a parsed command, never by calling `clingon:run` or `main`: since they end the program when they're done, they would end your REPL too.  Clingon makes one exception, for REPLs running under SLIME or SLY, where `clingon:exit` does nothing, so that you can test a whole program from Emacs.  The REPL session never touches `nosuch.txt`, either, because the handler would call `clingon:exit` for it.

On the command-line, the long command is the development version of your program: it starts SBCL, loads `lwc` with Quicklisp from your init file, and calls `main`, which finds the arguments after `--end-toplevel-options` with `uiop:command-line-arguments`.  It's slow to start, but you don't have to rebuild anything to try a change, and it's only for you.

The missing file gives exit code `1`, from your handler, and the unknown option gives `1` too, from `clingon:run`, along with Clingon's own report of the error.  You've lost the separate exit code `2` for a mistake in how `lwc` was called, which is a fair trade for everything Clingon does: in practice, most scripts only check whether the exit code is zero.

### Your Own Utility

Give your utility a handler and a `main`, and test the handler in the REPL with the counterexamples you wrote in the last exercise.  Then run your program from the shell with the development command, and check its exit codes.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-07-clingon-options/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-09-clingon-help/">Next &raquo;</a><li>
</ul>
