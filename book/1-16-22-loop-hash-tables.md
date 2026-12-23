<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">LOOP over Hash Tables</li>
</ol>

## Exercise 1.16.22

# LOOP over Hash Tables

In Chapter 1.14, you walked through hash tables with `maphash`, and you had to collect the results yourself.  `loop` has `for` clauses for hash tables, too, and they work with all the other clauses you've just learned.  `being the hash-keys of` steps through a table's keys, and `being the hash-values of` steps through its values.  If you need both, step through one, and get the other with `using`.

### In the REPL

```lisp
(defparameter *jumps* (make-hash-table))

(setf (gethash 'jane *jumps*) 1945)

(setf (gethash 'zombie *jumps*) 1985)

(setf (gethash 'bartender *jumps*) 1970)

(loop for name being the hash-keys of *jumps*
      collect name)

(loop for year being the hash-values of *jumps*
      maximize year)

(let ((entries '()))
  (maphash (lambda (name year)
             (push (list name year) entries))
           *jumps*)
  (sort entries #'< :key #'second))

(sort (loop for name being the hash-keys of *jumps*
              using (hash-value year)
            collect (list name year))
      #'< :key #'second)

(defun find-entry (test table)
  (loop for key being the hash-keys of table
          using (hash-value value)
        when (funcall test value)
          return (list key value)))

(find-entry (lambda (year) (> year 1970)) *jumps*)

(find-entry #'minusp *jumps*)

(loop for name in *jumps*
      collect name)
```

### What You Should See

```lisp
* (defparameter *jumps* (make-hash-table))
*JUMPS*

* (setf (gethash 'jane *jumps*) 1945)
1945

* (setf (gethash 'zombie *jumps*) 1985)
1985

* (setf (gethash 'bartender *jumps*) 1970)
1970

* (loop for name being the hash-keys of *jumps*
        collect name)
(JANE ZOMBIE BARTENDER)

* (loop for year being the hash-values of *jumps*
        maximize year)
1985

* (let ((entries '()))
    (maphash (lambda (name year)
               (push (list name year) entries))
             *jumps*)
    (sort entries #'< :key #'second))
((JANE 1945) (BARTENDER 1970) (ZOMBIE 1985))

* (sort (loop for name being the hash-keys of *jumps*
                using (hash-value year)
              collect (list name year))
        #'< :key #'second)
((JANE 1945) (BARTENDER 1970) (ZOMBIE 1985))

* (defun find-entry (test table)
    (loop for key being the hash-keys of table
            using (hash-value value)
          when (funcall test value)
            return (list key value)))
FIND-ENTRY

* (find-entry (lambda (year) (> year 1970)) *jumps*)
(ZOMBIE 1985)

* (find-entry #'minusp *jumps*)
NIL

* (loop for name in *jumps*
        collect name)
;; Error (TYPE-ERROR): The value #<HASH-TABLE :TEST EQL :COUNT 3 {12023BCE23}> is not of type LIST
```

The first two loops walk through the keys and the values.  Once a `for` clause has given you a variable, it makes no difference to the rest of the loop where the values came from, so `collect` and `maximize` do just what they did with lists.

The next two forms do the same job.  The `maphash` version needs a variable to collect into, a closure to do the collecting, and a `let` around both of them.  In the `loop` version, `using (hash-value year)` binds `year` to the value that goes with each key, and `collect` does the rest.  It works the other way around, too: when you step through the values, `using (hash-key name)` gives you the keys.

Both versions sort their results, because `loop` makes no more promises about the order of the entries than `maphash` does.  Your first list of names may come out in a different order than mine.  The rule about changes from Exercise 1.14.10 still holds as well: while the loop is running, you may only change or remove the entry you're looking at.

You wrote `find-entry` once before, in Exercise 1.14.11, with `with-hash-table-iterator` and a recursive helper function.  I promised you a neater way, and this is it.  The `return` clause ends the loop at the first entry that passes the test, and if none of them do, the loop runs out of entries and returns `NIL`.

The last form is the counterexample.  `in` steps through a list, and a hash table isn't one, so SBCL signals a `TYPE-ERROR`; the number at the end of your table's printed form will be different.  The clause for hash tables is so much longer than the others that it's easy to forget.  You may also see it written as `being each hash-key in`, which means exactly the same thing.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-21-loop-variables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-23-loop-style/">Next &raquo;</a><li>
</ul>
