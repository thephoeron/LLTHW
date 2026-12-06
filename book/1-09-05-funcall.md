<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">FUNCALL</li>
</ol>

## Exercise 1.9.5

# FUNCALL

`funcall` calls a function designator with the arguments you list after it, one by one.  It's how you call a function whose name you don't know when you write the code: one stored in a variable, returned by another function, or picked out of a data structure.

### In the REPL

```lisp
(funcall #'+ 1 2 3)

(defparameter *scoring*
  (list :bridge (lambda (tricks) (* tricks 30))
        :hearts (lambda (tricks) (- tricks))))

(funcall (getf *scoring* :bridge) 4)

(funcall (getf *scoring* :hearts) 4)

(funcall (lambda () "no arguments at all"))
```

### What You Should See

```lisp
* (funcall #'+ 1 2 3)
6

* (defparameter *scoring*
    (list :bridge (lambda (tricks) (* tricks 30))
          :hearts (lambda (tricks) (- tricks))))
*SCORING*

* (funcall (getf *scoring* :bridge) 4)
120

* (funcall (getf *scoring* :hearts) 4)
-4

* (funcall (lambda () "no arguments at all"))
"no arguments at all"
```

`(funcall #'+ 1 2 3)` is only a roundabout way of writing `(+ 1 2 3)`, but the next example shows why `funcall` matters.  `*scoring*` is a property list, like the ones in Chapter 1.5, whose values are anonymous functions: a simplified bridge score that counts 30 points a trick, and a hearts score, where every trick costs you a point.  `getf` picks a function out of the list, and `funcall` calls it.  The code that does the calling never needs to know which game it's scoring---an idea you'll see again in the next chapter, on closures.

A function can take no arguments at all, and then `funcall` takes just the function.  How many arguments a function will accept, and how it binds them, is up to its lambda list, and the rest of this chapter is about exactly that.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-04-function-designators/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-06-apply/">Next &raquo;</a><li>
</ul>
