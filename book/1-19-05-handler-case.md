<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">HANDLER-CASE, Revisited</li>
</ol>

## Exercise 1.19.5

# HANDLER-CASE, Revisited

In Exercise 1.3.16, you used `handler-case` to handle one kind of error.  It can handle as many as you like.  It looks a little like `typecase`, and it's the type of the condition that decides which clause to run.

### In the REPL

```lisp
(defun portion (text)
  (handler-case (/ 100 (parse-integer text))
    (parse-error () :not-a-number)
    (division-by-zero () :nobody-to-feed)
    (error () :something-else)))

(portion "8")

(portion "eight")

(portion "0")

(portion 8)

(defun careless-portion (text)
  (handler-case (/ 100 (parse-integer text))
    (error () :something-else)
    (parse-error () :not-a-number)))

(careless-portion "eight")

(handler-case (progn
                (format t "Walking.~%")
                (error "Lost the ~A." "trail")
                (format t "Arriving.~%"))
  (error (condition)
    (format t "Stopped: ~A~%" condition)
    :camped))

(handler-case (parse-integer "42 days" :junk-allowed t)
  (parse-error () :not-a-number)
  (:no-error (number position)
    (list :number number :stopped-at position)))
```

### What You Should See

```lisp
* (defun portion (text)
    (handler-case (/ 100 (parse-integer text))
      (parse-error () :not-a-number)
      (division-by-zero () :nobody-to-feed)
      (error () :something-else)))
PORTION

* (portion "8")
25/2

* (portion "eight")
:NOT-A-NUMBER

* (portion "0")
:NOBODY-TO-FEED

* (portion 8)
:SOMETHING-ELSE

* (defun careless-portion (text)
    (handler-case (/ 100 (parse-integer text))
      (error () :something-else)
      (parse-error () :not-a-number)))
CARELESS-PORTION

* (careless-portion "eight")
:SOMETHING-ELSE

* (handler-case (progn
                  (format t "Walking.~%")
                  (error "Lost the ~A." "trail")
                  (format t "Arriving.~%"))
    (error (condition)
      (format t "Stopped: ~A~%" condition)
      :camped))
Walking.
Stopped: Lost the trail.
:CAMPED

* (handler-case (parse-integer "42 days" :junk-allowed t)
    (parse-error () :not-a-number)
    (:no-error (number position)
      (list :number number :stopped-at position)))
(:NUMBER 42 :STOPPED-AT 2)
```

Each clause has a type, a list with at most one variable, and a body.  `handler-case` tries the clauses in order, and runs the first one whose type matches.  In `(portion 8)`, `parse-integer` was given a number instead of a string.  That's neither a `PARSE-ERROR` nor a `DIVISION-BY-ZERO`, so the clause for `error` caught it.

The order matters, just as it did with `typecase` in Exercise 1.13.15.  `careless-portion` asks about `error` first.  A `PARSE-ERROR` is an error, so the first clause always wins, and the second can never run.  Put the most specific types first.

The next form shows what happens to the work that was going on.  "Arriving." was never printed.  By the time a clause runs, `handler-case` has already abandoned the form it was protecting, and there's no way to go back into it.  This is called *unwinding*, and most of the time, it's what you want.  When it isn't, there's `handler-bind`, in Exercise 1.19.9.

If you put a variable in the list, it's bound to the condition object, so you can print its report.  A `:no-error` clause, which goes last, runs only when nothing went wrong, and it receives all of the values that the form returned.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-04-assert-places/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-06-what-to-catch/">Next &raquo;</a><li>
</ul>
