<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">A Breakpoint from Inside</li>
</ol>

## Extra Credit Exercise 2.23.19

# A Breakpoint from Inside


A debugger is a reflective program.  It stops another program partway, shows its variables, lets them be changed, and continues it, or continues it with a different value, which are exactly the things a reflective procedure receives: the environment of the call and the continuation waiting for its value.  Common Lisp's debugger does them with the implementation's help, from outside the program; in the tower, a program can do them to itself.

`variables` is one more primitive, an ordinary function, which lists the local variables of an environment with their values.  `stop` is a reflective procedure that shows them, keeps the continuation in a variable of level 1, `held`, where the program can't see it, and returns, which ends the run at level 1.  Calling `held` later, from level 1, resumes the stopped program with whatever value is given, as Common Lisp's debugger resumes with the `use-value` restart.

Create `breakpoint.lisp`:

```lisp
;;;; breakpoint.lisp --- a breakpoint, written in the little Lisp

(push (cons 'variables (lambda (env)
                         (loop for frame in (env-frames env)
                               append (loop for (name . value) in frame
                                            collect (list name value)))))
      *primitives*)

(defparameter *breakpoint*
  '(define stop
     (reflective (operands env k)
       (set! held k)
       (show (variables env))
       'stopped))
  "STOP, a breakpoint, as a definition in the little Lisp.")
```

### In the REPL

```lisp
(load "tower.lisp")

(load "breakpoint.lisp")

(reset-tower)

(run '(define held nil) 1)

(run *breakpoint*)

(run '(define tab
        (lambda (drinks total)
          (if (null drinks)
              total
              (tab (rest drinks) (+ total (if (= (first drinks) 0) (stop) (first drinks))))))))

(run '(tab (list 3 4 0 5) 0))

(run '(held 2) 1)

(run '(held 10) 1)

(run 'held)
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (load "breakpoint.lisp")
T

* (reset-tower)
#()

* (run '(define held nil) 1)
HELD

* (run *breakpoint*)
STOP

* (run '(define tab
          (lambda (drinks total)
            (if (null drinks)
                total
                (tab (rest drinks) (+ total (if (= (first drinks) 0) (stop) (first drinks))))))))
TAB

* (run '(tab (list 3 4 0 5) 0))
((DRINKS (0 5)) (TOTAL 7))
;; level 1: STOPPED
STOPPED

* (run '(held 2) 1)
14

* (run '(held 10) 1)
22

* (run 'held)
;; Error (SIMPLE-ERROR): The variable HELD is unbound at level 0.
```

The program stopped at the drink priced 0, and showed its variables: the drinks still to come, and the total so far, 7.  The run ended there, with level 1 reporting `stopped`.  Resuming from level 1 with 2 put 2 where the call to `stop` was, and the program finished the tab, 14; resuming again, with 10, went back to the same point in the same computation and finished it differently, 22, as Exercise 2.23.6's `again` did.

The program at level 0 couldn't see `held`, since it's a variable of level 1, so it couldn't resume itself: the debugger's state belongs to the debugger.  That's the tower's answer to a question every debugger has to settle somehow, where the debugger's own variables live so that the program it's debugging can't disturb them, and it's the same answer Exercise 2.23.11 gave for the interpreter's state.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-18-equivalence/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-20-elsewhere/">Next &raquo;</a><li>
</ul>
