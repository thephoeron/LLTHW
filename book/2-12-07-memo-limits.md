<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Memoization's Limits</li>
</ol>

## Exercise 2.12.7

# Memoization's Limits


Memoization is only correct for functions whose result depends on nothing but their arguments, and the arguments have to be compared the right way.  Three mistakes are common: memoizing a function that depends on something else, such as a global variable or the clock; memoizing a function whose arguments are changed after the call, so that the table's key no longer describes them; and keys compared with the wrong test.  And a memo table never forgets on its own, so it keeps growing for as long as new arguments arrive.

### In the REPL

```lisp
(defun memoize (name)
  "Replace the global function NAME with one that remembers its results by EQUAL argument lists, and return NAME."
  (let ((original (fdefinition name))
        (table (make-hash-table :test 'equal)))
    (setf (fdefinition name)
          (lambda (&rest arguments)
            (multiple-value-bind (value found) (gethash arguments table)
              (if found
                  value
                  (setf (gethash arguments table) (apply original arguments))))))
    name))

(defparameter *rate* 5
  "The company's interest rate, in percent a month.")

(defun owed (debt months)
  "Return DEBT after MONTHS of interest at *RATE* percent a month, rounded to whole credits."
  (round (* debt (expt (+ 1 (/ *rate* 100)) months))))

(memoize 'owed)

(owed 100 12)

(setf *rate* 10)

(owed 100 12)

(defun total (debts)
  "Return the sum of DEBTS, a sequence of numbers."
  (reduce #'+ debts))

(memoize 'total)

(defparameter *debts* (vector 85 120))

(total *debts*)

(setf (aref *debts* 0) 185)

(list *debts* (total *debts*))
```

### What You Should See

```lisp
* (defun memoize (name)
    "Replace the global function NAME with one that remembers its results by EQUAL argument lists, and return NAME."
    (let ((original (fdefinition name))
          (table (make-hash-table :test 'equal)))
      (setf (fdefinition name)
            (lambda (&rest arguments)
              (multiple-value-bind (value found) (gethash arguments table)
                (if found
                    value
                    (setf (gethash arguments table) (apply original arguments))))))
      name))
MEMOIZE

* (defparameter *rate* 5
    "The company's interest rate, in percent a month.")
*RATE*

* (defun owed (debt months)
    "Return DEBT after MONTHS of interest at *RATE* percent a month, rounded to whole credits."
    (round (* debt (expt (+ 1 (/ *rate* 100)) months))))
OWED

* (memoize 'owed)
OWED

* (owed 100 12)
180

* (setf *rate* 10)
10

* (owed 100 12)
180

* (defun total (debts)
    "Return the sum of DEBTS, a sequence of numbers."
    (reduce #'+ debts))
TOTAL

* (memoize 'total)
TOTAL

* (defparameter *debts* (vector 85 120))
*DEBTS*

* (total *debts*)
205

* (setf (aref *debts* 0) 185)
185

* (list *debts* (total *debts*))
(#(185 120) 205)
```

After the rate went up to ten percent, the memoized `owed` still gave the debt at five percent, because the rate isn't an argument, and the table only knows the arguments: it answers a question nobody asked any more.  After the vector of debts was changed in place, the memoized `total` still said 205: `equal` compares vectors by identity, not by their contents, so the table's key was the same vector as the new argument, and the lookup found the old answer.  With a list, which `equal` compares by contents, it goes wrong differently: the Standard says that the consequences are unspecified if a key is changed in place, in a way that its test can see, and then used again with the same table, so the old entry might be found or missed.

The rules follow.  Memoize only pure functions, and make everything the result depends on an argument, so `owed` should take the rate.  Don't change arguments after passing them to a memoized function, or memoize by a copy of them.  Choose the test that matches what makes two arguments the same: `equal` for lists and strings, `eql` for numbers and objects whose identity matters, or `equalp` for case-insensitive strings and structures.  And for a long-running program, limit the table's size or lifetime, or clear it when the data it depends on changes, which is a small version of the hardest problem in caching: knowing when a stored answer is out of date.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-06-memoize/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-08-cl-store/">Next &raquo;</a><li>
</ul>
