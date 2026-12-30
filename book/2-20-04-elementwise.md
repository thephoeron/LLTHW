<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Elementwise Operations</li>
</ol>

## Exercise 2.20.4

# Elementwise Operations


*Lisp programs are written with parallel versions of Common Lisp's functions: `+!!` adds pvars, `<!!` compares them, `evenp!!` tests every value at once.  Each is `map!!` applied to the ordinary function, so the simulator can make them all from a table of names and functions, by setting each name's function definition to a closure that calls `map!!`, and giving it a docstring with `setf` of `documentation`.  That's a loop over data, not a new definer, and the functions it defines are ordinary ones.

`if!!` deserves a note.  Common Lisp's `if` is a special operator, which evaluates only one branch, but `if!!` is a function: it takes three pvars, already computed, and picks, in each processor, the second or third value according to the first.  Both branches are computed everywhere, and the choice is made per processor, which is how data-parallel machines handle conditionals: they can't run one branch in some processors and the other in the rest at the same time, so they compute both, or, as the next exercise shows, run each with only some processors active.

Add to the end of `para.lisp`:

```lisp
(defparameter *elementwise*
  (list (list '+!! #'+) (list '-!! #'-) (list '*!! #'*) (list '/!! #'/) (list 'mod!! #'mod)
        (list 'max!! #'max) (list 'min!! #'min) (list 'abs!! #'abs)
        (list '=!! #'=) (list '/=!! #'/=) (list '<!! #'<) (list '>!! #'>) (list '<=!! #'<=) (list '>=!! #'>=)
        (list 'evenp!! #'evenp) (list 'oddp!! #'oddp) (list 'zerop!! #'zerop)
        (list 'not!! #'not) (list 'eql!! #'eql)
        (list 'and!! (lambda (&rest values) (every #'identity values)))
        (list 'or!! (lambda (&rest values) (some #'identity values)))
        (list 'if!! (lambda (test then else) (if test then else))))
  "Each of the machine's elementwise functions: its name, and the function it applies in every processor.")

(loop for (name function) in *elementwise*
      do (let ((function function))
           (setf (fdefinition name) (lambda (&rest arguments) (apply #'map!! function arguments))
                 (documentation name 'function)
                 (format nil "Apply ~(~A~) in every active processor to the values of ARGUMENTS, pvars or constants."
                         (string-right-trim "!" (symbol-name name))))))
```

### In the REPL

```lisp
(load "para.lisp")

(boot 16)

(defparameter *address* (self-address!!))

(ppp (+!! *address* 1))

(ppp (*!! *address* *address*))

(ppp (mod!! *address* 3))

(ppp (<!! *address* 5))

(ppp (if!! (evenp!! *address*) *address* (-!! *address*)))

(documentation '+!! 'function)

(ppp (+!! (*!! 2 *address*) (mod!! *address* 4)))

*steps*
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 16)
16

* (defparameter *address* (self-address!!))
*ADDRESS*

* (ppp (+!! *address* 1))
1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16

* (ppp (*!! *address* *address*))
0 1 4 9 16 25 36 49 64 81 100 121 144 169 196 225

* (ppp (mod!! *address* 3))
0 1 2 0 1 2 0 1 2 0 1 2 0 1 2 0

* (ppp (<!! *address* 5))
T T T T T NIL NIL NIL NIL NIL NIL NIL NIL NIL NIL NIL

* (ppp (if!! (evenp!! *address*) *address* (-!! *address*)))
0 -1 2 -3 4 -5 6 -7 8 -9 10 -11 12 -13 14 -15

* (documentation '+!! 'function)
"Apply + in every active processor to the values of ARGUMENTS, pvars or constants."

* (ppp (+!! (*!! 2 *address*) (mod!! *address* 4)))
0 3 6 9 8 11 14 17 16 19 22 25 24 27 30 33

* *steps*
11
```

Each operation worked on all sixteen values at once.  `if!!` gave even processors their address and odd ones its negation, having computed the negation everywhere and thrown half of it away.  The docstring came from the table's name with its bangs trimmed.  The last expression is three operations, so three steps, each making a whole new pvar; Exercise 2.20.15 compiles expressions like it into one step.

The `let` inside the loop gives each closure its own `function`, for the reason Exercise 2.17.6 gave: `loop` assigns its variables rather than binding them afresh, so a closure over the loop's own `function` would see only the last value, and every one of these functions would be `if!!`.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-03-parallel-values/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-05-contexts/">Next &raquo;</a><li>
</ul>
