<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Memoization</li>
</ol>

## Exercise 2.13.5

# Memoization


The company pays its labourers in scrip, in notes of 1, 2, 5, 10 and 20 credits, and Wingate wants to know how many different ways there are to pay off a debt with them.  The natural answer is recursive: the ways to pay an amount are the ways that use the largest note at least once, plus the ways that don't use it at all.  It's short and clearly right, and very slow, because the same smaller questions come up again and again in different branches of the recursion.

*Memoization* keeps each answer the first time it's computed, in a table keyed by the arguments, and looks it up on every later call with the same arguments.  It's persistence on a small scale: the results outlive the calls that computed them, for as long as the table does.  For a function whose answers depend only on its arguments, a pure function in the sense of Chapter 2.4, it changes how long the function takes, and nothing else.

### In the REPL

```lisp
(defparameter *calls* 0
  "How many times WAYS has been called.")

(defun ways (amount notes)
  "Return how many ways there are to make AMOUNT from NOTES, a list of note values, largest first."
  (incf *calls*)
  (cond ((zerop amount) 1)
        ((or (minusp amount) (null notes)) 0)
        (t (+ (ways (- amount (first notes)) notes)
              (ways amount (rest notes))))))

(ways 100 '(20 10 5 2 1))

*calls*

(setf *calls* 0)

(ways 300 '(20 10 5 2 1))

*calls*

(defparameter *known* (make-hash-table :test 'equal)
  "The answers of MEMO-WAYS so far, keyed by its arguments.")

(defun memo-ways (amount notes)
  "Return how many ways there are to make AMOUNT from NOTES, remembering every answer."
  (incf *calls*)
  (let ((key (list amount notes)))
    (multiple-value-bind (answer found) (gethash key *known*)
      (if found
          answer
          (setf (gethash key *known*)
                (cond ((zerop amount) 1)
                      ((or (minusp amount) (null notes)) 0)
                      (t (+ (memo-ways (- amount (first notes)) notes)
                            (memo-ways amount (rest notes))))))))))

(setf *calls* 0)

(memo-ways 300 '(20 10 5 2 1))

*calls*

(hash-table-count *known*)

(memo-ways 1000 '(20 10 5 2 1))
```

### What You Should See

```lisp
* (defparameter *calls* 0
    "How many times WAYS has been called.")
*CALLS*

* (defun ways (amount notes)
    "Return how many ways there are to make AMOUNT from NOTES, a list of note values, largest first."
    (incf *calls*)
    (cond ((zerop amount) 1)
          ((or (minusp amount) (null notes)) 0)
          (t (+ (ways (- amount (first notes)) notes)
                (ways amount (rest notes))))))
WAYS

* (ways 100 '(20 10 5 2 1))
4111

* *calls*
197071

* (setf *calls* 0)
0

* (ways 300 '(20 10 5 2 1))
215256

* *calls*
27629311

* (defparameter *known* (make-hash-table :test 'equal)
    "The answers of MEMO-WAYS so far, keyed by its arguments.")
*KNOWN*

* (defun memo-ways (amount notes)
    "Return how many ways there are to make AMOUNT from NOTES, remembering every answer."
    (incf *calls*)
    (let ((key (list amount notes)))
      (multiple-value-bind (answer found) (gethash key *known*)
        (if found
            answer
            (setf (gethash key *known*)
                  (cond ((zerop amount) 1)
                        ((or (minusp amount) (null notes)) 0)
                        (t (+ (memo-ways (- amount (first notes)) notes)
                              (memo-ways amount (rest notes))))))))))
MEMO-WAYS

* (setf *calls* 0)
0

* (memo-ways 300 '(20 10 5 2 1))
215256

* *calls*
1407

* (hash-table-count *known*)
1009

* (memo-ways 1000 '(20 10 5 2 1))
22457476
```

Counting the ways to pay 300 credits took over twenty-seven million calls without memoization, and about fourteen hundred with it, for the same answer, because the memoized version computes each different question once, and the table holds every one of them.  A thousand credits, far out of reach of the plain version, takes a moment.

`gethash` returns a second value that says whether the key was found, so an answer of `nil` or 0 can be stored and found like any other.  The key is the list of arguments, compared with `equal`, which is why the hash table's test is `equal`: a new list with the same contents, such as `(list amount notes)`, finds the same entry.

The benefit of memoization grows with how expensive each call is, and how often the same calls repeat.  For `ways`, the repeats are what make the plain version slow, so memoizing changes its cost from growing exponentially with the amount to growing roughly with the number of different questions.  For a function whose calls never repeat, a memo table only costs memory.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-04-writing-readably/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-06-memoize/">Next &raquo;</a><li>
</ul>
