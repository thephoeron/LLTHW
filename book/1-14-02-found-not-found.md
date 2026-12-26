<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Found, or Not Found?</li>
</ol>

## Exercise 1.14.2

# Found, or Not Found?

When `gethash` returns `NIL`, what does that mean?  The key might not be in the table.  Or it might be there, with `NIL` as its value.  Those are two different answers, and in Exercise 1.13.1 you learned that Lisp has only one false value to give them both.

That's what the second value is for.  It's true when the key was found, and false when it wasn't.  To use it, you need `multiple-value-bind`, which evaluates a form and binds a variable to each of the values it returns.

### In the REPL

```lisp
(defparameter *checks* (make-hash-table))

(setf (gethash :hatch-sealed *checks*) t)

(setf (gethash :radio-working *checks*) nil)

(gethash :radio-working *checks*)

(gethash :fuel-loaded *checks*)

(gethash :fuel-loaded *checks* :not-checked)

(gethash :radio-working *checks* :not-checked)

(gethash :fuel-loaded *checks*)

(multiple-value-bind (passed checked) (gethash :radio-working *checks*)
  (list passed checked))

(defun item-status (item)
  (multiple-value-bind (passed checked) (gethash item *checks*)
    (cond ((not checked) "Nobody has checked.")
          (passed "Go.")
          (t "No go."))))

(item-status :hatch-sealed)

(item-status :radio-working)

(item-status :fuel-loaded)
```

### What You Should See

```lisp
* (defparameter *checks* (make-hash-table))
*CHECKS*

* (setf (gethash :hatch-sealed *checks*) t)
T

* (setf (gethash :radio-working *checks*) nil)
NIL

* (gethash :radio-working *checks*)
NIL
T

* (gethash :fuel-loaded *checks*)
NIL
NIL

* (gethash :fuel-loaded *checks* :not-checked)
:NOT-CHECKED
NIL

* (gethash :radio-working *checks* :not-checked)
NIL
T

* (gethash :fuel-loaded *checks*)
NIL
NIL

* (multiple-value-bind (passed checked) (gethash :radio-working *checks*)
    (list passed checked))
(NIL T)

* (defun item-status (item)
    (multiple-value-bind (passed checked) (gethash item *checks*)
      (cond ((not checked) "Nobody has checked.")
            (passed "Go.")
            (t "No go."))))
ITEM-STATUS

* (item-status :hatch-sealed)
"Go."

* (item-status :radio-working)
"No go."

* (item-status :fuel-loaded)
"Nobody has checked."
```

The radio and the fuel both give `NIL` as their first value, and only the second tells them apart.  The radio was checked, and it failed; nobody has checked the fuel at all.  On a spaceship, you'd want to know which.

`gethash` also takes an optional third argument, a *default* to return in place of `NIL` when the key isn't there.  It didn't replace the radio's `NIL`, because that key *is* there.  And it's only an answer, not an entry: when you ask about the fuel again without a default, it's still missing.

`multiple-value-bind` takes a list of variables, a form, and a body.  Here `passed` gets the first value and `checked` the second, so `item-status` can use both in the same `cond`.  The order of the clauses matters, as you saw in Exercise 1.13.13: once you know that the item was checked, `passed` can only mean what it says.

When you know that `NIL` is never a value in your table, you can ignore the second value, as most code does.  When it might be, always look.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-01-first-hash-table/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-03-changing-removing/">Next &raquo;</a><li>
</ul>
