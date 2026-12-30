<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Conditions as Structure</li>
</ol>

## Exercise 2.3.11

# Conditions as Structure


The condition system from Chapter 1.19 is structured control too.  `handler-case` is a block with several ways out: its body runs as a sequence, and if a condition is signalled inside it, control leaves the body for the clause that names the kind of condition, and the clause's value becomes the value of the whole form.  Like `return-from` and `throw`, the exit goes outwards, unwinding through every `unwind-protect` on the way, and lands at the end of a structure that's still running.

Restarts go the other way.  `restart-case` offers named ways to carry on, set up by the code that knows how, and a handler further out can choose one with `invoke-restart`.  The choice is made outside, but the way back in is one the structure itself offered, so it still has one way in and one way out.

### In the REPL

```lisp
(defun read-gauge (name readings)
  "Return the reading for NAME in READINGS, a property list.  Signal an
error for a missing gauge, offering a restart that uses another value."
  (restart-case
      (or (getf readings name)
          (error "No gauge named ~S." name))
    (use-value (value)
      :report "Use another reading."
      value)))

(defun check-gauges (readings)
  "Return the fuel and air READINGS, or a keyword that says what went wrong."
  (handler-case
      (list (read-gauge :fuel readings)
            (/ 100 (read-gauge :air readings)))
    (division-by-zero () :no-air)
    (error (condition) (list :failed (princ-to-string condition)))))

(check-gauges '(:fuel 55 :air 20))

(check-gauges '(:fuel 55 :air 0))

(check-gauges '(:fuel 55))

(handler-bind ((error (lambda (condition)
                        (declare (ignore condition))
                        (invoke-restart 'use-value 50))))
  (list (read-gauge :fuel '(:fuel 55))
        (read-gauge :air '(:fuel 55))))
```

### What You Should See

```lisp
* (defun read-gauge (name readings)
    "Return the reading for NAME in READINGS, a property list.  Signal an
error for a missing gauge, offering a restart that uses another value."
    (restart-case
        (or (getf readings name)
            (error "No gauge named ~S." name))
      (use-value (value)
        :report "Use another reading."
        value)))
READ-GAUGE

* (defun check-gauges (readings)
    "Return the fuel and air READINGS, or a keyword that says what went wrong."
    (handler-case
        (list (read-gauge :fuel readings)
              (/ 100 (read-gauge :air readings)))
      (division-by-zero () :no-air)
      (error (condition) (list :failed (princ-to-string condition)))))
CHECK-GAUGES

* (check-gauges '(:fuel 55 :air 20))
(55 5)

* (check-gauges '(:fuel 55 :air 0))
:NO-AIR

* (check-gauges '(:fuel 55))
(:FAILED "No gauge named :AIR.")

* (handler-bind ((error (lambda (condition)
                          (declare (ignore condition))
                          (invoke-restart 'use-value 50))))
    (list (read-gauge :fuel '(:fuel 55))
          (read-gauge :air '(:fuel 55))))
(55 50)
```

`check-gauges` has three ways out: the body's value, `:no-air` when the air reading is zero, and a list that describes any other error.  Which one you get depends on what happened inside, but each is an exit from the same structure, to the same place.  The first clause that matches the condition's type wins, so the specific `division-by-zero` comes before the general `error`.

The last example calls `read-gauge` without `check-gauges` around it, because handlers are tried from the innermost out, and the `error` clause in `check-gauges` would take the error before any handler outside it saw it.  Here the only handler is the `handler-bind`, which runs its function without unwinding.  The function chooses the `use-value` restart, so `read-gauge` returns 50 for the missing air gauge, and the computation carries on as if the reading had been there.

Seen this way, the condition system is the structured answer to the oldest use of `GOTO`: jumping to the error routine.  The error routine is still there, but it's reached by naming a kind of problem, not a line, and it always leads back to the end of a structure that was waiting for it.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-10-catch-throw/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-12-invariants/">Next &raquo;</a><li>
</ul>
