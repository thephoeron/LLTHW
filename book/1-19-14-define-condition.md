<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Defining Your Own Conditions</li>
</ol>

## Exercise 1.19.14

# Defining Your Own Conditions

So far, you've signalled your own errors with a string.  That's fine for a person, but as you saw in Exercise 1.19.7, a program can't do much with a string.  `define-condition` makes a new type of condition, which can carry whatever facts a handler might need.

### In the REPL

```lisp
(define-condition low-supply (error)
  ((item :initarg :item :reader low-supply-item)
   (amount :initarg :amount :reader low-supply-amount))
  (:documentation "Signalled when there isn't enough of something.")
  (:report (lambda (condition stream)
             (format stream "There's only ~D of the ~A left."
                     (low-supply-amount condition)
                     (low-supply-item condition)))))

(defun use-supply (item amount needed)
  (when (< amount needed)
    (error 'low-supply :item item :amount amount))
  (- amount needed))

(use-supply "water" 6 2)

(use-supply "water" 1 2)

(handler-case (use-supply "water" 1 2)
  (low-supply (condition)
    (list :fetch-more (low-supply-item condition))))

(handler-case (use-supply "water" "six" 2)
  (low-supply (condition)
    (list :fetch-more (low-supply-item condition))))
```

### What You Should See

```lisp
* (define-condition low-supply (error)
    ((item :initarg :item :reader low-supply-item)
     (amount :initarg :amount :reader low-supply-amount))
    (:documentation "Signalled when there isn't enough of something.")
    (:report (lambda (condition stream)
               (format stream "There's only ~D of the ~A left."
                       (low-supply-amount condition)
                       (low-supply-item condition)))))
LOW-SUPPLY

* (defun use-supply (item amount needed)
    (when (< amount needed)
      (error 'low-supply :item item :amount amount))
    (- amount needed))
USE-SUPPLY

* (use-supply "water" 6 2)
4

* (use-supply "water" 1 2)
;; Error (ERROR): There's only 1 of the water left.

* (handler-case (use-supply "water" 1 2)
    (low-supply (condition)
      (list :fetch-more (low-supply-item condition))))
(:FETCH-MORE "water")

* (handler-case (use-supply "water" "six" 2)
    (low-supply (condition)
      (list :fetch-more (low-supply-item condition))))
;; Error (TYPE-ERROR): The value "six" is not of type REAL
```

`define-condition` takes a name, a list of parent types, a list of *slots*, and some options.  `low-supply` has `error` for a parent, so it's an error, and everything that works on errors works on it.

A slot is a named place inside an object, where it keeps one of its facts.  Each of these slots has two options.  `:initarg` gives the keyword that fills the slot when you make a condition, which is how the item and the amount get in through the call to `error`.  `:reader` gives the name of a function that gets the fact back out.  You'll learn much more about slots in Part Two, when you get to CLOS, the Common Lisp Object System; this is all you need for conditions.

The `:report` option takes a function of the condition and a stream, and writes the message.  It could also be a plain string, if the message never changes.  If you leave it out, the condition uses its parent's report.

Transcripts in this book show the most specific *standard* type for an error, so yours will say more than mine: the debugger will tell you that it was invoked on a `LOW-SUPPLY`.

The handler asks for `low-supply` by name, and reads the item straight from the condition.  In the last form, something else goes wrong.  `"six"` isn't a number, so `<` signals a `TYPE-ERROR`, and the handler lets it go.  With a type of its own, your problem can't be confused with anybody else's.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-13-three-jobs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-15-condition-families/">Next &raquo;</a><li>
</ul>
