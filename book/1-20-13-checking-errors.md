<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Checking for Errors</li>
</ol>

## Exercise 1.20.13

# Checking for Errors

A robust program has to do the right thing when it's used wrongly, so your tests should use it wrongly, on purpose.  FiveAM's `signals` checks that a form signals the condition it ought to.

You'll test `take-supply`, from Exercise 1.19.16.

### In the REPL

```lisp
(ql:quickload "fiveam" :silent t)

(defparameter *stores* (make-hash-table :test 'equal))

(define-condition unknown-item (error)
  ((item :initarg :item :reader unknown-item-item))
  (:documentation "Signalled for an item that was never in the stores.")
  (:report (lambda (condition stream)
             (format stream "There's no ~S in the stores.  Check the spelling."
                     (unknown-item-item condition)))))

(defun take-supply (item amount)
  (check-type amount (integer 1 *))
  (multiple-value-bind (stored found) (gethash item *stores*)
    (unless found
      (error 'unknown-item :item item))
    (when (> amount stored)
      (error "You asked for ~D of the ~A, but there's only ~D."
             amount item stored))
    (let ((left (- stored amount)))
      (assert (<= 0 left stored))
      (setf (gethash item *stores*) left))))

(5am:def-suite stores)

(5am:in-suite stores)

(5am:test misuse
  (setf (gethash "water" *stores*) 6)
  (5am:signals type-error (take-supply "water" -2))
  (5am:signals type-error (take-supply "water" "some"))
  (5am:signals unknown-item (take-supply "watre" 1))
  (5am:signals error (take-supply "water" 9))
  (5am:is (= 6 (gethash "water" *stores*))
          "A failed call changed the stores.")
  (5am:finishes (take-supply "water" 6)))

(5am:test cannot-happen
  (setf (gethash "water" *stores*) "six")
  (5am:signals type-error (take-supply "water" 1)))

(5am:test wrong-reason
  (5am:signals error (take-suply "rope" 1)))

(5am:run! 'stores)
```

### What You Should See

```lisp
* (ql:quickload "fiveam" :silent t)
("fiveam")

* (defparameter *stores* (make-hash-table :test 'equal))
*STORES*

* (define-condition unknown-item (error)
    ((item :initarg :item :reader unknown-item-item))
    (:documentation "Signalled for an item that was never in the stores.")
    (:report (lambda (condition stream)
               (format stream "There's no ~S in the stores.  Check the spelling."
                       (unknown-item-item condition)))))
UNKNOWN-ITEM

* (defun take-supply (item amount)
    (check-type amount (integer 1 *))
    (multiple-value-bind (stored found) (gethash item *stores*)
      (unless found
        (error 'unknown-item :item item))
      (when (> amount stored)
        (error "You asked for ~D of the ~A, but there's only ~D."
               amount item stored))
      (let ((left (- stored amount)))
        (assert (<= 0 left stored))
        (setf (gethash item *stores*) left))))
TAKE-SUPPLY

* (5am:def-suite stores)
STORES

* (5am:in-suite stores)
STORES

* (5am:test misuse
    (setf (gethash "water" *stores*) 6)
    (5am:signals type-error (take-supply "water" -2))
    (5am:signals type-error (take-supply "water" "some"))
    (5am:signals unknown-item (take-supply "watre" 1))
    (5am:signals error (take-supply "water" 9))
    (5am:is (= 6 (gethash "water" *stores*))
            "A failed call changed the stores.")
    (5am:finishes (take-supply "water" 6)))
MISUSE

* (5am:test cannot-happen
    (setf (gethash "water" *stores*) "six")
    (5am:signals type-error (take-supply "water" 1)))
CANNOT-HAPPEN

* (5am:test wrong-reason
    (5am:signals error (take-suply "rope" 1)))
WRONG-REASON

* (5am:run! 'stores)

Running test suite STORES
 Running test MISUSE ......
 Running test CANNOT-HAPPEN .
 Running test WRONG-REASON .
 Did 8 checks.
    Pass: 8 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL
```

`signals` takes a condition type and a body.  It passes if the body signals a condition of that type, and fails if it finishes without one.  `finishes` is the opposite: it passes if the body gets to its end without signalling an error.  For a check with only one value to look at, there's also `is-true` and `is-false`.

`misuse` does everything to `take-supply` that a careless caller might, and then checks that the stores haven't changed.  The string after the form is a reason, in your own words, which FiveAM will print if that check ever fails.

`cannot-happen` goes further.  Nobody is supposed to put anything but a number in `*stores*`, so the test does exactly that.  Matt Bishop recommends this to his students: when there's something that you believe can't happen, make it happen, and see whether your program copes.  This one does, because `>` refuses to compare a number with a string.

The last test is a counterexample, and a nasty one.  It passes, but it has nothing to do with rope.  Look at the name of the function: it's misspelled, so calling it signals an `UNDEFINED-FUNCTION` error, and that's an `error`, just as the test asked for.  Expecting any error at all is the same mistake as catching any error at all, in Exercise 1.19.6.  Ask for the most specific type you can, and when you write a new test, make sure that you've seen it fail at least once.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-12-fiveam/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-14-regression/">Next &raquo;</a><li>
</ul>
