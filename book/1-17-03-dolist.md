<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">DOLIST</li>
</ol>

## Exercise 1.17.3

# DOLIST

`dolist` binds a variable to each element of a list in turn, and evaluates its body once for each.  Like `dotimes`, it takes an optional result form, and returns `NIL` without one.

### In the REPL

```lisp
(dolist (name '(jane bartender pops-place))
  (print name))

(let ((count 0))
  (dolist (year '(1945 1963 1964 1970) count)
    (when (< year 1964)
      (incf count))))

(let ((later '()))
  (dolist (year '(1945 1963 1964 1970 1985) (reverse later))
    (when (> year 1963)
      (push year later))))

(dolist (x '(a b c) x))

(dolist (c "Jane")
  (print c))
```

### What You Should See

```lisp
* (dolist (name '(jane bartender pops-place))
    (print name))

JANE 
BARTENDER 
POPS-PLACE 
NIL

* (let ((count 0))
    (dolist (year '(1945 1963 1964 1970) count)
      (when (< year 1964)
        (incf count))))
2

* (let ((later '()))
    (dolist (year '(1945 1963 1964 1970 1985) (reverse later))
      (when (> year 1963)
        (push year later))))
(1964 1970 1985)

* (dolist (x '(a b c) x))
NIL

* (dolist (c "Jane")
    (print c))
;; Error (TYPE-ERROR): The value "Jane" is not of type LIST
```

The first form prints each symbol, using `print` from Chapter 1.2.  The second counts the years before 1964, and returns the count from its result form.

The third shows a common pattern: `dolist` doesn't build a list for you, so you `push` the elements you want onto a list of your own, as you learned in Exercise 1.4.10, and reverse it at the end, since `push` adds each new element to the front.  The original list is left exactly as it was.  That matters, because the Standard says the consequences are undefined if the body of a `dolist` changes the list it's walking down---by adding or removing conses with destructive functions, for example.  It may work, crash, or quietly skip elements, depending on your implementation.  Collect what you need in a new list instead, and be careful about shared structure, as Exercise 1.4.18 warned you.

The fourth form shows what the variable holds when the result form is evaluated: `NIL`, not the last element.  And `dolist` only works on lists.  A string is a sequence, but it isn't a list, so the last form signals a type error.  You'll see how to walk down strings and vectors with `map` in Exercise 1.17.11, and with `loop` in Exercise 1.17.18.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-02-dotimes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-04-do/">Next &raquo;</a><li>
</ul>
