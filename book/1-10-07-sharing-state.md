<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Closures Sharing State</li>
</ol>

## Exercise 1.10.7

# Closures Sharing State

Closures created in the same environment share the bindings in it.  When one of them changes a variable, the others see the change, because there's only one binding.  This is how you give a piece of private state several operations.

### In the REPL

```lisp
(defun make-ledger ()
  (let ((balance 0))
    (list (lambda (price) (decf balance price))
          (lambda (price) (incf balance price))
          (lambda () balance))))

(defparameter *twins-ledger* (make-ledger))

(funcall (first *twins-ledger*) 300)

(funcall (second *twins-ledger*) 500)

(funcall (third *twins-ledger*))

(defparameter *hazels-ledger* (make-ledger))

(funcall (third *hazels-ledger*))
```

### What You Should See

```lisp
* (defun make-ledger ()
    (let ((balance 0))
      (list (lambda (price) (decf balance price))
            (lambda (price) (incf balance price))
            (lambda () balance))))
MAKE-LEDGER

* (defparameter *twins-ledger* (make-ledger))
*TWINS-LEDGER*

* (funcall (first *twins-ledger*) 300)
-300

* (funcall (second *twins-ledger*) 500)
200

* (funcall (third *twins-ledger*))
200

* (defparameter *hazels-ledger* (make-ledger))
*HAZELS-LEDGER*

* (funcall (third *hazels-ledger*))
0
```

`make-ledger` creates one binding of `balance` and three closures over it: one to buy, one to sell, and one to check the balance.  Castor and Pollux spend 300 on bicycles and sell them on Mars for 500, and the third closure sees a balance of 200, because all three closures share the same `balance`.  Hazel's ledger came from a separate call, so it has a balance of its own, still 0.

Returning the closures in a list works, but `(first *twins-ledger*)` doesn't say much about what it does.  Exercise 1.10.11 shows a tidier way to bundle closures that share state, and how closely that resembles an object.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-06-first-closure/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-08-bindings-not-values/">Next &raquo;</a><li>
</ul>
