<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Clojure's Transducers, in Common Lisp</li>
</ol>

## Exercise 2.8.19

# Clojure's Transducers, in Common Lisp


Clojure has its own answer to the problem Series solves.  A Clojure *transducer* is a function that transforms a *reducing function*, the kind of function `reduce` takes, into another reducing function.  `map` with one argument, a function, returns a transducer that applies that function to each input before passing it on; `filter` with a test returns one that passes on only some inputs; and `comp` composes transducers.  Because a transducer only transforms a reducing function, it knows nothing about where its inputs come from, or what they'll be reduced into: the same transducer works on a list, a vector, a stream or an unbounded source.

The cl-transducers library brings them to Common Lisp.  It's in Quicklisp as `transducers`, and in Ultralisp, from Exercise 1.12.17, which often has a newer version; either way it loads with `ql:quickload`, once Ultralisp's dist is installed for the second.  The transcript here was made with version 1.7.0.  Its `map`, `filter` and the rest clash with the standard functions, so it's used with its package prefix, or a local nickname.

### In the REPL

```lisp
(ql:quickload "transducers" :silent t)

(transducers:transduce (transducers:map #'1+) #'transducers:cons '(1 2 3))

(defparameter *odd-successors*
  (transducers:comp (transducers:map #'1+) (transducers:filter #'oddp))
  "A transducer: add one, and keep the odd results.")

(transducers:transduce *odd-successors* #'transducers:cons '(1 2 3 4 5 6))

(transducers:transduce *odd-successors* #'transducers:vector #(10 11 12 13))

(transducers:transduce *odd-successors* #'+ '(1 2 3 4 5 6))

(transducers:transduce (transducers:comp *odd-successors* (transducers:take 4))
                       #'transducers:cons
                       (transducers:ints 1))

(transducers:transduce (transducers:map #'char-upcase) #'transducers:string "sisu")
```

### What You Should See

```lisp
* (ql:quickload "transducers" :silent t)
("transducers")

* (transducers:transduce (transducers:map #'1+) #'transducers:cons '(1 2 3))
(2 3 4)

* (defparameter *odd-successors*
    (transducers:comp (transducers:map #'1+) (transducers:filter #'oddp))
    "A transducer: add one, and keep the odd results.")
*ODD-SUCCESSORS*

* (transducers:transduce *odd-successors* #'transducers:cons '(1 2 3 4 5 6))
(3 5 7)

* (transducers:transduce *odd-successors* #'transducers:vector #(10 11 12 13))
#(11 13)

* (transducers:transduce *odd-successors* #'+ '(1 2 3 4 5 6))
15

* (transducers:transduce (transducers:comp *odd-successors* (transducers:take 4))
                         #'transducers:cons
                         (transducers:ints 1))
(3 5 7 9)

* (transducers:transduce (transducers:map #'char-upcase) #'transducers:string "sisu")
"SISU"
```

`transduce` takes a transducer, a reducer and a source.  The reducer decides what's built: `transducers:cons` builds a list, `transducers:vector` a vector, `transducers:string` a string, and `+`, which works as a reducer because `(+)` is 0, adds everything up.  The source can be a list, a vector, a string, or `(transducers:ints 1)`, the unbounded sequence of integers from 1.

`*odd-successors*` is an ordinary value, made once and used four times, on three kinds of source and with three reducers.  Composed with `(transducers:take 4)`, it stops after four results, which is the only reason the transduction over an unbounded source ever finishes: `take` tells the process to stop early, and `transduce` stops reading the source.

The name is a collision.  Waters' transducers, from Exercise 2.8.6, take series and return series; Clojure's take a reducing function and return one.  They were named independently, for different reasons, and they do related jobs in different ways, which the next exercise compares directly.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-18-st/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-20-side-by-side/">Next &raquo;</a><li>
</ul>
