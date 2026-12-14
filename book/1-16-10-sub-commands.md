<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Clingon: Sub-commands</li>
</ol>

## Exercise 1.16.10

# Clingon: Sub-commands

Some programs do more than one job, and give each job a name of its own: with Git, `git commit` and `git log` are *sub-commands*, each with its own options and its own help.  In Clingon, a sub-command is a command like any other, with its own handler, and you list it in its parent's `:sub-commands`.  When the first plain argument on the command-line is the name of a sub-command, Clingon hands the rest of the command-line to it.

`lwc` gets one sub-command, `longest`, which prints the longest line in each file, with its length.  Reading a file is the same job for both commands, apart from what happens to the stream, so `count-file` becomes `read-file-with`, which takes the function to call on the stream as an argument and calls it with `funcall`, from Exercise 1.9.5.

The development command from Exercise 1.16.8 is a lot to type, so make it a shell alias first.  In Bash or Zsh, an `alias` defines a short name for a longer command, for as long as the shell is running:

```
$ alias lwc-dev="sbcl --noinform --non-interactive --eval '(ql:quickload \"lwc\" :silent t)' --eval '(lwc:main)' --end-toplevel-options"
```

### In the File

Add `longest-line` to the end of `count.lisp`:

```lisp
(defun longest-line (stream)
  (let ((longest ""))
    (do ((line (read-line stream nil) (read-line stream nil)))
        ((null line) longest)
      (when (> (length line) (length longest))
        (setf longest line)))))
```

In `main.lisp`, replace `count-file` with `read-file-with`:

```lisp
(defun read-file-with (function file)
  (handler-case (with-open-file (stream file)
                  (funcall function stream))
    (error (condition)
      (complain "~A: ~A" file condition)
      nil)))
```

In `lwc/handler`, replace `(count-file file)` with `(read-file-with #'count-stream file)`.  Then add `longest/handler` and `longest/command` just before `lwc/command`, and add the `:sub-commands` line to the end of `lwc/command`:

```lisp
(defun longest/handler (command)
  (let ((status 0))
    (dolist (file (clingon:command-arguments command))
      (let ((line (read-file-with #'longest-line file)))
        (if line
            (format t "~8D ~A: ~A~%" (length line) file line)
            (setf status 1))))
    (unless (zerop status)
      (clingon:exit status))))

(defun longest/command ()
  (clingon:make-command
   :name "longest"
   :description "print the longest line in each file"
   :usage "[FILE]..."
   :handler #'longest/handler))

(defun lwc/command ()
  (clingon:make-command
   :name "lwc"
   :description "count the lines, words, and characters in files"
   :version "1.0.0"
   :authors (list "Your Name <you@example.org>")
   :license "MIT"
   :usage "[-lwc] [FILE]..."
   :examples (list (cons "Count the words in a file:" "lwc -w radiogram.txt")
                   (cons "Count the lines in two files:" "lwc -l radiogram.txt packing-list.txt"))
   :options (lwc/options)
   :handler #'lwc/handler
   :sub-commands (list (longest/command))))
```

### On the Command Line

```
$ lwc-dev longest radiogram.txt packing-list.txt
$ lwc-dev radiogram.txt longest
$ lwc-dev -- longest
$ lwc-dev longest --help
$ lwc-dev --help
```

### What You Should See

```
$ lwc-dev longest radiogram.txt packing-list.txt
      40 radiogram.txt: Your passage is booked on the next ship.
      25 packing-list.txt: Two  shirts,  one jacket.
$ lwc-dev radiogram.txt longest
       4      21     108 radiogram.txt
lwc: longest: The file #P"/home/you/cli/longest" does not exist:
                No such file or directory
       4      21     108 total
$ lwc-dev -- longest
lwc: longest: The file #P"/home/you/cli/longest" does not exist:
                No such file or directory
$ lwc-dev longest --help
NAME:
  lwc longest - print the longest line in each file

USAGE:
  lwc longest [FILE]...

OPTIONS:
      --help     display usage information and exit
      --version  display version and exit

$ lwc-dev --help
NAME:
  lwc - count the lines, words, and characters in files

...
COMMANDS:
  longest  print the longest line in each file

...
```

`longest` only counts as a sub-command when it comes first.  After a file name, it's just another file, so `lwc` tries to count a file named `longest`; and after `--`, which ends the options, it's a file too.  That's how you'd count a file whose name happens to be a sub-command's.  The main help page now has a COMMANDS section, cut short above, and each sub-command gets a help page of its own, with `lwc longest` as its name.

`read-file-with` is a *higher-order function*: it takes another function as an argument, and the two commands pass it `#'count-stream` or `#'longest-line`.  It keeps everything that's the same about reading a file, including the error handling from Exercise 1.16.5, in one place, so the two handlers only describe what's different about them.

### Your Own Utility

Think of a second job your utility could do with the same input, and add it as a sub-command, with a help page of its own.  If two of your handlers share some work, pull it out into a function like `read-file-with`.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-09-clingon-help/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-11-executables/">Next &raquo;</a><li>
</ul>
