<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Global State</li>
</ol>

## Exercise 2.2.13

# Global State


Special variables are the state of a whole program.  `defvar` makes one and sets its value only if it doesn't have one yet, so reloading a file keeps the state; `defparameter` sets it every time, so reloading resets it.  Any function can read a special variable or change it with `setf`, and any function can *rebind* it with `let`, which changes its value for the extent of one call, and restores it afterwards however the call ends.

Rebinding is the safe way to use global state.  Assigning is the risky way, because every other part of the program that reads the variable sees the change.

### In the REPL

```lisp
(defvar *tax-rate* 10
  "The Authority's tax on a lunch, in percent.")

(defun lunch-price (base)
  "Return the price of a lunch costing BASE, with *TAX-RATE* added."
  (+ base (round (* base *tax-rate*) 100)))

(lunch-price 25)

(let ((*tax-rate* 0))
  (lunch-price 25))

*tax-rate*

(handler-case
    (let ((*tax-rate* 50))
      (error "The Warden changed his mind."))
  (error () 'refused))

*tax-rate*

(defun raise-taxes ()
  "Raise *TAX-RATE* for everyone, the way the Authority does it."
  (setf *tax-rate* (* 2 *tax-rate*)))

(list (lunch-price 25) (progn (raise-taxes) (lunch-price 25)))

(defvar *tax-rate* 5)

*tax-rate*
```

### What You Should See

```lisp
* (defvar *tax-rate* 10
    "The Authority's tax on a lunch, in percent.")
*TAX-RATE*

* (defun lunch-price (base)
    "Return the price of a lunch costing BASE, with *TAX-RATE* added."
    (+ base (round (* base *tax-rate*) 100)))
LUNCH-PRICE

* (lunch-price 25)
27

* (let ((*tax-rate* 0))
    (lunch-price 25))
25

* *tax-rate*
10

* (handler-case
      (let ((*tax-rate* 50))
        (error "The Warden changed his mind."))
    (error () 'refused))
REFUSED

* *tax-rate*
10

* (defun raise-taxes ()
    "Raise *TAX-RATE* for everyone, the way the Authority does it."
    (setf *tax-rate* (* 2 *tax-rate*)))
RAISE-TAXES

* (list (lunch-price 25) (progn (raise-taxes) (lunch-price 25)))
(27 30)

* (defvar *tax-rate* 5)
*TAX-RATE*

* *tax-rate*
20
```

The `let` gives `lunch-price` a tax rate of 0 for one call, and `*tax-rate*` is 10 again afterwards, even when the body leaves by an error, because the binding is undone as the stack unwinds.  That's the same mechanism as `progv` in the last exercise, and it's what makes special variables useful for settings like `*print-base*`: a part of the program can change one for itself without changing it for everyone else.

`raise-taxes` is the other way.  It assigns to the variable instead of rebinding it, so every part of the program that calls `lunch-price` from now on pays twice the tax, including parts that were written before anyone thought of `raise-taxes`.  That's what global state costs: once two parts of a program share a variable, neither can be understood without the other, and a bug in one shows up in the other.

The last `defvar` does nothing to the value, because `*tax-rate*` already has one, so it stays 20.  That's the behaviour you want for state that has to survive reloading a file, and the one that surprises you when you change a `defvar` and expect the new value: use `defparameter`, or `setf`, for that.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-12-progv/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-14-tiny-basic/">Next &raquo;</a><li>
</ul>
