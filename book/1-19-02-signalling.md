<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">SIGNAL, WARN, ERROR, and CERROR</li>
</ol>

## Exercise 1.19.2

# SIGNAL, WARN, ERROR, and CERROR

To *signal* a condition is to announce it, and give the rest of the program a chance to respond.  There are four functions for that.  They all announce the condition in the same way, and the difference between them is what happens when nobody responds.

### In the REPL

```lisp
(signal "Stobor sighted near ~A." "the creek")

(warn "Stobor sighted near ~A." "the creek")

(error "Stobor sighted near ~A." "the creek")

(error 'type-error :datum "three" :expected-type 'integer)

(signal 'division-by-zero)

(defun fill-canteen (litres)
  (when (> litres 2)
    (cerror "Fill it with 2 litres instead."
            "A canteen can't hold ~D litres." litres))
  (min litres 2))

(fill-canteen 1)

(fill-canteen 3)

(warn 'division-by-zero)
```

### What You Should See

```lisp
* (signal "Stobor sighted near ~A." "the creek")
NIL

* (warn "Stobor sighted near ~A." "the creek")
WARNING: Stobor sighted near the creek.
NIL

* (error "Stobor sighted near ~A." "the creek")
;; Error (SIMPLE-ERROR): Stobor sighted near the creek.

* (error 'type-error :datum "three" :expected-type 'integer)
;; Error (TYPE-ERROR): The value "three" is not of type INTEGER

* (signal 'division-by-zero)
NIL

* (defun fill-canteen (litres)
    (when (> litres 2)
      (cerror "Fill it with 2 litres instead."
              "A canteen can't hold ~D litres." litres))
    (min litres 2))
FILL-CANTEEN

* (fill-canteen 1)
1

* (fill-canteen 3)
;; Error (SIMPLE-ERROR): A canteen can't hold 3 litres.

* (warn 'division-by-zero)
;; Error (TYPE-ERROR): DIVISION-BY-ZERO does not designate a WARNING class
```

Nobody was listening for any of these conditions, so you saw what each function does on its own:

* `signal` returns `NIL`, and your program carries on as if nothing had happened.
* `warn` prints a warning, returns `NIL`, and your program carries on.
* `error` puts you in the debugger, and never returns.
* `cerror`, which signals a *continuable* error, puts you in the debugger too, but adds a `CONTINUE` restart.  Its first argument describes what will happen if you choose it.

Try the call to `(fill-canteen 3)` again, and choose `CONTINUE` instead of `ABORT`.  `cerror` returns, the function carries on with its next form, and you get your 2 litres.

You can pass any of the four a control string and its arguments, as you do with `format`, or the name of a condition type and its initargs, which are handed on to `make-condition`.  You can also pass a condition that you've already made.

Look again at `(signal 'division-by-zero)`.  It's a real error condition, but it did nothing at all.  Whether a condition stops your program depends on the function that signals it, not only on its type, so signal your errors with `error`.  The last form is the counterexample for `warn`, which is stricter than the others: it only accepts conditions that are warnings, and signals a `TYPE-ERROR` for anything else.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-01-conditions-errors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-03-assert/">Next &raquo;</a><li>
</ul>
