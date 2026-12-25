<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Whether Two Programs Are Equivalent</li>
</ol>

## Exercise 2.23.18

# Whether Two Programs Are Equivalent


Two procedures are *equivalent* if they give the same result for every argument, and that's the question behind every optimization, every refactoring and every compiler: does the new program do what the old one did?  The collapsing compiler of Exercise 2.23.16 claims that its output is equivalent to the interpreter running its input, and the claim rests on the compiler having been written carefully, not on any check.

Testing can show two procedures differ, by finding an argument where they do.  It can't show they're the same, since it can only try finitely many arguments, and a procedure can differ on the one it didn't try.  And nothing else can decide equivalence in general either, because deciding it would decide halting.  Given any procedure `p` of no arguments, make two procedures of one argument: the identity, and one that calls `p` first and then returns its argument.  They're equivalent exactly when `p` halts, so a check for equivalence would be a check for halting, which Exercise 2.23.17 showed can't exist.

That's one case of a general result, *Rice's theorem*, proved by Henry Gordon Rice in his doctoral thesis of 1951, and published in 1953: every question about what programs *do*, as opposed to how they're written, that's true of some programs and false of others, is undecidable.  Whether a program halts, whether two are equivalent, whether a program ever divides by zero, whether a reflective procedure ever changes its level's lookup: none can be decided for every program, by any check, at any level of the tower.

### In the REPL

```lisp
(load "tower.lisp")

(load "language.lisp")

(tower
  (define same-on
    (lambda (f g n)
      (if (= n 0) t (if (= (f n) (g n)) (same-on f g (- n 1)) nil))))
  (define double (lambda (n) (* 2 n)))
  (define sneaky (lambda (n) (if (= n 1000) 0 (* 2 n))))
  (list (same-on double sneaky 100) (double 1000) (sneaky 1000)))

(tower
  (define same-on
    (lambda (f g n)
      (if (= n 0) t (if (= (f n) (g n)) (same-on f g (- n 1)) nil))))
  (define same (lambda (n) n))
  (define after (lambda (p) (lambda (n) (begin (p) n))))
  (same-on same (after (lambda () 'done)) 10))

(tower (:fuel 100000)
  (define same-on
    (lambda (f g n)
      (if (= n 0) t (if (= (f n) (g n)) (same-on f g (- n 1)) nil))))
  (define same (lambda (n) n))
  (define after (lambda (p) (lambda (n) (begin (p) n))))
  (define forever (lambda () (forever)))
  (same-on same (after forever) 10))
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (load "language.lisp")
T

* (tower
    (define same-on
      (lambda (f g n)
        (if (= n 0) t (if (= (f n) (g n)) (same-on f g (- n 1)) nil))))
    (define double (lambda (n) (* 2 n)))
    (define sneaky (lambda (n) (if (= n 1000) 0 (* 2 n))))
    (list (same-on double sneaky 100) (double 1000) (sneaky 1000)))
(T 2000 0)
3535

* (tower
    (define same-on
      (lambda (f g n)
        (if (= n 0) t (if (= (f n) (g n)) (same-on f g (- n 1)) nil))))
    (define same (lambda (n) n))
    (define after (lambda (p) (lambda (n) (begin (p) n))))
    (same-on same (after (lambda () 'done)) 10))
T
300

* (tower (:fuel 100000)
    (define same-on
      (lambda (f g n)
        (if (= n 0) t (if (= (f n) (g n)) (same-on f g (- n 1)) nil))))
    (define same (lambda (n) n))
    (define after (lambda (p) (lambda (n) (begin (p) n))))
    (define forever (lambda () (forever)))
    (same-on same (after forever) 10))
:OUT-OF-FUEL
100001
```

`same-on` tested a hundred arguments and found `double` and `sneaky` the same, and they aren't: at 1000, one doubles and the other returns 0.  A test of the first thousand would have caught it, and `sneaky` could as easily have differed at a million.

The second and third towers are the reduction from halting.  With a `p` that halts, `after` made a procedure the tests couldn't tell from the identity, and it is equivalent to it.  With `forever`, the procedure isn't equivalent to the identity, since it returns nothing for any argument, and testing it never finished: the comparison ran out of fuel on the first argument it tried.  A checker for equivalence would have to answer for `after` of any `p`, which means answering whether `p` halts.

So the questions reflection makes it possible to ask a program, what it will do, whether it will stop, whether it means the same as another, are exactly the ones no program can always answer.  A reflective program can see everything about its own state, and that turns out to be different from being able to predict its own future.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-17-halting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-19-breakpoint/">Next &raquo;</a><li>
</ul>
