<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">MACROLET</li>
</ol>

## Exercise 2.7.6

# MACROLET


`macrolet` defines macros that only exist inside one form, as `flet` does for functions.  It's the right tool for repetition inside a single function, where a global macro would be overkill: the macro is defined right next to its uses, and can't be used anywhere else by mistake.  The style guide in Exercise 1.1.7 allows local macros freely for this.

There's one rule to remember.  A local macro's expander runs at compile time, so it can't see the local variables and functions around the `macrolet`, which only exist at run time.  The *code it writes* can use them, because that code ends up inside their scope; the expander itself can't.

### In the REPL

```lisp
(defun household-report (minutes-cooking minutes-cleaning minutes-reading)
  "Return a report on how Minerva's household spent its time, in hours."
  (macrolet ((hours (variable)
               `(list ',variable (/ ,variable 60.0))))
    (list (hours minutes-cooking)
          (hours minutes-cleaning)
          (hours minutes-reading))))

(household-report 90 45 120)

(macrolet ((twice (form) `(progn ,form ,form)))
  (let ((n 0))
    (twice (incf n))
    n))

(let ((factor 3))
  (macrolet ((scaled (x) `(* ,x factor)))
    (scaled 5)))

(let ((factor 3))
  (macrolet ((scaled (x) (* x factor)))
    (scaled 5)))
```

### What You Should See

```lisp
* (defun household-report (minutes-cooking minutes-cleaning minutes-reading)
    "Return a report on how Minerva's household spent its time, in hours."
    (macrolet ((hours (variable)
                 `(list ',variable (/ ,variable 60.0))))
      (list (hours minutes-cooking)
            (hours minutes-cleaning)
            (hours minutes-reading))))
HOUSEHOLD-REPORT

* (household-report 90 45 120)
((MINUTES-COOKING 1.5) (MINUTES-CLEANING 0.75) (MINUTES-READING 2.0))

* (macrolet ((twice (form) `(progn ,form ,form)))
    (let ((n 0))
      (twice (incf n))
      n))
2

* (let ((factor 3))
    (macrolet ((scaled (x) `(* ,x factor)))
      (scaled 5)))
15

* (let ((factor 3))
    (macrolet ((scaled (x) (* x factor)))
      (scaled 5)))
;; Error (PROGRAM-ERROR): during macroexpansion of (SCALED 5). Use *BREAK-ON-SIGNALS* to intercept. The variable FACTOR is unbound. It is a local variable not available at compile-time.
```

`hours` writes the same `list` form three times, each with the variable's name quoted and its value converted to hours, and exists only inside `household-report`.  `twice` duplicates a form, which is exactly the kind of thing you'd never want as a global macro, and here it's harmless because its one use is right next to it.

The last two forms are the rule.  `scaled` in the first returns code that mentions `factor`, and that code runs inside the `let`, so it works: 15.  `scaled` in the second tries to use `factor` itself, while it's expanding, and at that time the `let` hasn't run and `factor` has no value.  The Standard says the consequences are undefined (CLHS `macrolet`), and SBCL reports that the variable is unbound, or doesn't exist yet, depending on how it's evaluating.

So keep a local macro's expander to work it can do with its arguments as data: rearranging them, quoting them, putting them into a template.  Anything that needs the values belongs in the code it returns.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-05-macros-writing-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-07-symbol-macrolet/">Next &raquo;</a><li>
</ul>
