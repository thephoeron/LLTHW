<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Reductions</li>
</ol>

## Exercise 2.20.7

# Reductions


A *reduction* combines a pvar's values in the active processors into one ordinary value: their sum, their maximum, how many are true, whether any is.  *Lisp names these with a leading star and no bangs, since they return a single value: `*sum`, `*max`, `*min`, `*count` and `*or`.  On the machine they're done as Exercise 2.20.1 described, by combining pairs at once, round after round, so a reduction over n processors takes about log₂ n steps, which the simulator counts, though it simply loops.

Reductions are where the machine's parallel world meets the program's ordinary one: a pvar is in the processors, and its sum is a number in the front end, the ordinary computer that controls the machine, which can print it or test it with `if`.

Add to the end of `para.lisp`:

```lisp
(defun log-steps (n)
  "Return how many rounds of combining pairs it takes to combine N values into one."
  (if (<= n 1) 0 (integer-length (1- n))))

(defun active-values (pvar)
  "Return a list of PVAR's values in the active processors."
  (loop for i below *processors*
        when (active-p i) collect (svref (pvar-values pvar) i)))

(defun reduce!! (function pvar &optional initial)
  "Combine PVAR's values in the active processors with FUNCTION, counting the logarithmic steps a
parallel machine would take; return INITIAL if no processor is active."
  (let ((values (active-values pvar)))
    (incf *steps* (log-steps (length values)))
    (if values (reduce function values) initial)))

(defun *sum (pvar) "Return the sum of PVAR's active values." (reduce!! #'+ pvar 0))

(defun *max (pvar) "Return the largest of PVAR's active values, or NIL." (reduce!! #'max pvar))

(defun *min (pvar) "Return the smallest of PVAR's active values, or NIL." (reduce!! #'min pvar))

(defun *count (pvar)
  "Return how many active processors have a true value in PVAR."
  (reduce!! #'+ (map!! (lambda (value) (if value 1 0)) pvar) 0))

(defun *or (pvar)
  "Return true if any active processor has a true value in PVAR."
  (reduce!! (lambda (a b) (or a b)) pvar nil))
```

### In the REPL

```lisp
(load "para.lisp")

(boot 16)

(defparameter *ice* (*!! (+!! (mod!! (*!! (self-address!!) 7) 11) 1) 100))

(ppp *ice*)

(let ((before *steps*))
  (list (*sum *ice*) (- *steps* before)))

(list (*max *ice*) (*min *ice*))

(*count (>!! *ice* 500))

(*when (>!! *ice* 900)
  (list (*or (!! t)) (*sum *ice*)))

(*when (>!! *ice* 5000)
  (list (*or (!! t)) (*sum *ice*) (*max *ice*)))

(mapcar #'log-steps '(1 2 16 1000 65536))
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 16)
16

* (defparameter *ice* (*!! (+!! (mod!! (*!! (self-address!!) 7) 11) 1) 100))
*ICE*

* (ppp *ice*)
100 800 400 1100 700 300 1000 600 200 900 500 100 800 400 1100 700

* (let ((before *steps*))
    (list (*sum *ice*) (- *steps* before)))
(9700 4)

* (list (*max *ice*) (*min *ice*))
(1100 100)

* (*count (>!! *ice* 500))
9

* (*when (>!! *ice* 900)
    (list (*or (!! t)) (*sum *ice*)))
(T 3200)

* (*when (>!! *ice* 5000)
    (list (*or (!! t)) (*sum *ice*) (*max *ice*)))
(NIL 0 NIL)

* (mapcar #'log-steps '(1 2 16 1000 65536))
(0 1 4 10 16)
```

The sixteen tonnages of ice, scattered by a little modular arithmetic, sum to their total in four steps, the logarithm of sixteen.  Counting the processors with more than 500 tonnes is a `map!!` to ones and zeros, and a sum.  With only the processors above 900 tonnes active, the sum is just theirs; with none active, `*or` is false, `*sum` is zero, and `*max` has nothing to return, so it returns `nil`.

`log-steps` uses `integer-length`, the number of bits in an integer, which for n - 1 is the number of times n can be halved, rounding up, before reaching one: a thousand values take ten rounds, and 65,536, the size of the largest Connection Machine, sixteen.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-06-assignment/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-08-scans/">Next &raquo;</a><li>
</ul>
