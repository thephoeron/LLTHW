<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">Implicit Lexical Scope</li>
</ol>

## Exercise 1.12.2

# Implicit Lexical Scope

You don't need a `let` to make a lexical binding.  Many forms bind names for you as part of what they do: `defun` binds its parameters, `destructuring-bind` binds the names in a pattern to the matching parts of a list, and `dolist` binds a variable to each element of a list in turn.  Each of these bindings is lexical, so it can only be seen inside the form that made it.

Names that aren't variables can have lexical scope too.  `block` gives a name to a piece of code, and `return-from` that name leaves it immediately with a value---but only from code written inside the block.

### In the REPL

```lisp
(defun area (width height)
  (* width height))

(area 3 4)

(destructuring-bind (first-name last-name) '("Jim" "Marlowe")
  (format nil "~A, ~A" last-name first-name))

(dolist (moon '(phobos deimos))
  (print moon))

(block ta-da!
  (cond ((= (+ 1 1) 2)
         (return-from ta-da! t))
        ((= (+ 1 1) 3)
         (return-from ta-da! nil))
        (t
         (return-from ta-da! "Wait, what?"))))

width

(defun leave-early ()
  (return-from ta-da! :early))
```

### What You Should See

```lisp
* (defun area (width height)
    (* width height))
AREA

* (area 3 4)
12

* (destructuring-bind (first-name last-name) '("Jim" "Marlowe")
    (format nil "~A, ~A" last-name first-name))
"Marlowe, Jim"

* (dolist (moon '(phobos deimos))
    (print moon))

PHOBOS 
DEIMOS 
NIL

* (block ta-da!
    (cond ((= (+ 1 1) 2)
           (return-from ta-da! t))
          ((= (+ 1 1) 3)
           (return-from ta-da! nil))
          (t
           (return-from ta-da! "Wait, what?"))))
T

* width
;; Error (UNBOUND-VARIABLE): The variable WIDTH is unbound.

* (defun leave-early ()
    (return-from ta-da! :early))
; in: DEFUN LEAVE-EARLY
;     (RETURN-FROM TA-DA! :EARLY)
; 
; caught ERROR:
;   return for unknown block: TA-DA!
; 
; compilation unit finished
;   caught 1 ERROR condition
LEAVE-EARLY
```

`area` binds `width` and `height` to its arguments, `destructuring-bind` binds `first-name` and `last-name` to the two strings, and `dolist` binds `moon` to each of Mars's two moons in turn; `print` writes each one on a fresh line, and `dolist` returns `NIL` when it's done.  The `block` named `ta-da!` returns `T` as soon as the first clause of the `cond` finds that one plus one is two.

The last two forms are counterexamples.  Outside `area`, `width` has no binding at all, so asking for its value signals an `UNBOUND-VARIABLE` error.  And `leave-early` tries to `return-from` a block it isn't written inside.  The name `ta-da!` only exists inside the `block` form, so SBCL reports an error while compiling the function.  It still defines `leave-early`, but calling it would only signal another error.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-01-scope/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-03-namespaces/">Next &raquo;</a><li>
</ul>
