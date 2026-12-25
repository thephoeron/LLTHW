<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Whether a Program Halts</li>
</ol>

## Exercise 2.23.17

# Whether a Program Halts


Exercise 2.23.14 checked programs before they ran, and stopped short of the question everyone would most like a check to answer: will this program finish?  Alan Turing showed in 1936 that no program can answer it for every program, and the proof is short enough to run.

Suppose `halts?` is a procedure that takes a procedure and arguments, and returns true if calling the procedure on them would finish, and false if it would run for ever.  Write `trouble`, a procedure that asks `halts?` about itself, and does the opposite: if `halts?` says `trouble` finishes, it runs for ever, and if `halts?` says it doesn't, it finishes at once.  Whatever `halts?` answers about `trouble` is wrong.  So no `halts?` can be right about every procedure, however it's written, and that includes a `halts?` written at any level of the tower, looking at its operands, its environment and its continuation: reflection gives a program more to look at, not a way out of the argument.

What can be written is a checker with a limit: run the procedure for at most `*patience*` steps, and say it halts if it finished, and not if it didn't.  It's a control primitive, running the procedure with a deadline that's never later than any deadline already in force, so that a checker inside a checker can't outlast the one outside it.  It's often useful, and it's wrong in both of the ways it can be: about procedures that would finish, given more time, and about `trouble`.

Create `limits.lisp`:

```lisp
;;;; limits.lisp --- a halting checker with a limit, and what it gets wrong

(defparameter *patience* 1000
  "How many steps HALTS? lets a procedure run before deciding it never stops.")

(push (cons 'halts? (make-control :function
                                  (lambda (args env k)
                                    (funcall k (let ((*deadline* (min (or *deadline* most-positive-fixnum)
                                                                      (+ *steps* *patience*))))
                                                 (handler-case (progn (apply-procedure (first args) (rest args)
                                                                                       env #'identity)
                                                                      t)
                                                   (out-of-fuel () nil)))))))
      *primitives*)
```

### In the REPL

```lisp
(load "tower.lisp")

(load "language.lisp")

(load "limits.lisp")

(tower
  (define forever (lambda () (forever)))
  (list (halts? (lambda () 'done)) (halts? forever)))

(tower
  (define countdown (lambda (n) (if (= n 0) 'done (countdown (- n 1)))))
  (list (halts? countdown 10) (halts? countdown 1000) (countdown 1000)))

(tower
  (define forever (lambda () (forever)))
  (define trouble (lambda () (if (halts? trouble) (forever) 'done)))
  (list (halts? trouble) (trouble)))

(tower (:fuel 100000)
  (define forever (lambda () (forever)))
  (define optimist (lambda (procedure) t))
  (define trouble (lambda () (if (optimist trouble) (forever) 'done)))
  (list (optimist trouble) (trouble)))
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (load "language.lisp")
T

* (load "limits.lisp")
T

* (tower
    (define forever (lambda () (forever)))
    (list (halts? (lambda () 'done)) (halts? forever)))
(T NIL)
1012

* (tower
    (define countdown (lambda (n) (if (= n 0) 'done (countdown (- n 1)))))
    (list (halts? countdown 10) (halts? countdown 1000) (countdown 1000)))
(T NIL DONE)
12138

* (tower
    (define forever (lambda () (forever)))
    (define trouble (lambda () (if (halts? trouble) (forever) 'done)))
    (list (halts? trouble) (trouble)))
(NIL DONE)
2518

* (tower (:fuel 100000)
    (define forever (lambda () (forever)))
    (define optimist (lambda (procedure) t))
    (define trouble (lambda () (if (optimist trouble) (forever) 'done)))
    (list (optimist trouble) (trouble)))
:OUT-OF-FUEL
100001
```

The checker was right about the simple cases, and wrong about `countdown` from 1000, which needs more than a thousand steps: it said the procedure doesn't halt, and the procedure, run without a limit, halted.  More patience would fix that case, and fail on the next longer one.

`trouble` defeated it in the way the argument says.  The checker said `trouble` doesn't halt, because `trouble` spent its steps asking the checker about itself, which asked again, until the deadline ran out; then `trouble`, run directly, asked the checker, was told it doesn't halt, and halted.  With `optimist`, a checker that always says yes, `trouble` did the opposite and ran for ever, stopped only by the tower's own fuel.  No third checker does better against its own `trouble`, since `trouble` is written from the checker, whichever checker it is.

The fuel is the tower's honest answer to the question.  It can't know whether a program will stop, so it decides how long it's willing to wait, and says which happened: a value, or `:out-of-fuel`.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-16-collapse/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-18-equivalence/">Next &raquo;</a><li>
</ul>
