<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Macroexpansion Time</li>
</ol>

## Exercise 2.7.2

# Macroexpansion Time


A macro's expander is a function that runs when the macro is *expanded*: when the compiler meets a use of it, or when the REPL evaluates a form containing it.  It runs before the code it writes, and usually long before: in a compiled file, the expander runs at compile time, and the program it wrote may run days later on another computer.  `macroexpand-1` runs the expander once and shows its result; `macroexpand` keeps expanding while the result is still a macro form.

The Standard doesn't say how often an implementation expands a macro.  An interpreter might expand it every time the code runs; a compiler expands it once; a code walker might expand it again.  So an expander must not depend on side effects, as the style guide in Exercise 1.1.7 says, and an expander that counts its calls shows why.

### In the REPL

```lisp
(defvar *expansions* 0
  "How many times SQUARE's expander has run.")

(defmacro square (form)
  "Expand into code that squares the value of FORM, and count the expansion."
  (incf *expansions*)
  (let ((value (gensym "VALUE")))
    `(let ((,value ,form))
       (* ,value ,value))))

(macroexpand-1 '(square (+ 1 2)))

*expansions*

(defun area-of (side)
  "Return the area of a square with SIDE."
  (square side))

*expansions*

(list (area-of 3) (area-of 4) (area-of 5))

*expansions*

(macroexpand-1 '(when (> x 0) (square x)))

(macroexpand '(when (> x 0) (square x)))
```

### What You Should See

```lisp
* (defvar *expansions* 0
    "How many times SQUARE's expander has run.")
*EXPANSIONS*

* (defmacro square (form)
    "Expand into code that squares the value of FORM, and count the expansion."
    (incf *expansions*)
    (let ((value (gensym "VALUE")))
      `(let ((,value ,form))
         (* ,value ,value))))
SQUARE

* (macroexpand-1 '(square (+ 1 2)))
(LET ((#:VALUE635 (+ 1 2)))
  (* #:VALUE635 #:VALUE635))
T

* *expansions*
1

* (defun area-of (side)
    "Return the area of a square with SIDE."
    (square side))
AREA-OF

* *expansions*
2

* (list (area-of 3) (area-of 4) (area-of 5))
(9 16 25)

* *expansions*
2

* (macroexpand-1 '(when (> x 0) (square x)))
(IF (> X 0)
    (SQUARE X))
T

* (macroexpand '(when (> x 0) (square x)))
(IF (> X 0)
    (SQUARE X))
T
```

`macroexpand-1` ran the expander once, and so did defining `area-of`, because SBCL compiles every `defun` it evaluates, and expands the macros in its body as it goes.  Calling `area-of` three times ran no expanders at all: by then, `(square side)` had become a `let` and a multiplication in the compiled function, and the macro was gone.  Your count may differ on another implementation, which is the point.

`macroexpand-1` on the `when` expands only the outer macro, into an `if`, and leaves the `square` inside it alone.  `macroexpand` keeps going while the result's first element is a macro, but `if` is a special operator, so it stops there too, with `square` still unexpanded inside.  Neither expands the macros nested inside a form; that's a job for a code walker, in Exercise 2.7.14.

Think of a macro as a small compiler that runs at compile time and is gone by run time.  Anything it needs has to be available when it runs, which is the subject of Exercise 2.7.8, and anything it does besides return code happens at a time you don't control.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-01-programs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-03-hygiene/">Next &raquo;</a><li>
</ul>
