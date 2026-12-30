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

(defparameter *felixs-ledger* (make-ledger))

(funcall (first *felixs-ledger*) 300)

(funcall (second *felixs-ledger*) 500)

(funcall (third *felixs-ledger*))

(defparameter *mordans-ledger* (make-ledger))

(funcall (third *mordans-ledger*))
```

### What You Should See

```lisp
* (defun make-ledger ()
    (let ((balance 0))
      (list (lambda (price) (decf balance price))
            (lambda (price) (incf balance price))
            (lambda () balance))))
MAKE-LEDGER

* (defparameter *felixs-ledger* (make-ledger))
*FELIXS-LEDGER*

* (funcall (first *felixs-ledger*) 300)
-300

* (funcall (second *felixs-ledger*) 500)
200

* (funcall (third *felixs-ledger*))
200

* (defparameter *mordans-ledger* (make-ledger))
*MORDANS-LEDGER*

* (funcall (third *mordans-ledger*))
0
```

`make-ledger` creates one binding of `balance` and three closures over it: one to buy, one to sell, and one to check the balance.  Felix buys a pistol for 300 and sells it for 500, and the third closure sees a balance of 200, because all three closures share the same `balance`.  Mordan's ledger came from a separate call, so it has a balance of its own, still 0.

Returning the closures in a list works, but `(first *felixs-ledger*)` doesn't say much about what it does.  Exercise 1.10.11 shows a tidier way to bundle closures that share state, and how closely that resembles an object.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-06-first-closure/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-08-bindings-not-values/">Next &raquo;</a><li>
</ul>
