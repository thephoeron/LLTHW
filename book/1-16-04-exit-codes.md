<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Standard Output, Error Output, and Exit Codes</li>
</ol>

## Exercise 1.16.4

# Standard Output, Error Output, and Exit Codes

A command-line program talks to whoever ran it in three ways.  Its results go to *standard output*, which Lisp calls `*standard-output*`.  Its complaints go to *standard error*, a separate stream that Lisp calls `*error-output*`, so that they don't get mixed into the results when you send those to a file or another program.  And when it finishes, it returns an *exit code*: a small integer, where `0` means success and anything else means something went wrong.  Shells and scripts read the exit code to decide what to do next.

By convention, `1` means a general failure, and many Unix utilities use `2` for a mistake in how they were called.  This version of `lwc` uses both: it complains on standard error and keeps going when a file is missing, then exits with `1`, and it exits with `2` at once if you give it an option it doesn't know.  `uiop:quit` ends the program with the exit code you give it, portably.

### In the File

In `lwc.lisp`, add `complain` at the top of The Command-Line section, replace the unknown-option clause of `parse-arguments`, and replace `main`, so that the end of the file looks like this:

```lisp
;;; The Command-Line

(defun complain (control &rest arguments)
  (format *error-output* "lwc: ")
  (apply #'format *error-output* control arguments)
  (terpri *error-output*))

(defun option-p (argument)
  (and (> (length argument) 1)
       (char= (char argument 0) #\-)))

(defun parse-arguments (arguments)
  (let ((flags '()) (files '()))
    (dolist (argument arguments)
      (cond ((string= argument "-l") (push :lines flags))
            ((string= argument "-w") (push :words flags))
            ((string= argument "-c") (push :chars flags))
            ((option-p argument)
             (complain "unknown option ~A" argument)
             (complain "usage: lwc [-l] [-w] [-c] [FILE]...")
             (uiop:quit 2))
            (t (push argument files))))
    (list (or flags (list :lines :words :chars))
          (reverse files))))

(defun print-counts (counts flags name)
  (when (member :lines flags) (format t "~8D" (first counts)))
  (when (member :words flags) (format t "~8D" (second counts)))
  (when (member :chars flags) (format t "~8D" (third counts)))
  (format t " ~A~%" name))

(defun main (arguments)
  (let* ((parsed (parse-arguments arguments))
         (flags (first parsed))
         (files (second parsed))
         (total (list 0 0 0))
         (status 0))
    (if files
        (dolist (file files)
          (if (probe-file file)
              (let ((counts (with-open-file (stream file)
                              (count-stream stream))))
                (print-counts counts flags file)
                (setf total (mapcar #'+ total counts)))
              (progn
                (complain "~A: no such file" file)
                (setf status 1))))
        (print-counts (count-stream *standard-input*) flags ""))
    (when (> (length files) 1)
      (print-counts total flags "total"))
    (uiop:quit status)))

(main (uiop:command-line-arguments))
```

### On the Command Line

```
$ sbcl --script lwc.lisp radiogram.txt nosuch.txt packing-list.txt
$ echo $?
$ sbcl --script lwc.lisp -x radiogram.txt
$ echo $?
$ sbcl --script lwc.lisp radiogram.txt nosuch.txt 2> errors.txt
$ cat errors.txt
$ sbcl --script lwc.lisp nosuch.txt || echo "Counting failed."
```

### What You Should See

```
$ sbcl --script lwc.lisp radiogram.txt nosuch.txt packing-list.txt
       4      21     108 radiogram.txt
lwc: nosuch.txt: no such file
       4       9      66 packing-list.txt
       8      30     174 total
$ echo $?
1
$ sbcl --script lwc.lisp -x radiogram.txt
lwc: unknown option -x
lwc: usage: lwc [-l] [-w] [-c] [FILE]...
$ echo $?
2
$ sbcl --script lwc.lisp radiogram.txt nosuch.txt 2> errors.txt
       4      21     108 radiogram.txt
       4      21     108 total
$ cat errors.txt
lwc: nosuch.txt: no such file
$ sbcl --script lwc.lisp nosuch.txt || echo "Counting failed."
lwc: nosuch.txt: no such file
Counting failed.
```

`complain` writes `lwc: ` and then its message to `*error-output*`, using `apply` to pass its arguments on to `format`, just as `say` did in your text adventure.  Starting every message with the program's name is a Unix convention: when a script runs a dozen programs, it tells you which one is complaining.  `main` checks that each file exists with `probe-file` before it opens it, and remembers the failure in `status`, so the other files still get counted.

In the shell, `$?` holds the exit code of the last command.  `2>` sends standard error to a file, so the complaint lands in `errors.txt` while the counts still appear on your screen; `>` on its own would have sent the counts there instead.  `||` runs the second command only when the first one fails, which is exactly the kind of decision exit codes exist for.  In Windows PowerShell, the exit code is in `$LASTEXITCODE`, and in the Command Prompt, it's in `%ERRORLEVEL%`; both shells understand `2>` too.

The total still appears when a file is missing, because you named more than one file; `wc` does the same.  Notice, too, that an unknown option stops `lwc` before it counts anything: when a program has been called the wrong way, it's safer to do nothing than to guess.

### Your Own Utility

Give your utility a `complain` of its own.  Make it report each kind of mistake on standard error, and choose an exit code for each one.  Test the exit codes with `$?`.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-03-parsing-by-hand/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-05-top-level-errors/">Next &raquo;</a><li>
</ul>
