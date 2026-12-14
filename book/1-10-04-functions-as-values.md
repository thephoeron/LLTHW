<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Functions as Values, Revisited</li>
</ol>

## Exercise 1.10.4

# Functions as Values, Revisited

In Chapter 1.9, you learned that a function is an object, which you can store in a variable and call with `funcall`.  Since it's an object like any other, a function can also be an element of a list, or the value returned by another function.  Functions that can be used in every way that other values can are called *first-class* functions.

### In the REPL

```lisp
(defparameter *twins* (list #'string-upcase #'string-capitalize))

(funcall (first *twins*) "castor")

(funcall (second *twins*) "pollux")

(defun pick-voice (loud)
  (if loud
      #'string-upcase
      #'string-downcase))

(funcall (pick-voice t) "Flat cats for sale!")

(funcall (pick-voice nil) "Flat cats for sale!")
```

### What You Should See

```lisp
* (defparameter *twins* (list #'string-upcase #'string-capitalize))
*TWINS*

* (funcall (first *twins*) "castor")
"CASTOR"

* (funcall (second *twins*) "pollux")
"Pollux"

* (defun pick-voice (loud)
    (if loud
        #'string-upcase
        #'string-downcase))
PICK-VOICE

* (funcall (pick-voice t) "Flat cats for sale!")
"FLAT CATS FOR SALE!"

* (funcall (pick-voice nil) "Flat cats for sale!")
"flat cats for sale!"
```

`*twins*` is a list of two functions, the standard `string-upcase` and `string-capitalize`, and `funcall` calls whichever one `first` or `second` picks out.  `pick-voice` returns a function, chosen by its argument, and `funcall` calls the result straight away.

None of these functions is a closure: `string-upcase`, `string-capitalize` and `string-downcase` are global functions, and they don't depend on anything from the place where they were picked.  That's the step the next two exercises take.  Exercise 1.13.4 comes back to first-class functions once more, alongside the separate namespaces for functions and variables.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-03-pure-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-05-higher-order-functions/">Next &raquo;</a><li>
</ul>
