<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Matrix Multiplication</li>
</ol>

## Exercise 1.7.12

# Matrix Multiplication

Multiplying matrices is the classic exercise in nested loops.  To multiply a matrix `a` of *n* rows and *m* columns by a matrix `b` of *m* rows and *p* columns, each element of the result, at row *i* and column *j*, is the sum of the products of the elements in row *i* of `a` and column *j* of `b`.  So the inner dimensions have to agree: `a` must have as many columns as `b` has rows.  Type in `matrix-multiply` carefully.  It uses `unless`, which runs its body only when its test is false, and `incf`, which adds a number to a place the way `setf` stores into one.

### In the REPL

```lisp
(defun matrix-multiply (a b)
  (let ((n (array-dimension a 0))
        (m (array-dimension a 1))
        (p (array-dimension b 1)))
    (unless (= m (array-dimension b 0))
      (error "Can't multiply a ~Dx~D matrix by a ~Dx~D matrix."
             n m (array-dimension b 0) p))
    (let ((result (make-array (list n p) :initial-element 0)))
      (dotimes (i n result)
        (dotimes (j p)
          (dotimes (k m)
            (incf (aref result i j)
                  (* (aref a i k) (aref b k j)))))))))

(matrix-multiply #2A((1 2) (3 4)) #2A((5 6) (7 8)))

(matrix-multiply #2A((1 0) (0 1)) #2A((5 6) (7 8)))

(matrix-multiply #2A((1 2 3)) #2A((4) (5) (6)))

(matrix-multiply #2A((4) (5) (6)) #2A((1 2 3)))

(matrix-multiply #2A((1 2) (3 4)) #2A((1 2 3)))
```

### What You Should See

```lisp
* (defun matrix-multiply (a b)
    (let ((n (array-dimension a 0))
          (m (array-dimension a 1))
          (p (array-dimension b 1)))
      (unless (= m (array-dimension b 0))
        (error "Can't multiply a ~Dx~D matrix by a ~Dx~D matrix."
               n m (array-dimension b 0) p))
      (let ((result (make-array (list n p) :initial-element 0)))
        (dotimes (i n result)
          (dotimes (j p)
            (dotimes (k m)
              (incf (aref result i j)
                    (* (aref a i k) (aref b k j)))))))))
MATRIX-MULTIPLY

* (matrix-multiply #2A((1 2) (3 4)) #2A((5 6) (7 8)))
#2A((19 22) (43 50))

* (matrix-multiply #2A((1 0) (0 1)) #2A((5 6) (7 8)))
#2A((5 6) (7 8))

* (matrix-multiply #2A((1 2 3)) #2A((4) (5) (6)))
#2A((32))

* (matrix-multiply #2A((4) (5) (6)) #2A((1 2 3)))
#2A((4 8 12) (5 10 15) (6 12 18))

* (matrix-multiply #2A((1 2) (3 4)) #2A((1 2 3)))
;; Error (SIMPLE-ERROR): Can't multiply a 2x2 matrix by a 1x3 matrix.
```

The first product is the textbook example: 1 times 5 plus 2 times 7 is 19, the element in the top-left corner, and so on for the other three elements.  Multiplying by the *identity matrix*---ones on the diagonal and zeros everywhere else---gives back the other matrix unchanged, which makes it a handy test.

Order matters.  A matrix of one row times a matrix of one column gives a matrix of one element, the *dot product* of the two; the same matrices multiplied the other way round give a matrix of three rows and three columns.  Matrix multiplication isn't commutative.

When the inner dimensions don't agree, there's no sensible answer, so `matrix-multiply` checks them first and calls `error` with a message of its own.  As you saw in Exercise 1.3.5, `error` given a format string signals a `simple-error`.  Without the check, the loop would run off the end of `b`, and you'd get a less helpful error from deep inside `aref`---or, in code compiled without safety checks, no error at all.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-11-matrices/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-13-octet-vectors/">Next &raquo;</a><li>
</ul>
