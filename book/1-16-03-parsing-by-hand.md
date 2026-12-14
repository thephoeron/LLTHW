<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Parsing Arguments by Hand</li>
</ol>

## Exercise 1.16.3

# Parsing Arguments by Hand

It's time to start on `lwc`.  Like the Unix `wc` utility, it counts the lines, words, and characters in each file you name, and prints a total when there's more than one.  Its *options* are arguments that start with a dash: `-l` counts only lines, `-w` only words, and `-c` only characters.  Any other argument is a file name, and with no file names at all, `lwc` counts whatever arrives on its standard input, so you can send it the output of another program.

You already know everything you need to write it.  `count-stream` reads a stream one line at a time with the `do` loop from Exercise 1.2.16, and splits each line into words with `split-string` from Exercise 1.3.10, after `substitute`, from Exercise 1.3.11, has turned tabs into spaces.  `parse-arguments` walks the arguments with `dolist`, and sorts them with `cond` and `string=` from Chapter 1.15.

### In the File

In your `cli` folder, create two files to count.  `radiogram.txt`:

```
To Don Harvey.
Come home to Mars at once.
Your passage is booked on the next ship.
Love, Mother and Father.
```

And `packing-list.txt`, where the gap after `Spacesuit` is a single tab, and the third line is empty:

```
Spacesuit	(rented)
Two  shirts,  one jacket.

Letters for Isobel.
```

<!-- To be verified by the author (2026-12-11): Don Harvey, his parents on Mars, and Isobel are from Between Planets as Claude recalls it, and have not been checked against the book. -->

Then create `lwc.lisp`:

```lisp
(require :asdf)

;;; Counting

(defun split-string (string delimiter)
  (let ((end (position delimiter string)))
    (if end
        (cons (subseq string 0 end)
              (split-string (subseq string (1+ end)) delimiter))
        (list string))))

(defun split-words (line)
  (remove "" (split-string (substitute #\Space #\Tab line) #\Space)
          :test #'string=))

(defun count-stream (stream)
  (let ((lines 0) (words 0) (chars 0))
    (do ((line (read-line stream nil) (read-line stream nil)))
        ((null line) (list lines words chars))
      (incf lines)
      (incf words (length (split-words line)))
      (incf chars (1+ (length line))))))

;;; The Command-Line

(defun option-p (argument)
  (and (> (length argument) 1)
       (char= (char argument 0) #\-)))

(defun parse-arguments (arguments)
  (let ((flags '()) (files '()))
    (dolist (argument arguments)
      (cond ((string= argument "-l") (push :lines flags))
            ((string= argument "-w") (push :words flags))
            ((string= argument "-c") (push :chars flags))
            ((option-p argument) (error "Unknown option: ~A" argument))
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
         (total (list 0 0 0)))
    (if files
        (dolist (file files)
          (let ((counts (with-open-file (stream file)
                          (count-stream stream))))
            (print-counts counts flags file)
            (setf total (mapcar #'+ total counts))))
        (print-counts (count-stream *standard-input*) flags ""))
    (when (> (length files) 1)
      (print-counts total flags "total"))))

(main (uiop:command-line-arguments))
```

### On the Command Line

```
$ sbcl --script lwc.lisp radiogram.txt
$ sbcl --script lwc.lisp -l -w radiogram.txt packing-list.txt
$ cat radiogram.txt | sbcl --script lwc.lisp -c
```

### What You Should See

```
$ sbcl --script lwc.lisp radiogram.txt
       4      21     108 radiogram.txt
$ sbcl --script lwc.lisp -l -w radiogram.txt packing-list.txt
       4      21 radiogram.txt
       4       9 packing-list.txt
       8      30 total
$ cat radiogram.txt | sbcl --script lwc.lisp -c
     108 
```

`parse-arguments` returns a list of two lists: the counts you asked for, and the files to count.  It pushes each one onto its list as it finds it, then reverses the files to put them back in the order you gave them; with no options at all, you get every count.  `print-counts` always prints the counts in the same order, however you gave the options, and `main` adds each file's counts to the total with `mapcar` and `+`.  The `~8D` directive in `format` prints an integer right-aligned in a column eight characters wide, which lines the numbers up; you'll learn the rest of `format`'s directives in Chapter 1.19.

The `|` in the last command is a *pipe*: it connects `cat`'s standard output to `lwc`'s standard input, so `lwc` counts the file without knowing its name.  On Windows, use `type` in place of `cat`, or `Get-Content` in PowerShell.

The counts agree with `wc`, with one difference you may notice: `lwc` counts a newline at the end of every line, even the last line of a file that doesn't end with one.  And there's a bigger difference: `wc -lw` combines two options in one argument, but `lwc -lw` stops with an error, because `-lw` isn't one of the strings `parse-arguments` knows.  Try it; you'll handle errors like that properly in the next two exercises.

### Your Own Utility

Write the first version of your utility as a script, with its own `parse-arguments`.  Give it at least two options, and make it do something sensible when you give it no arguments at all.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-02-reading-command-line/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-04-exit-codes/">Next &raquo;</a><li>
</ul>
