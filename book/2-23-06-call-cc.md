<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Continuations as Values</li>
</ol>

## Exercise 2.23.6

# Continuations as Values


Scheme gives its programs their own continuations with `call-with-current-continuation`, usually written `call/cc`.  It takes a procedure of one argument and calls it with the current continuation, packaged as a procedure: call that, with a value, at any time, and the value goes to wherever the call to `call/cc` was going to send its own, abandoning whatever the program was doing instead.  It's an escape, like Common Lisp's `return-from` or `throw`, but it's a value, so it can be stored and called again after the call to `call/cc` has returned, which no Common Lisp construct allows.

In `tower.lisp`, `call/cc` is three lines, because the interpreter already holds every continuation as a closure.  It's a control primitive, wrapping the continuation of its call in a `continuation` structure, which `apply-procedure` already knows how to call: by passing the argument to the wrapped closure and ignoring the continuation of the call that invoked it.

Add to the end of `tower.lisp`:

```lisp
(push (cons 'call/cc (make-control :function (lambda (args env k)
                                                (apply-procedure (first args)
                                                                 (list (make-continuation :k k))
                                                                 env k))))
      *primitives*)
```

### In the REPL

```lisp
(load "tower.lisp")

(run '(+ 1 (call/cc (lambda (k) (+ 10 (k 2))))))

(run '(define product-of
        (lambda (numbers exit)
          (if (null numbers)
              1
              (if (= (first numbers) 0)
                  (exit 0)
                  (* (first numbers) (product-of (rest numbers) exit)))))))

(run '(define product (lambda (numbers) (call/cc (lambda (exit) (product-of numbers exit))))))

(run '(product (list 1 2 3 4 5)))

(setf *steps* 0)

(run '(product (list 0 2 3 4 5)))

*steps*

(run '(define again nil))

(run '(list 'round (call/cc (lambda (k) (set! again k) 1))))

(run '(again 2))

(run '(again 3))
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (run '(+ 1 (call/cc (lambda (k) (+ 10 (k 2))))))
3

* (run '(define product-of
          (lambda (numbers exit)
            (if (null numbers)
                1
                (if (= (first numbers) 0)
                    (exit 0)
                    (* (first numbers) (product-of (rest numbers) exit)))))))
PRODUCT-OF

* (run '(define product (lambda (numbers) (call/cc (lambda (exit) (product-of numbers exit))))))
PRODUCT

* (run '(product (list 1 2 3 4 5)))
120

* (setf *steps* 0)
0

* (run '(product (list 0 2 3 4 5)))
0

* *steps*
30

* (run '(define again nil))
AGAIN

* (run '(list 'round (call/cc (lambda (k) (set! again k) 1))))
(ROUND 1)

* (run '(again 2))
(ROUND 2)

* (run '(again 3))
(ROUND 3)
```

In the first form, calling `k` with 2 abandoned the addition of 10 and gave 2 to the addition of 1.  `product` used its continuation to stop multiplying the moment it met a zero, and took only a few dozen steps to find it at the front of the list.

The last three forms are the ones Common Lisp can't do.  The continuation of `call/cc` in the `list` form was stored in `again`, and calling it later, from a different call to `run`, went back into the earlier computation: the `list` was built again, with the new value in place of 1, and the result came back from the new call to `run`.  The continuation had outlived the computation it belonged to, because it was a closure, held by a variable, and nothing about it depended on the Common Lisp stack.

Continuations are the third thing reflection hands to a program, with its expressions and its environment, and now the interpreter can hand over all three.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-05-cps/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-07-reification/">Next &raquo;</a><li>
</ul>
