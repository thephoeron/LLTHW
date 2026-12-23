<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Error, Condition, or Return Value?</li>
</ol>

## Exercise 1.19.16

# Error, Condition, or Return Value?

You now have a lot of ways to say that something went wrong, so which one should you use?  Ask yourself what your caller expects.  If they asked a question, and the answer is "there isn't one", that's an answer, so return it.  If they asked you to do something, and you can't, that's an error, and they shouldn't be able to miss it.

### In the REPL

```lisp
(defparameter *stores* (make-hash-table :test 'equal))

(setf (gethash "water" *stores*) 6)

(gethash "rope" *stores*)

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

(take-supply "water" 2)

(take-supply "watre" 1)

(take-supply "water" 9)

(take-supply "water" -2)

(gethash "water" *stores*)
```

### What You Should See

```lisp
* (defparameter *stores* (make-hash-table :test 'equal))
*STORES*

* (setf (gethash "water" *stores*) 6)
6

* (gethash "rope" *stores*)
NIL
NIL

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

* (take-supply "water" 2)
4

* (take-supply "watre" 1)
;; Error (ERROR): There's no "watre" in the stores.  Check the spelling.

* (take-supply "water" 9)
;; Error (SIMPLE-ERROR): You asked for 9 of the water, but there's only 4.

* (take-supply "water" -2)
;; Error (TYPE-ERROR): The value of AMOUNT is -2, which is not of type (INTEGER 1).

* (gethash "water" *stores*)
4
T
```

`gethash` answers a question.  When there's no rope, it says so, with a second value of `NIL`, and that's no reason to stop.  `take-supply` was told to do something.  If it returned `NIL` when it couldn't, sooner or later someone would forget to check, and set off without any water.

It does all of its checking before it changes anything, so after three errors in a row, the stores are exactly as they were.  Look at what the last error prevented, too.  Without `check-type`, taking -2 litres of water would have *added* 2 litres that don't exist.

This is what Robust Programming, from the start of this chapter, looks like in practice.  All four of Matt Bishop's principles are at work in this one small function:

* *Paranoia.*  `take-supply` has no idea where its arguments came from, so it checks them all.
* *Stupidity.*  Everyone who calls it will get something wrong some day, you included, and they may not have read a word you wrote about it.  Every message says what was wrong, and one even suggests what to do.
* *Dangerous implements.*  If anyone could change `*stores*` directly, none of these checks would mean anything.  In a real program, you'd keep the table in a package and not export it, as in Chapter 1.12, or close over it, as in Chapter 1.10.
* *Can't happen.*  By the time you get to the `assert`, `left` can't be negative.  If someone changes the code above it next year, and gets it wrong, you'll be glad that you asked anyway.

You've been practising this since you taught your text adventure to cope with missing words, in Exercise 1.15.7.  Programs written this way take a little longer to write, and far less time to fix.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-15-condition-families/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-17-your-own/">Next &raquo;</a><li>
</ul>
