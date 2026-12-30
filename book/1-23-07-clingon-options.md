<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-23-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Introducing Clingon: Options</li>
</ol>

## Exercise 1.23.7

# Introducing Clingon: Options

Clingon is a library for parsing command-lines.  You describe your program's options as data, and Clingon parses the arguments for you, following the conventions people expect from Unix programs: short options like `-l` and long ones like `--lines`, short options combined in one argument like `-lw`, and `--` on its own to mark the end of the options, so that everything after it is treated as a plain argument even if it starts with a dash.

`clingon:make-option` describes one option.  Its first argument is the option's *kind*: a `:flag` is either there or it isn't, and other kinds, such as `:string` and `:integer`, which you'll use later in this chapter, take a value.  `:key` is the name you'll use to look the option up, and `:description` is required, because Clingon uses it in the help text.  A *command* collects the options; for now it has only a name and its options, and in the next exercise, it'll learn to do something.

Clingon is in Quicklisp, which is why it arrived when you loaded `lwc` in the last exercise.

<!-- To be verified by the author (2026-12-11): whether Clingon is also distributed through ocicl and Ultralisp has not been checked; if it is, add the install steps for each, as in Exercise 1.12.17. -->

### In the File

Add `(:file "main")` to the end of the `:components` list in `lwc.asd`:

```lisp
(defsystem "lwc"
  ;; ... the other options stay the same ...
  :components ((:file "package")
               (:file "count")
               (:file "main")))
```

Create `main.lisp`:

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

(defun lwc/command ()
  (clingon:make-command
   :name "lwc"
   :options (lwc/options)))
```

### In the REPL

In a fresh REPL, started in your `cli` folder:

```lisp
(ql:quickload "lwc" :silent t)

(in-package :lwc)

(defparameter *command*
  (clingon:parse-command-line (lwc/command) '("-l" "--words" "radiogram.txt")))

(clingon:getopt *command* :lines)

(clingon:getopt *command* :chars)

(clingon:command-arguments *command*)

(clingon:command-arguments
 (clingon:parse-command-line (lwc/command) '("-lw" "radiogram.txt" "packing-list.txt")))

(clingon:command-arguments
 (clingon:parse-command-line (lwc/command) '("--" "-c")))

(clingon:parse-command-line (lwc/command) '("-x" "radiogram.txt"))
```

### What You Should See

```lisp
* (ql:quickload "lwc" :silent t)
("lwc")

* (in-package :lwc)
#<PACKAGE "LWC">

* (defparameter *command*
    (clingon:parse-command-line (lwc/command) '("-l" "--words" "radiogram.txt")))
*COMMAND*

* (clingon:getopt *command* :lines)
T
T
#<CLINGON.COMMAND:COMMAND name=lwc options=6 sub-commands=0>

* (clingon:getopt *command* :chars)
NIL
NIL
#<CLINGON.COMMAND:COMMAND name=lwc options=6 sub-commands=0>

* (clingon:command-arguments *command*)
("radiogram.txt")

* (clingon:command-arguments
   (clingon:parse-command-line (lwc/command) '("-lw" "radiogram.txt" "packing-list.txt")))
("radiogram.txt" "packing-list.txt")

* (clingon:command-arguments
   (clingon:parse-command-line (lwc/command) '("--" "-c")))
("-c")

* (clingon:parse-command-line (lwc/command) '("-x" "radiogram.txt"))
;; Error (ERROR): Unknown option -x of kind SHORT

```

`clingon:parse-command-line` takes a command and a list of argument strings, just like the list from `uiop:command-line-arguments`, and returns the command with its options filled in.  Because you can hand it any list you like, you can test your command-line in the REPL without running a program at all.

`clingon:getopt` returns three values.  The first is the option's value: `T` for a flag you gave, and `NIL` for one you didn't.  The second is `T` if the option was set and `NIL` if it wasn't, and the third is the command the option was found in, which matters once a program has sub-commands, as in Exercise 1.23.10.  `clingon:command-arguments` returns the plain arguments, which for `lwc` are the files.

`-lw` now works, because Clingon splits combined short flags apart.  After `--`, `-c` is just an argument, so a file named `-c` could still be counted.  An option Clingon doesn't know is an error: it signals a condition of its own type, `clingon:unknown-option`, a subtype of `error`, which you could catch with `handler-case` like any other.

Every command also gets a few options you didn't define, such as `--help` and `--version`; that's why the printed command says `options=6`, where you defined three.

### Your Own Utility

Rewrite your utility's options with `clingon:make-option`, and test the parsing in the REPL, with a counterexample for each kind of mistake you can think of.

<ul class="pager">
  <li class="previous"><a href="/book/1-23-06-scripts-quicklisp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-23-08-clingon-handlers/">Next &raquo;</a><li>
</ul>
