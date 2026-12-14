<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">File Streams</li>
</ol>

# Exercise 1.2.16

## Exercise 1.2.16

# File Streams

To read from and write to files on your computer with Lisp, you create a *file stream* object.  While similar in principle to string streams, there's stuff you can do with file streams that you can't do with string streams.

Like with string streams, you can create file streams manually, with `open`.  But for now let's look at the simplest use-case: creating a file using the `with-open-file` macro and putting some text in it, then reading that text back using the same macro and printing it at the REPL.  The text is the pre-flight checklist for Kip's space suit, Oscar.

### In the REPL

```lisp
(with-open-file (s "oscar.txt" :direction :output
                               :if-does-not-exist :create
                               :if-exists :supersede)
  (format s "Helmet: sealed~%Air: two bottles~%Radio: on~%"))

(with-open-file (s "oscar.txt" :direction :input)
  (format t "~&;;; ~A" (read-line s)))

(with-open-file (s "oscar.txt" :direction :input)
  (do ((line (read-line s nil 'eof) (read-line s nil 'eof)))
      ((eq line 'eof) "Oscar is ready.")
    (format t "~&;;; ~A~%" line)))
```

### What You Should See

```lisp
* (with-open-file (s "oscar.txt" :direction :output
                                 :if-does-not-exist :create
                                 :if-exists :supersede)
    (format s "Helmet: sealed~%Air: two bottles~%Radio: on~%"))
NIL

* (with-open-file (s "oscar.txt" :direction :input)
    (format t "~&;;; ~A" (read-line s)))
;;; Helmet: sealed
NIL

* (with-open-file (s "oscar.txt" :direction :input)
    (do ((line (read-line s nil 'eof) (read-line s nil 'eof)))
        ((eq line 'eof) "Oscar is ready.")
      (format t "~&;;; ~A~%" line)))
;;; Helmet: sealed
;;; Air: two bottles
;;; Radio: on
"Oscar is ready."
```

First up, you might want to take this opportunity to browse your file system and verify that the file `oscar.txt` was actually created, in the folder you started Lisp from---the one `(truename ".")` returned in Exercise 1.2.14.  You should be able to open it with any text editor you want and see what you wrote to it.  Cool, eh?  Any time you're at the REPL and want to make a note of something, you can use this code to leave yourself a reminder.

The first form opens the file for output, creating it if it doesn't exist, and replacing it if it does.  The second reads just the first line back with `read-line`.  The third reads every line, using a `do` loop: don't worry too much about `do` yet, but for now all you need to know is that it iterates over the lines in the file until `read-line` reaches the end of the file.  The arguments `nil 'eof` tell `read-line` not to signal an error at the end of the file, but to return the symbol `eof` instead, which is how the loop knows to stop.  Once it does, the loop returns whatever you asked for---which in this case is just a string.

As we said above, you can create either an input or output file stream using the function `open`; but if you do it manually, you have to remember to close it as soon as you've finished writing to it or reading from it.  The `with-open-file` macro opens and closes the file for you, and gives you a stream to work with in its body, even if an error happens inside it.  It's much more convenient and better reflects the Lisp Way.  You can also open a file for both input and output, with `:direction :io`, which gives you a bi-directional file stream.

In the next exercise, we'll be dipping our toes into *binary streams*.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-15-streams/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-17-binary-streams/">Next &raquo;</a><li>
</ul>
