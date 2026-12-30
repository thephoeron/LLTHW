<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Equational Reasoning</li>
</ol>

## Exercise 2.4.3

# Equational Reasoning


With referential transparency, you can prove things about pure programs by substitution.  Here's a small proof.  `(reverse (reverse list))` is `list` for every list: reversing a list puts its last element first, and reversing that puts it last again, and the same for every element.  No step of that argument depends on when the code runs or what else has happened, because `reverse` has no hidden state.

A more useful law: mapping `g` over a list and then mapping `f` over the result is the same as mapping the composition of `f` and `g` once.  A compiler that knows this can turn two passes into one, and you'll make Anne's pipeline language do exactly that in Exercise 2.4.18.  Before relying on a law, check it, and FiveAM's `for-all`, from Exercise 1.20.17, checks it on a hundred random lists.

### In the REPL

```lisp
(ql:quickload '("fiveam" "alexandria") :silent t)

(defparameter *lists* (5am:gen-list :elements (5am:gen-integer :min -100 :max 100))
  "A generator of random lists of integers.")

(5am:test reverse-twice
  "Reversing a list twice gives the list back."
  (5am:for-all ((list *lists*))
    (5am:is (equal list (reverse (reverse list))))))

(5am:test map-fusion
  "Two MAPCARs in a row equal one MAPCAR of the composed function."
  (5am:for-all ((list *lists*))
    (5am:is (equal (mapcar #'1+ (mapcar #'abs list))
                   (mapcar (alexandria:compose #'1+ #'abs) list)))))

(5am:run! 'reverse-twice)

(5am:run! 'map-fusion)

(let ((counter 0))
  (flet ((tick (x) (incf counter) (+ x counter)))
    (list (mapcar #'tick (mapcar #'tick '(10 20 30)))
          (progn (setf counter 0)
                 (mapcar (alexandria:compose #'tick #'tick) '(10 20 30))))))
```

### What You Should See

```lisp
* (ql:quickload '("fiveam" "alexandria") :silent t)
("fiveam" "alexandria")

* (defparameter *lists* (5am:gen-list :elements (5am:gen-integer :min -100 :max 100))
    "A generator of random lists of integers.")
*LISTS*

* (5am:test reverse-twice
    "Reversing a list twice gives the list back."
    (5am:for-all ((list *lists*))
      (5am:is (equal list (reverse (reverse list))))))
REVERSE-TWICE

* (5am:test map-fusion
    "Two MAPCARs in a row equal one MAPCAR of the composed function."
    (5am:for-all ((list *lists*))
      (5am:is (equal (mapcar #'1+ (mapcar #'abs list))
                     (mapcar (alexandria:compose #'1+ #'abs) list)))))
MAP-FUSION

* (5am:run! 'reverse-twice)

Running test REVERSE-TWICE .....................................................................................................
 Did 1 check.
    Pass: 1 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (5am:run! 'map-fusion)

Running test MAP-FUSION .....................................................................................................
 Did 1 check.
    Pass: 1 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (let ((counter 0))
    (flet ((tick (x) (incf counter) (+ x counter)))
      (list (mapcar #'tick (mapcar #'tick '(10 20 30)))
            (progn (setf counter 0)
                   (mapcar (alexandria:compose #'tick #'tick) '(10 20 30))))))
((15 27 39) (13 27 41))
```

Both laws hold on every random list `for-all` tried.  A hundred passing cases isn't a proof, but the substitution argument is, and the tests are a check that you wrote down the law you meant.

The last example shows why the law needs purity.  `tick` adds a counter to its argument and increments the counter, so the order of the calls changes the answer.  Two `mapcar`s run `tick` on every element and then on every element again; the fused version runs it twice on the first element before moving to the second.  The results differ, `(15 27 39)` against `(13 27 41)`, so with an impure function, fusion is a bug, and a compiler that wanted to fuse would have to prove first that the functions were pure.

In the pure frame, laws like these are free: every one you know about lists, numbers and functions holds in your program, so you can rewrite code into a clearer or faster form and know that the meaning didn't change.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-02-transparency/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-04-immutable/">Next &raquo;</a><li>
</ul>
