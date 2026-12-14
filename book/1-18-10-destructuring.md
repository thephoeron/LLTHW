<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Destructuring</li>
</ol>

## Exercise 1.18.10

# Destructuring

Wherever a driver or `with` takes a variable, you can give it a pattern of variables instead, and Iterate will take each value apart to fit, as `loop` did with a list of pairs in Exercise 1.17.18.  This is called *destructuring*.  A pattern is a list, or a dotted pair, or a tree of them, with variables where you want the pieces to go.  Iterate also has `dsetq`, which takes a value apart the same way in the body of the iteration.

### In the REPL

```lisp
(defparameter *roles*
  '((mike . martian) (jill . nurse) (ben . reporter) (jubal . lawyer)))

(iter (for (name . role) in *roles*)
      (collect name))

(iter (for (nil . role) in *roles*)
      (collect role))

(iter (for (name role) in '((anne witness) (duke engineer)))
      (collect (list role name)))

(iter (for ((first . last) role) in '(((jubal . harshaw) lawyer)))
      (collect (list first last role)))

(iter (with (name role))
      (for pair in *roles*)
      (dsetq (name . role) pair)
      (when (eq role 'nurse)
        (collect name)))
```

### What You Should See

```lisp
* (defparameter *roles*
    '((mike . martian) (jill . nurse) (ben . reporter) (jubal . lawyer)))
*ROLES*

* (iter (for (name . role) in *roles*)
        (collect name))
(MIKE JILL BEN JUBAL)

* (iter (for (nil . role) in *roles*)
        (collect role))
(MARTIAN NURSE REPORTER LAWYER)

* (iter (for (name role) in '((anne witness) (duke engineer)))
        (collect (list role name)))
((WITNESS ANNE) (ENGINEER DUKE))

* (iter (for ((first . last) role) in '(((jubal . harshaw) lawyer)))
        (collect (list first last role)))
((JUBAL HARSHAW LAWYER))

* (iter (with (name role))
        (for pair in *roles*)
        (dsetq (name . role) pair)
        (when (eq role 'nurse)
          (collect name)))
(JILL)
```

`*roles*` is an alist, which you learned about in Chapter 1.5: a list of dotted pairs.  The pattern `(name . role)` matches each pair, so `name` gets its `car` and `role` its `cdr`.  When you don't need one of the pieces, put `nil` in its place, as in the second form, and Iterate won't bind a variable for it at all.

A proper list needs a pattern that's a proper list, too: `(name role)` takes the first two elements of each list.  And patterns can nest as deeply as the data does, as in the fourth form, which takes apart a list whose first element is itself a dotted pair.

`dsetq` is destructuring assignment.  It takes the same kind of pattern, and sets each variable in it to the matching piece of the value, the way `setq` sets one variable.  Like `setq`, it only sets variables; it doesn't bind them.  So the last form binds `name` and `role` first, with `with`: given a list of symbols and no value, `with` binds each of them to `NIL`.  If you leave the `with` out, `dsetq` sets global variables named `name` and `role` instead, and your Lisp warns you about undefined variables, just as it would for `setq`.  Use `dsetq` when the value you want to take apart isn't the value of a driver, or when you only need to take it apart some of the time.

If you've used `destructuring-bind`, you'll find Iterate's patterns simpler.  They're just trees of variables: there's no `&optional`, `&rest` or `&key` from the lambda lists of Chapter 1.9, so when you need those, use `destructuring-bind` in the body instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-09-binding-setting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-11-accumulations/">Next &raquo;</a><li>
</ul>
