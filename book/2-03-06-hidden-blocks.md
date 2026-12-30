<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Hidden Blocks</li>
</ol>

## Exercise 2.3.6

# Hidden Blocks


Most blocks in a Lisp program are written for you.  `defun` wraps the body of every function in a block named after the function, which is why `return-from` with the function's name works inside any `defun`.  `dolist`, `dotimes`, `do` and `loop` wrap themselves in a block named `nil`, and `(return value)` is just `(return-from nil value)`, so it leaves the innermost loop.

`macroexpand-1` shows them.  The expansions are SBCL's, and other implementations differ in their details, but the Standard requires the blocks themselves, so they're there on every implementation.

### In the REPL

```lisp
(macroexpand-1 '(defun ready-p (ship) (getf ship :ready)))

(macroexpand-1 '(dolist (x '(1 2 3)) (print x)))

(macroexpand-1 '(loop for x in '(1 2 3) do (print x)))

(macroexpand-1 '(return :done))

(defun count-to-limit (numbers limit)
  "Return how many of NUMBERS come before the first one above LIMIT."
  (let ((count 0))
    (dolist (n numbers)
      (when (> n limit)
        (return-from count-to-limit count))
      (incf count))
    count))

(count-to-limit '(1 2 3 10 4) 5)

(dolist (outer '(a b))
  (dolist (inner '(1 2 3))
    (when (= inner 2)
      (return))
    (print (list outer inner))))
```

### What You Should See

```lisp
* (macroexpand-1 '(defun ready-p (ship) (getf ship :ready)))
(PROGN
 (EVAL-WHEN (:COMPILE-TOPLEVEL) (SB-C:%COMPILER-DEFUN 'READY-P T NIL NIL))
 (SB-IMPL::%DEFUN 'READY-P
                  (SB-INT:NAMED-LAMBDA READY-P
                      (SHIP)
                    (BLOCK READY-P (GETF SHIP :READY)))))
T

* (macroexpand-1 '(dolist (x '(1 2 3)) (print x)))
(BLOCK NIL
  (LET ((#:LIST639 '(1 2 3)))
    (TAGBODY
     #:START640
      (UNLESS (ENDP #:LIST639)
        (LET ((X (TRULY-THE (MEMBER 3 2 1) (CAR #:LIST639))))
          (DECLARE (IGNORABLE X))
          (SETQ #:LIST639 (CDR #:LIST639))
          (TAGBODY (PRINT X)))
        (GO #:START640)))))
T

* (macroexpand-1 '(loop for x in '(1 2 3) do (print x)))
(BLOCK NIL
  (LET ((X NIL)
        (#:L641
         (SB-KERNEL:THE* (LIST :USE-ANNOTATIONS T :SOURCE-FORM '(1 2 3))
                         '(1 2 3))))
    (DECLARE (IGNORABLE #:L641)
             (IGNORABLE X))
    (TAGBODY
     SB-LOOP::NEXT-LOOP
      (SB-LOOP::LOOP-DESETQ X (CAR #:L641))
      (SB-LOOP::LOOP-DESETQ #:L641 (CDR #:L641))
      (PRINT X)
      (WHEN (ENDP #:L641) (GO SB-LOOP::END-LOOP))
      (GO SB-LOOP::NEXT-LOOP)
     SB-LOOP::END-LOOP)))
T

* (macroexpand-1 '(return :done))
(RETURN-FROM NIL :DONE)
T

* (defun count-to-limit (numbers limit)
    "Return how many of NUMBERS come before the first one above LIMIT."
    (let ((count 0))
      (dolist (n numbers)
        (when (> n limit)
          (return-from count-to-limit count))
        (incf count))
      count))
COUNT-TO-LIMIT

* (count-to-limit '(1 2 3 10 4) 5)
3

* (dolist (outer '(a b))
    (dolist (inner '(1 2 3))
      (when (= inner 2)
        (return))
      (print (list outer inner))))

(A 1)
(B 1)
NIL
```

The expansion of `defun` holds a `block` named `ready-p` around the body, inside the `lambda` that becomes the function.  `dolist` and `loop` expand into a `block nil` around a `tagbody`, as you saw in Exercise 2.2.8, and `return` expands into `return-from nil`.  That's the whole trick: the loops are structured because the `tagbody` is hidden inside a block, and the only exit you can name from outside is the block's.

`count-to-limit` leaves the whole function from inside the `dolist`, by naming the function's block.  The last example shows what `return` means in nested loops: it leaves the innermost block named `nil`, so each pass of the outer loop stops its inner loop at 2, and the outer loop carries on.  When you need to leave an outer loop from inside an inner one, `return` is the wrong tool, and Exercise 2.3.8 shows the right one.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-05-blocks/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-07-leaving-early/">Next &raquo;</a><li>
</ul>
