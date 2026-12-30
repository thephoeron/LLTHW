<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Other Languages, Other Pipelines</li>
</ol>

## Exercise 2.8.21

# Other Languages, Other Pipelines


The problem Series solves, composing small steps without building the data between them, comes up in every language, and each has found its own answer.  Three of them line up with exercises in this chapter.

*Haskell* fuses list pipelines in its compiler.  Andrew Gill, John Launchbury and Simon Peyton Jones described *shortcut deforestation* in 1993: library functions that build lists are written with `build`, functions that consume them with `foldr`, and a rewrite rule cancels a `foldr` applied to a `build`, removing the list in between.  It's Series' idea done by the compiler on ordinary list functions, and it's a rewrite rule, like the ones of Exercise 2.7.15.  Like Series, it only works when the compiler can see the whole pipeline.

*Python* has generators: a function with `yield` in it returns a generator object, which produces its values one at a time as they're asked for, and generator expressions chain them.  They're Series' generators from Exercise 2.8.14, built into the language, with the same property: taking a value consumes it.  Python doesn't fuse them, though; each step is a separate object passing values to the next.

*Java* has streams, and JDK 24 finalized *Stream Gatherers*, a way to write new intermediate operations on streams, the counterpart of Waters' transducers.  Despite the name, they're closer to the transducers of Exercise 2.8.6, taking a stream and producing one, than to Series' gatherers, which are output streams.

Each of these can be imitated in a few lines of Common Lisp.  Here's the Python generator expression `sum(x * x for x in range(10) if x % 2)` in each of this chapter's styles.

### In the REPL

```lisp
(ql:quickload '("series" "transducers") :silent t)

(series:collect-sum (series:map-fn 'integer (lambda (x) (* x x))
                                   (series:choose-if #'oddp (series:scan-range :below 10))))

(transducers:transduce (transducers:comp (transducers:filter #'oddp)
                                         (transducers:map (lambda (x) (* x x))))
                       #'+ (loop for i below 10 collect i))

(let ((generator (series:generator (series:scan-range :below 10)))
      (sum 0))
  (loop for x = (series:next-in generator (return sum))
        when (oddp x) do (incf sum (* x x))))
```

### What You Should See

```lisp
* (ql:quickload '("series" "transducers") :silent t)
("series" "transducers")

* (series:collect-sum (series:map-fn 'integer (lambda (x) (* x x))
                                     (series:choose-if #'oddp (series:scan-range :below 10))))
165

* (transducers:transduce (transducers:comp (transducers:filter #'oddp)
                                           (transducers:map (lambda (x) (* x x))))
                         #'+ (loop for i below 10 collect i))
165

* (let ((generator (series:generator (series:scan-range :below 10)))
        (sum 0))
    (loop for x = (series:next-in generator (return sum))
          when (oddp x) do (incf sum (* x x))))
165
```

All three give 165, the same as the Python expression.  The Series version is the one a compiler with shortcut deforestation would produce, one loop with no intermediate values; the transducer version is Java's streams, a pipeline built as a value and run over a source; and the generator version is Python's, pulling values one at a time from an object that changes as it's read.

None of these languages was the first: Series dates from the 1980s, before any of them had its version.  What Common Lisp shows is that a language with macros doesn't have to wait for its designers to add such a feature: Series, cl-transducers and generators are all libraries, written in Lisp, and you could write a fourth.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-20-side-by-side/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-22-three-ways/">Next &raquo;</a><li>
</ul>
