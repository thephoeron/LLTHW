<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Comments That Help</li>
</ol>

## Exercise 1.24.1

# Comments That Help

The Style Guide in Exercise 1.1.7 told you how to write comments: how many semicolons to use, and where.  It said less about what to put in them.  That's the hard part, because a comment is the one thing in your program that Lisp never checks.  If your code is wrong, you'll find out sooner or later.  If a comment is wrong, only a reader will find out, and it'll probably be you.

Here's the same function three times.  It turns days into *sols*, which is what you call days if you live on Mars.

### In the REPL

```lisp
(defun convert (x)
  ;; Multiply x by 86400, and divide it by 88775.
  (/ (* x 86400) 88775))

(defun days-to-sols (days)
  ;; A sol is about 40 minutes longer than a day: 88,775 seconds.
  (/ (* days 86400) 88775))

(defconstant +seconds-per-day+ 86400)

(defconstant +seconds-per-sol+ 88775)

(defun days-to-sols (days)
  (/ (* days +seconds-per-day+) +seconds-per-sol+))

(round (days-to-sols 687))

(list 'peewee #| 'kip |# 'oscar)

(list 'peewee #+(or) (error "Kip did it.") 'oscar)

(read-from-string "(list 'peewee 'oscar ; 'kip)")
```

### What You Should See

```lisp
* (defun convert (x)
    ;; Multiply x by 86400, and divide it by 88775.
    (/ (* x 86400) 88775))
CONVERT

* (defun days-to-sols (days)
    ;; A sol is about 40 minutes longer than a day: 88,775 seconds.
    (/ (* days 86400) 88775))
DAYS-TO-SOLS

* (defconstant +seconds-per-day+ 86400)
+SECONDS-PER-DAY+

* (defconstant +seconds-per-sol+ 88775)
+SECONDS-PER-SOL+

* (defun days-to-sols (days)
    (/ (* days +seconds-per-day+) +seconds-per-sol+))
DAYS-TO-SOLS

* (round (days-to-sols 687))
669
-1347/3551

* (list 'peewee #| 'kip |# 'oscar)
(PEEWEE OSCAR)

* (list 'peewee #+(or) (error "Kip did it.") 'oscar)
(PEEWEE OSCAR)

* (read-from-string "(list 'peewee 'oscar ; 'kip)")
;; Error (END-OF-FILE): end of file on #<SB-IMPL::STRING-INPUT-STREAM {120311B9F3}>
```

The first comment is no use to anyone.  It says what the code does, and the code had already said that.  Worse, there are now two places to change if the numbers change, and one of them will be forgotten.

The second comment tells you something that the code can't: where the numbers come from, and why there are two of them.  That's what comments are for.  Write down *why* you did it this way, what you tried that didn't work, and anything that would surprise a stranger.

The third version doesn't have a comment, because it doesn't need one.  The names say it all, and unlike a comment, a name is used by the program, so it's much harder for it to go out of date.  Whenever you're about to explain a piece of code, see first if a better name would do it for you.

You can also use comments to hide code for a while.  `#|` and `|#` hide everything between them, even part of a line, and you can put one pair inside another.  `#+(or)` hides exactly one form, however long it is.  It's the reader conditional that you'll see again in Exercise 1.24.10, with a condition that's never true.

The last form is the counterexample.  A semicolon hides everything to the end of the line, including the parenthesis that you still needed, so the reader got to the end of the text, and was still waiting for it.  And don't hide old code for long.  Nobody will ever dare to delete it, and nobody will remember what it was for.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-00-documentation-introspection/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-02-docstrings/">Next &raquo;</a><li>
</ul>
