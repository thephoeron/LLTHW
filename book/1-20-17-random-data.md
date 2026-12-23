<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Testing with Random Data</li>
</ol>

## Extra Credit Exercise 1.20.17

# Testing with Random Data

Every test you've written so far has checked an example that you thought of.  The bugs that get away are the ones in the examples you didn't think of.  So let the computer think of some.  You can't tell it what the right answer will be, because you don't know what it will ask, but you can tell it something that ought to be true of *every* answer.  That's called a *property*.

### In the REPL

```lisp
(ql:quickload "fiveam" :silent t)

(defun runner-up (scores)
  (assert (<= 2 (length scores)) ()
          "A tournament needs at least 2 scores, but this one has ~D."
          (length scores))
  (second (sort (copy-list scores) #'>)))

(funcall (5am:gen-integer :min -20 :max 20))

(defparameter *scores*
  (5am:gen-list :length (5am:gen-integer :min 2 :max 8)
                :elements (5am:gen-integer :min -20 :max 20)))

(funcall *scores*)

(funcall *scores*)

(5am:test at-most-one-is-higher
  (5am:for-all ((scores *scores*))
    (5am:is (<= (count-if (lambda (score)
                            (> score (runner-up scores)))
                          scores)
                1))))

(5am:run! 'at-most-one-is-higher)

(5am:test less-than-the-best
  (5am:for-all ((scores *scores*))
    (5am:is (< (runner-up scores) (reduce #'max scores)))))

(5am:run! 'less-than-the-best)
```

### What You Should See

```lisp
* (ql:quickload "fiveam" :silent t)
("fiveam")

* (defun runner-up (scores)
    (assert (<= 2 (length scores)) ()
            "A tournament needs at least 2 scores, but this one has ~D."
            (length scores))
    (second (sort (copy-list scores) #'>)))
RUNNER-UP

* (funcall (5am:gen-integer :min -20 :max 20))
-20

* (defparameter *scores*
    (5am:gen-list :length (5am:gen-integer :min 2 :max 8)
                  :elements (5am:gen-integer :min -20 :max 20)))
*SCORES*

* (funcall *scores*)
(-17 19 -11 -1 1)

* (funcall *scores*)
(16 3 -14 4)

* (5am:test at-most-one-is-higher
    (5am:for-all ((scores *scores*))
      (5am:is (<= (count-if (lambda (score)
                              (> score (runner-up scores)))
                            scores)
                  1))))
AT-MOST-ONE-IS-HIGHER

* (5am:run! 'at-most-one-is-higher)

Running test AT-MOST-ONE-IS-HIGHER .....................................................................................................
 Did 1 check.
    Pass: 1 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (5am:test less-than-the-best
    (5am:for-all ((scores *scores*))
      (5am:is (< (runner-up scores) (reduce #'max scores)))))
LESS-THAN-THE-BEST

* (5am:run! 'less-than-the-best)

Running test LESS-THAN-THE-BEST .................ff
 Did 1 check.
    Pass: 0 ( 0%)
    Skip: 0 ( 0%)
    Fail: 1 (100%)

 Failure Details:
 --------------------------------
 LESS-THAN-THE-BEST []:
      Falsifiable with ((-14 18 18 -9 1 -18 -8))
 Results collected with failure data:
    Did 1 check.
       Pass: 0 ( 0%)
       Skip: 0 ( 0%)
       Fail: 1 (100%)

    Failure Details:
    --------------------------------
    LESS-THAN-THE-BEST []:

(REDUCE #'MAX SCORES)

 evaluated to

18

 which is not

<

 to

18


    --------------------------------

 --------------------------------

NIL
(#<IT.BESE.FIVEAM::FOR-ALL-TEST-FAILED {1201FDF053}>)
NIL
```

A *generator* is a function that returns a new random value each time you call it.  `gen-integer` and `gen-list` make generators, and the second is built out of the first: a list of 2 to 8 scores, each one between -20 and 20.  Yours will be different every time.

`for-all` takes a value from the generator, runs its body, and does it again, a hundred times.  The first property says that at most one score can be higher than the runner-up's.  It held for every list it was given.

The second property says that the runner-up always has less than the best score, which sounds just as reasonable.  It's wrong.  `for-all` found a list where two people tied for first place, and showed it to you.  This time, it isn't `runner-up` that made the mistake: it's whoever wrote the property.  Finding out that you've misunderstood your own problem is one of the best things that a test can do for you.

A hundred lists isn't all of them, so a property that passes might still be wrong.  When it fails, though, you have a real counterexample, and it's worth keeping.  Copy it into a test of its own, as in Exercise 1.20.14, because the next run will use different lists, and it may not come up again.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-16-test-system/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-18-falsify/">Next &raquo;</a><li>
</ul>
