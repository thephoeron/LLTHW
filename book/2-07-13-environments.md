<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Environments</li>
</ol>

## Exercise 2.7.13

# Environments


A macro can take an `&environment` parameter, which is bound to an object representing the lexical environment of the place where it's being expanded: the local macros, symbol macros and declarations in effect there.  You can't look inside it portably, but you can pass it to the functions that need it.  `macroexpand` with it expands local macros and symbol macros correctly, and `constantp` with it can tell whether an argument's value is known at compile time, so that the macro can do more of the work itself.

Here's a macro that converts metres to feet, which does the arithmetic at compile time when its argument is a constant, and otherwise writes code to do it at run time.

### In the REPL

```lisp
(defmacro metres-to-feet (metres &environment environment)
  "Expand into METRES converted to feet, computed at compile time if METRES is constant."
  (if (constantp metres environment)
      (/ (eval metres) 3048/10000)
      `(/ ,metres 3048/10000)))

(macroexpand-1 '(metres-to-feet 3048/1000))

(macroexpand-1 '(metres-to-feet height))

(defconstant +ceiling+ 3
  "The height of the ceilings in Lazarus's house, in metres.")

(macroexpand-1 '(metres-to-feet +ceiling+))

(defmacro expand-here (form &environment environment)
  "Return, quoted, what FORM expands into in this environment."
  `',(macroexpand form environment))

(macrolet ((local-twice (x) `(* 2 ,x)))
  (list (expand-here (local-twice 5))
        (macroexpand '(local-twice 5))))
```

### What You Should See

```lisp
* (defmacro metres-to-feet (metres &environment environment)
    "Expand into METRES converted to feet, computed at compile time if METRES is constant."
    (if (constantp metres environment)
        (/ (eval metres) 3048/10000)
        `(/ ,metres 3048/10000)))
METRES-TO-FEET

* (macroexpand-1 '(metres-to-feet 3048/1000))
10
T

* (macroexpand-1 '(metres-to-feet height))
(/ HEIGHT 381/1250)
T

* (defconstant +ceiling+ 3
    "The height of the ceilings in Lazarus's house, in metres.")
+CEILING+

* (macroexpand-1 '(metres-to-feet +ceiling+))
1250/127
T

* (defmacro expand-here (form &environment environment)
    "Return, quoted, what FORM expands into in this environment."
    `',(macroexpand form environment))
EXPAND-HERE

* (macrolet ((local-twice (x) `(* 2 ,x)))
    (list (expand-here (local-twice 5))
          (macroexpand '(local-twice 5))))
((* 2 5) (LOCAL-TWICE 5))
```

A literal number is a constant, so the first expansion is the answer itself, 10 feet, worked out when the macro ran.  A variable isn't, so the second expansion is the division, left for run time.  A constant defined with `defconstant` counts too, and `constantp` knows it, so the third expansion is a number.  The `eval` in the expander is safe here, because `constantp` promised that the form has the same value at compile time as it will at run time; that's the one place where `eval` in a macro is the right tool.

The `macrolet` example shows why the environment matters.  `expand-here` passes the environment it was expanded in to `macroexpand`, so it sees the local macro and expands it into `(* 2 5)`.  The plain `macroexpand` call in the same list runs at run time, with no environment, so it doesn't know `local-twice` is a macro, and returns the form unchanged.  A macro that expands other forms, as code walkers do, has to pass its environment along, or local macros will be missed.

The other uses of environments, asking which variables are special or what types are declared, need the environment access of CLtL2, which the Standard left out, and which some implementations provide as an extension.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-12-named-readtables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-14-code-walking/">Next &raquo;</a><li>
</ul>
