<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Alexandria: Small Conveniences</li>
</ol>

## Exercise 1.26.3

# Alexandria: Small Conveniences

*Alexandria* is a library of small, general-purpose functions and macros, the kind that could easily have been a part of the Standard, and that most Lispers end up writing for themselves sooner or later.  As you saw in Exercise 1.26.1, more than a thousand other systems depend on it, so you may already have it installed without having asked for it.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(alexandria:ensure-list 'pinero)

(alexandria:ensure-list '(pinero bidwell))

(alexandria:clamp 130 0 120)

(alexandria:last-elt "Pinero")

(alexandria:starts-with-subseq "Dr." "Dr. Pinero")

(mapcar (alexandria:curry #'* 12) '(1 2 3))

(mapcar (alexandria:compose #'string-capitalize #'reverse)
        '("orenip" "llewdib"))

(defparameter *clients* '(("Baird" . 1939) ("Bidwell" . 1952)))

(defun find-year (name)
  (alexandria:if-let ((entry (assoc name *clients* :test #'string=)))
    (cdr entry)
    :unknown))

(find-year "Bidwell")

(find-year "Rogers")

(alexandria:when-let ((entry (assoc "Baird" *clients* :test #'string=)))
  (list :found entry))

(alexandria:last-elt "")
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (alexandria:ensure-list 'pinero)
(PINERO)

* (alexandria:ensure-list '(pinero bidwell))
(PINERO BIDWELL)

* (alexandria:clamp 130 0 120)
120

* (alexandria:last-elt "Pinero")
#\o

* (alexandria:starts-with-subseq "Dr." "Dr. Pinero")
T
NIL

* (mapcar (alexandria:curry #'* 12) '(1 2 3))
(12 24 36)

* (mapcar (alexandria:compose #'string-capitalize #'reverse)
          '("orenip" "llewdib"))
("Pinero" "Bidwell")

* (defparameter *clients* '(("Baird" . 1939) ("Bidwell" . 1952)))
*CLIENTS*

* (defun find-year (name)
    (alexandria:if-let ((entry (assoc name *clients* :test #'string=)))
      (cdr entry)
      :unknown))
FIND-YEAR

* (find-year "Bidwell")
1952

* (find-year "Rogers")
:UNKNOWN

* (alexandria:when-let ((entry (assoc "Baird" *clients* :test #'string=)))
    (list :found entry))
(:FOUND ("Baird" . 1939))

* (alexandria:last-elt "")
;; Error (TYPE-ERROR): The value "" is not of type (AND ALEXANDRIA:PROPER-SEQUENCE (NOT (SATISFIES ALEXANDRIA:EMPTYP)))
```

With `ensure-list`, you can write a function that accepts either a single object or a list of them, without having to handle the two cases separately.  `clamp` keeps a number between a lower and an upper limit, while `last-elt` and `starts-with-subseq` give a name to operations that would otherwise have to be spelled out with `length` and `mismatch`.

`curry` returns a new function with the first arguments of another function already filled in, so the example multiplies each number in the list by twelve.  `compose` returns a function that calls each of the functions you give it in turn, starting from the last.  Both of them return closures, like the ones you wrote in Chapter 1.10, under names that other Lispers will recognize at a glance.

`if-let` binds a variable and tests its value in a single form, which is convenient when you need to look something up, and only have a use for the result if it was found.  `when-let` works the same way, for when there is nothing to do otherwise.

The last example signals an error, because an empty string doesn't have a last element.  You might have expected `NIL`, as you would get from `(first (last '()))`, but `NIL` could also be mistaken for an element of the sequence, and with an error, there is no question about what happened.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-02-getting-to-know/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-04-more-alexandria/">Next &raquo;</a><li>
</ul>
