<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">More Printing</li>
</ol>

## Exercise 1.2.9

# More Printing

As you saw in the previous exercise, Common Lisp has a lot of functions for printing, including one named `print`, which you'll see in this exercise.  You'll also see how the same output can be produced with `write`, so you can get a feel for how a general interface is specialized---a common development pattern in Common Lisp.

`print` works exactly as you would expect a print function to work.  You pass it an object to print and, optionally, a stream to print it to.  It prints a newline, then the object, then a space---and it prints the object *readably*, in other words, in a format suitable to be read by the Lisp reader, escaping special characters.

### In the REPL

```lisp
(print "hello, Mother Thing!")

(print "hello again, Mother Thing!" t)

(print "hello, Mother Thing, are you there?" nil)

(progn (terpri)
       (write "hello, Mother Thing!" :escape t)
       (write-char #\Space))
```

### What You Should See

```lisp
* (print "hello, Mother Thing!")

"hello, Mother Thing!"
"hello, Mother Thing!"

* (print "hello again, Mother Thing!" t)

"hello again, Mother Thing!"
"hello again, Mother Thing!"

* (print "hello, Mother Thing, are you there?" nil)

"hello, Mother Thing, are you there?"
"hello, Mother Thing, are you there?"

* (progn (terpri)
         (write "hello, Mother Thing!" :escape t)
         (write-char #\Space))

"hello, Mother Thing!"
#\ 
```

There are a few new things here, which we can go over quickly for now.  They will be explained in more detail later.

First, notice that `print` takes an optional second argument: the *stream* you want to print the object to.  It is a *stream designator*, which means it can be a stream itself, or one of two symbols that stand for a stream: `nil` stands for `*standard-output*`, and `t` stands for `*terminal-io*`, the stream connected to the user's terminal.  If you leave the second argument out, `print` uses `*standard-output*`, so the first line of code does the same as the third.  At the REPL, `*standard-output*` and `*terminal-io*` usually lead to the same place, so the second line looks the same too.

`progn`, one of the special operators, tells Lisp to evaluate each expression in its body sequentially, in the order they appear, and returns the value of the last one.

`terpri` stands for "terminate print line".  It sends a newline character to a stream.  It seems slightly illogical to use it at the *beginning* of a printing sequence, but that is how the Standard defines `print`: a newline, the object, then a space.

The `:escape` keyword parameter tells `write` whether what it prints should be escaped so the Lisp reader could read it back; `print` always sets it to `t`.  Lastly, there is `write-char`, which is like `write`, but only prints a single character object to a stream.

Everything make sense?

A little word on the last example---notice how the return value of the whole `progn` form is different from `print`?  The `progn` returns the value of the last form in its body, and in this case, `write-char` is the last form, so *its* return value, `#\Space`, is what the REPL prints.  `print`, like `write`, returns the object it printed.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-08-printing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-10-prin1/">Next &raquo;</a><li>
</ul>
