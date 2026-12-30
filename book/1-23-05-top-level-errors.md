<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-23-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Handling Errors at the Top Level</li>
</ol>

## Exercise 1.23.5

# Handling Errors at the Top Level

Checking that a file exists catches one mistake, but plenty of others can happen when you open and read a file: it might be a folder, or you might not have permission to read it, or it might not be text in the encoding your Lisp expects.  You can't check for everything in advance.  At the REPL, an unexpected error drops you into the debugger, as you learned in Exercise 1.3.3, and you can choose a restart; but a command-line program has nobody there to choose one.  `--script` turns the debugger off, so an error you don't handle prints a backtrace and ends the program with exit code `1`.

The person running `lwc` doesn't want a backtrace; they want to know which file went wrong and why, and they want the rest of their files counted.  The place to catch errors like these is the *top level* of the work: around each file, where your program knows what it was doing and can carry on with the next one.  `handler-case`, from Exercise 1.19.5, does the catching.

### In the REPL

In the REPL, from your `cli` folder, create a file in the older Latin-1 encoding, where the `é` in `Café` is the single byte 233:

```lisp
(with-open-file (out "cafe.txt" :direction :output
                                :element-type '(unsigned-byte 8)
                                :if-exists :supersede)
  (dolist (byte '(67 97 102 233 32 111 110 32 86 101 110 117 115 10))
    (write-byte byte out)))
```

### On the Command Line

Make an empty folder named `photos`, and try the last version of `lwc` on the new file:

```
$ mkdir photos
$ sbcl --script lwc.lisp radiogram.txt cafe.txt
```

### What You Should See

```lisp
* (with-open-file (out "cafe.txt" :direction :output
                                  :element-type '(unsigned-byte 8)
                                  :if-exists :supersede)
    (dolist (byte '(67 97 102 233 32 111 110 32 86 101 110 117 115 10))
      (write-byte byte out)))
NIL
```

```
$ mkdir photos
$ sbcl --script lwc.lisp radiogram.txt cafe.txt
       4      21     108 radiogram.txt
Unhandled SB-INT:STREAM-DECODING-ERROR in thread #<SB-THREAD:THREAD tid=1998 "main thread" RUNNING
                                                    {1200038003}>:
  :UTF-8 stream decoding error on
  #<SB-SYS:FD-STREAM for "file /home/you/cli/cafe.txt" {1202F21EF3}>:
    the octet sequence #(233 32 111) cannot be decoded.
...
```

SBCL reads text files as UTF-8 unless you tell it otherwise, and in UTF-8, the byte 233 has to be followed by two more bytes of a particular kind; here it's followed by a space.  So reading the file signals an error, and since nothing handles it, the script prints the condition, a backtrace thirty lines long, which is cut short above, and quits.

### In the File

In `lwc.lisp`, replace `main` with `count-file` and a new `main`:

```lisp
(defun count-file (file)
  (handler-case (with-open-file (stream file)
                  (count-stream stream))
    (error (condition)
      (complain "~A: ~A" file condition)
      nil)))

(defun main (arguments)
  (let* ((parsed (parse-arguments arguments))
         (flags (first parsed))
         (files (second parsed))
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
    (uiop:quit status)))

(main (uiop:command-line-arguments))
```

### On the Command Line

```
$ sbcl --script lwc.lisp radiogram.txt cafe.txt photos nosuch.txt packing-list.txt
$ echo $?
```

### What You Should See

```
$ sbcl --script lwc.lisp radiogram.txt cafe.txt photos nosuch.txt packing-list.txt
       4      21     108 radiogram.txt
lwc: cafe.txt: :UTF-8 stream decoding error on
               #<SB-SYS:FD-STREAM for "file /home/you/cli/cafe.txt" {1202F6B023}>:

                 the octet sequence #(233 32 111) cannot be decoded.
lwc: photos: couldn't read from #<SB-SYS:FD-STREAM for "file /home/you/cli/photos" {1202F6C213}>:
               Is a directory
lwc: nosuch.txt: The file #P"/home/you/cli/nosuch.txt" does not exist:
                   No such file or directory
       4       9      66 packing-list.txt
       8      30     174 total
$ echo $?
1
```

`count-file` opens and counts one file inside `handler-case`.  If anything signals an error, the handler complains, naming the file, and returns `NIL` instead of a list of counts; `main` takes that `NIL` as a failure, sets `status`, and moves on.  The message is the condition's own report, so you don't have to work out what to say for each kind of error yourself.  The `probe-file` check from the last exercise isn't needed any more: a missing file is just one more error that `handler-case` catches.

The reports come straight from SBCL, so their wording, the folders in them, and the numbers in curly braces will be different on your computer, and in other implementations.  Even the folder case varies: the Standard doesn't say what opening a folder as a file should do.

In Exercise 1.19.6, you learned to handle the problems you expect, by name, and let the others go.  The top level is the exception.  There's no debugger waiting above it, so a handler for `error` is the last chance to say something useful, and because it prints the report, it doesn't hide a mistake in your own code, either.

Don't go as far as `condition`, though.  When you press Control-C, SBCL signals a condition that isn't an `error`, and catching that would make your program impossible to stop.  The counting of standard input isn't protected yet, either; in Exercise 1.23.8, an options library will take over the top level of the program, and handle the rest.

### Your Own Utility

Find the operations in your utility that can fail on bad input, and wrap each one in `handler-case` at the level where your program can report the problem and carry on.  Try it on a folder, a missing file, and a file in an encoding it doesn't expect.

<ul class="pager">
  <li class="previous"><a href="/book/1-23-04-exit-codes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-23-06-scripts-quicklisp/">Next &raquo;</a><li>
</ul>
