<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Code Placement</li>
</ol>

## Exercise 1.17.17

# Code Placement

Some code belongs outside the body of an iteration: before it starts, after it ends, or at the end of each pass.  Iterate's *code-placement* clauses let you write that code wherever it reads best in the `iter`, and move it to where it belongs.  `initially` and `finally` you know from `loop`'s prologue and epilogue in Exercise 1.16.21.  Iterate adds three more: `after-each`, `else` and `finally-protected`.

### In the REPL

```lisp
(iter (for name in '(oscar star))
      (initially (print :start))
      (print name)
      (finally (print :end)))

(with-output-to-string (*standard-output*)
  (iter (for name in '(oscar star rufo))
        (princ name)
        (after-each (princ ";"))))

(iter (for name in '(oscar star rufo))
      (when (eq name 'igli)
        (collect name)
        (else (return :no-igli))))

(block outer
  (iter (for name in '(oscar star))
        (when (eq name 'star)
          (return-from outer name))
        (finally (print :cleaned-up))))

(block outer
  (iter (for name in '(oscar star))
        (when (eq name 'star)
          (return-from outer name))
        (finally-protected (print :cleaned-up))))

(block outer
  (unwind-protect
       (return-from outer :left-early)
    (print :cleaned-up)))
```

### What You Should See

```lisp
* (iter (for name in '(oscar star))
        (initially (print :start))
        (print name)
        (finally (print :end)))

:START 
OSCAR 
STAR 
:END 
NIL

* (with-output-to-string (*standard-output*)
    (iter (for name in '(oscar star rufo))
          (princ name)
          (after-each (princ ";"))))
"OSCAR;STAR;RUFO;"

* (iter (for name in '(oscar star rufo))
        (when (eq name 'igli)
          (collect name)
          (else (return :no-igli))))
:NO-IGLI

* (block outer
    (iter (for name in '(oscar star))
          (when (eq name 'star)
            (return-from outer name))
          (finally (print :cleaned-up))))
STAR

* (block outer
    (iter (for name in '(oscar star))
          (when (eq name 'star)
            (return-from outer name))
          (finally-protected (print :cleaned-up))))

:CLEANED-UP 
STAR

* (block outer
    (unwind-protect
         (return-from outer :left-early)
      (print :cleaned-up)))

:CLEANED-UP 
:LEFT-EARLY
```

The first form prints `:START` before the first iteration and `:END` after the last, wherever you write the two clauses.  `after-each` runs its forms at the end of every pass through the body, so each name gets a semicolon after it.  The `with-output-to-string` from Chapter 1.2 binds `*standard-output*` to a string stream for a moment, so everything `princ` writes ends up in the string it returns.

`else` is the odd one out, and the name doesn't help.  Its forms run at the end of the iteration only if the `else` clause *itself* was never reached.  Put it inside a branch that might never run, and you have a way to do something when that branch was never taken.  Here, nobody is named Igli, so the `when` never succeeds, the `else` inside it is never reached, and its `return` runs at the end.  Like `finally`, it only runs when the iteration ends normally.

The last three forms are about leaving early.  In Exercise 1.11.2 you learned that `return-from` leaves a named `block` at once, from anywhere inside it.  When it leaves an `iter` that way, the iteration never ends normally, so the `finally` code in the fourth form doesn't run.  That's a problem when the `finally` code has to run, because it closes a file or releases something else you were holding.

`finally-protected` solves it: its forms run however the iteration ends, normally or by leaving early, so the fifth form prints `:CLEANED-UP`.  Iterate does this with the special operator `unwind-protect`, shown on its own in the last form.  `unwind-protect` evaluates its first form, the *protected form*, and then its other forms, the *cleanup forms*, no matter how control leaves the protected form, even with `return-from` or an error.  That's all you need to know about it for now; it's one of the tools Common Lisp gives you for dealing with errors, and you'll see it again when you learn how Lisp handles them.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-16-control-flow/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-18-named-blocks/">Next &raquo;</a><li>
</ul>
