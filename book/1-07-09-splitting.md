<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Splitting Sequences, Revisited</li>
</ol>

## Exercise 1.7.9

# Splitting Sequences, Revisited

In Exercise 1.3.10, you split a string at a delimiter with `position` and `subseq`, and then wrote `split-string` to split a string into all of its pieces.  Since vectors are sequences, every one of those functions works on them too---and so does `split-string`, once you rename it to say what it really does.  Nothing in its definition is specific to strings.

### In the REPL

```lisp
(defparameter *route* (vector "Ell-Five" "Winnipeg" "Vancouver" :stop "Vicksburg" "Botany Bay"))

(position :stop *route*)

(subseq *route* 0 (position :stop *route*))

(subseq *route* (1+ (position :stop *route*)))

(defun split-sequence-at (sequence delimiter)
  (let ((end (position delimiter sequence)))
    (if end
        (cons (subseq sequence 0 end)
              (split-sequence-at (subseq sequence (1+ end)) delimiter))
        (list sequence))))

(split-sequence-at *route* :stop)

(split-sequence-at "Ian,Janet,Friday" #\,)

(split-sequence-at '(1 2 0 3 4) 0)

(defparameter *leg* (make-array 3 :displaced-to *route*))

(setf (aref *leg* 0) "Luna City")

*route*

(subseq *route* 2 9)
```

### What You Should See

```lisp
* (defparameter *route* (vector "Ell-Five" "Winnipeg" "Vancouver" :stop "Vicksburg" "Botany Bay"))
*ROUTE*

* (position :stop *route*)
3

* (subseq *route* 0 (position :stop *route*))
#("Ell-Five" "Winnipeg" "Vancouver")

* (subseq *route* (1+ (position :stop *route*)))
#("Vicksburg" "Botany Bay")

* (defun split-sequence-at (sequence delimiter)
    (let ((end (position delimiter sequence)))
      (if end
          (cons (subseq sequence 0 end)
                (split-sequence-at (subseq sequence (1+ end)) delimiter))
          (list sequence))))
SPLIT-SEQUENCE-AT

* (split-sequence-at *route* :stop)
(#("Ell-Five" "Winnipeg" "Vancouver") #("Vicksburg" "Botany Bay"))

* (split-sequence-at "Ian,Janet,Friday" #\,)
("Ian" "Janet" "Friday")

* (split-sequence-at '(1 2 0 3 4) 0)
((1 2) (3 4))

* (defparameter *leg* (make-array 3 :displaced-to *route*))
*LEG*

* (setf (aref *leg* 0) "Luna City")
"Luna City"

* *route*
#("Luna City" "Winnipeg" "Vancouver" :STOP "Vicksburg" "Botany Bay")

* (subseq *route* 2 9)
;; Error (TYPE-ERROR): The bounding indices 2 and 9 are bad for a sequence of length 6.
```

`position` finds the keyword `:stop` at index 3 in `*route*`, and `subseq` copies the elements on either side of it, just as it copied the text around a comma in Exercise 1.3.10.  `subseq` always returns the same kind of sequence you gave it: a vector for a vector, a string for a string and a list for a list.  That's why `split-sequence-at`, which is `split-string` under a more honest name, works on all three without a single change.

`subseq` always makes a fresh copy.  When you only need to look at part of a large vector, a displaced array from Exercise 1.7.8 gives you the same view without copying anything---but remember that it shares storage, so writing to `*leg*` changed `*route*` as well.

The bounding indices still have to fit inside the sequence.  As you saw in Exercise 1.3.6, the Standard leaves out-of-bounds `subseq` undefined, and SBCL signals an error.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-08-displaced/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-10-concatenating/">Next &raquo;</a><li>
</ul>
