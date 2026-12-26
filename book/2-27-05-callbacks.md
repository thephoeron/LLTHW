<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Callbacks</li>
</ol>

## Exercise 2.27.5

# Callbacks


Some C functions call back: they take a pointer to a function, and call it.  C's `qsort` sorts an array of anything, given the number of elements, the size of each, and a *comparison function* that takes pointers to two elements and returns a negative number, zero or a positive number, the way `strcmp` does.  To let C call Lisp, CFFI's `cffi:defcallback` defines a function C can call, with C's types for its arguments and result, and `cffi:callback` returns the pointer to give C.

A callback runs in the middle of a foreign call, with C's code still on the stack below it, so it has to be careful.  A non-local exit from a callback, by `throw`, `return-from` or a condition handler, unwinds through C's frames, which C isn't written to expect, and whether that's safe depends on the implementation and on the C code; a callback that might signal an error should catch it and return a value C understands.

### In the REPL

```lisp
(ql:quickload "cffi" :silent t)

(cffi:defcallback compare-ints :int ((a :pointer) (b :pointer))
  (let ((x (cffi:mem-ref a :int))
        (y (cffi:mem-ref b :int)))
    (cond ((< x y) -1)
          ((> x y) 1)
          (t 0))))

(cffi:defcallback compare-ints-descending :int ((a :pointer) (b :pointer))
  (- (cffi:mem-ref b :int) (cffi:mem-ref a :int)))

(defun c-sort (numbers comparison)
  "Sort NUMBERS, a list of integers, with C's qsort and the callback COMPARISON, and return the
sorted list."
  (let ((count (length numbers)))
    (cffi:with-foreign-object (array :int count)
      (loop for number in numbers
            for index from 0
            do (setf (cffi:mem-aref array :int index) number))
      (cffi:foreign-funcall "qsort" :pointer array :size count :size (cffi:foreign-type-size :int)
                                    :pointer comparison :void)
      (loop for index below count collect (cffi:mem-aref array :int index)))))

(c-sort '(42 7 19 3 88 1) (cffi:callback compare-ints))

(c-sort '(42 7 19 3 88 1) (cffi:callback compare-ints-descending))
```

### What You Should See

```lisp
* (ql:quickload "cffi" :silent t)
("cffi")

* (cffi:defcallback compare-ints :int ((a :pointer) (b :pointer))
    (let ((x (cffi:mem-ref a :int))
          (y (cffi:mem-ref b :int)))
      (cond ((< x y) -1)
            ((> x y) 1)
            (t 0))))
COMPARE-INTS

* (cffi:defcallback compare-ints-descending :int ((a :pointer) (b :pointer))
    (- (cffi:mem-ref b :int) (cffi:mem-ref a :int)))
COMPARE-INTS-DESCENDING

* (defun c-sort (numbers comparison)
    "Sort NUMBERS, a list of integers, with C's qsort and the callback COMPARISON, and return the
sorted list."
    (let ((count (length numbers)))
      (cffi:with-foreign-object (array :int count)
        (loop for number in numbers
              for index from 0
              do (setf (cffi:mem-aref array :int index) number))
        (cffi:foreign-funcall "qsort" :pointer array :size count :size (cffi:foreign-type-size :int)
                                      :pointer comparison :void)
        (loop for index below count collect (cffi:mem-aref array :int index)))))
C-SORT

* (c-sort '(42 7 19 3 88 1) (cffi:callback compare-ints))
(1 3 7 19 42 88)

* (c-sort '(42 7 19 3 88 1) (cffi:callback compare-ints-descending))
(88 42 19 7 3 1)
```

`qsort`, written in C and knowing nothing of Lisp, called the Lisp callbacks as many times as it needed, and sorted the array both ways.  The descending callback subtracts instead of comparing, which is a common C idiom, and safe here only because the numbers are small; with numbers near the limits of an `int`, the subtraction would overflow, which is exactly the kind of mistake C makes easy and Lisp doesn't.

`defcallback` is a definer CFFI provides, as `defcfun` is, and the names it defines aren't Lisp functions: they're foreign functions written in Lisp, reachable from C through `cffi:callback`.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-04-memory/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-06-errors/">Next &raquo;</a><li>
</ul>
