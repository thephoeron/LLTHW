<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Pretty Printing</li>
</ol>

## Exercise 1.2.19

# Pretty Printing

You may or may not have noticed already that Lisp has a way to print Lisp code formatted so that it's more straightforward to read: the *pretty printer*.  Whenever it can, the pretty printer prints a form on one line; if the form doesn't fit within the margins, it breaks it up into multiple lines and indents them.

To see the pretty printer in action, you'll need some pretty ugly code.  Normally you would never write Lisp this way---but it shows you how Lisp can take badly formatted code and give you something better.

### In the REPL

In this case, type out this example all on one line in the REPL before you press <kbd>Enter</kbd>.

```lisp
(pprint '(defun suit-check (helmet air radio) "Report on Oscar's systems." (let ((sealed t) (bottles 2) (channel 1)) (values (list helmet air radio) (list sealed bottles channel)))))
```

### What You Should See

```lisp
* (pprint '(defun suit-check (helmet air radio) "Report on Oscar's systems." (let ((sealed t) (bottles 2) (channel 1)) (values (list helmet air radio) (list sealed bottles channel)))))

(DEFUN SUIT-CHECK (HELMET AIR RADIO)
  "Report on Oscar's systems."
  (LET ((SEALED T) (BOTTLES 2) (CHANNEL 1))
    (VALUES (LIST HELMET AIR RADIO) (LIST SEALED BOTTLES CHANNEL))))
```

Remember how quoting was introduced in the Common Lisp Bootcamp chapter?  It turns Lisp code into data, so the function definition above is never evaluated by Lisp.  It's *read*, but not *eval*'d.  Otherwise, don't worry too much about the function definition for now.  It's just illustrative, to show how the pretty printer splits a long line into multiple lines.

Notice, too, that nothing is printed after the pretty-printed code.  Like `print`, `pprint` starts with a newline; but unlike the other printing functions, it returns no values at all, like `(values)` in Exercise 1.1.3, so the REPL has nothing to print.

Now, if you *didn't* quote the above function definition, it *would* be evaluated, and then you'd be pretty-printing the value it returned instead of the code.  Not very useful in this case---but say you wanted to pretty-print the *result* of a loop that collects a whole lot of data?  It would be useful then.

Lisp's pretty-printing facilities are pretty complex, and that's to say nothing of pretty-printing with `format`.  Throughout this book, you'll see more ways to take advantage of the pretty printer along the way.  But that's all for Chapter 1.2!

<ul class="pager">
  <li class="previous"><a href="/book/1-02-18-prompting-users/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-0-getting-input-from-users/">Next &raquo;</a><li>
</ul>
