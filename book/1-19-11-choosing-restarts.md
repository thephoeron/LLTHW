<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Choosing a Restart from Code</li>
</ol>

## Exercise 1.19.11

# Choosing a Restart from Code

In Exercise 1.3.4, you chose restarts by hand, in the debugger.  A handler can choose one, too.  It runs while the program is still stopped at the problem, so the restarts are all still there.  When it picks one, the program carries on, and nobody has to be sitting at the keyboard.

### In the REPL

```lisp
(handler-bind ((unbound-variable (lambda (condition)
                                   (use-value 10 condition))))
  (+ *rations* 1))

(defun pack-weight (kilograms)
  (check-type kilograms (integer 0 *))
  kilograms)

(handler-bind ((type-error (lambda (condition)
                             (store-value 12 condition))))
  (pack-weight "heavy"))

(defun fill-canteen (litres)
  (when (> litres 2)
    (cerror "Fill it with 2 litres instead."
            "A canteen can't hold ~D litres." litres))
  (min litres 2))

(handler-bind ((error #'continue))
  (fill-canteen 3))

(handler-bind ((error (lambda (condition)
                        (let ((restart (find-restart 'continue condition)))
                          (when restart
                            (format t "Carrying on: ~A~%" restart)
                            (invoke-restart restart))))))
  (fill-canteen 3))

(block looking
  (handler-bind ((error (lambda (condition)
                          (return-from looking
                            (restart-name
                             (first (compute-restarts condition)))))))
    (fill-canteen 3)))

(handler-bind ((error #'continue))
  (error "There's no way across."))
```

### What You Should See

```lisp
* (handler-bind ((unbound-variable (lambda (condition)
                                     (use-value 10 condition))))
    (+ *rations* 1))
11

* (defun pack-weight (kilograms)
    (check-type kilograms (integer 0 *))
    kilograms)
PACK-WEIGHT

* (handler-bind ((type-error (lambda (condition)
                               (store-value 12 condition))))
    (pack-weight "heavy"))
12

* (defun fill-canteen (litres)
    (when (> litres 2)
      (cerror "Fill it with 2 litres instead."
              "A canteen can't hold ~D litres." litres))
    (min litres 2))
FILL-CANTEEN

* (handler-bind ((error #'continue))
    (fill-canteen 3))
2

* (handler-bind ((error (lambda (condition)
                          (let ((restart (find-restart 'continue condition)))
                            (when restart
                              (format t "Carrying on: ~A~%" restart)
                              (invoke-restart restart))))))
    (fill-canteen 3))
Carrying on: Fill it with 2 litres instead.
2

* (block looking
    (handler-bind ((error (lambda (condition)
                            (return-from looking
                              (restart-name
                               (first (compute-restarts condition)))))))
      (fill-canteen 3)))
CONTINUE

* (handler-bind ((error #'continue))
    (error "There's no way across."))
;; Error (SIMPLE-ERROR): There's no way across.
```

The first handler does just what you did by hand in Exercise 1.3.4: it chooses `USE-VALUE`, and supplies `10`.  The addition finishes, and returns `11`.  Nothing had to be started again.

Five of the standard restarts have functions that find and invoke them for you.  `use-value` and `store-value` take the new value first; `continue`, `muffle-warning` and `abort` don't need one.  You can also pass each of them the condition, and then they skip any restart that belongs to a different one.  `check-type` always offers `STORE-VALUE`, and `cerror` always offers `CONTINUE`.  The Standard doesn't promise a `USE-VALUE` restart for an unbound variable, but in practice, you should find one in most Lisps.

For any other restart, there's `find-restart`, which returns a restart with the name you ask for, or `NIL`, and `invoke-restart`, which chooses it.  Printing a restart with `~A` gives you its description.  `compute-restarts` returns a list of all of them, with the innermost first, and `restart-name` tells you what each is called.

In the last form, `error` doesn't offer a way to continue.  `continue` finds nothing to invoke and returns `NIL`, so the handler returns, which means that it declined, and you end up in the debugger.  `use-value` and `store-value` would do the same.  `abort` and `muffle-warning` signal an error of their own when there's nothing to invoke, and so does `invoke-restart` when you give it a name that isn't there, so unless you're sure, look with `find-restart` first.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-10-watching/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-12-own-restarts/">Next &raquo;</a><li>
</ul>
