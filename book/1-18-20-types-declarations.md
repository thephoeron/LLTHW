<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Types and Declarations</li>
</ol>

## Exercise 1.18.20

# Types and Declarations

You've used `declare` once already, to say that a parameter was ignored, in Exercise 1.17.10.  `declare` can also tell the compiler what *type* of value a variable will hold, using the type specifiers you learned with `typecase` in Exercise 1.15.15.  A compiler can use that promise to make faster code, and many will check it for you, too.  The special operator `the` makes the same kind of promise about the value of a single form.  You'll learn much more about types in Chapter 2.8; this exercise needs only the basics, because `loop` and Iterate treat type declarations in opposite ways.

### In the REPL

```lisp
(let ((n 5))
  (declare (type fixnum n))
  (* n 2))

(the fixnum (+ 1 2))

(defun mentions (string form)
  (search string (prin1-to-string (macroexpand-1 form))))

(mentions "(TYPE" '(loop for i from 1 to 3 sum i))

(mentions "FIXNUM" '(iter (for i from 1 to 3) (sum i)))

(mentions "FIXNUM" '(iter (for (the fixnum i) from 1 to 3) (sum i)))

(mentions "FIXNUM" '(iter (declare (declare-variables))
                          (for (the fixnum i) from 1 to 3)
                          (sum i)))

(mentions "FIXNUM" '(iter (for i from 1 to 3)
                          (declare (fixnum i))
                          (sum i)))
```

### What You Should See

```lisp
* (let ((n 5))
    (declare (type fixnum n))
    (* n 2))
10

* (the fixnum (+ 1 2))
3

* (defun mentions (string form)
    (search string (prin1-to-string (macroexpand-1 form))))
MENTIONS

* (mentions "(TYPE" '(loop for i from 1 to 3 sum i))
66

* (mentions "FIXNUM" '(iter (for i from 1 to 3) (sum i)))
NIL

* (mentions "FIXNUM" '(iter (for (the fixnum i) from 1 to 3) (sum i)))
NIL

* (mentions "FIXNUM" '(iter (declare (declare-variables))
                            (for (the fixnum i) from 1 to 3)
                            (sum i)))
80

* (mentions "FIXNUM" '(iter (for i from 1 to 3)
                            (declare (fixnum i))
                            (sum i)))
40
```

The first form declares that `n` will always hold a `fixnum`, a small integer that fits in a machine word, and the second promises that `(+ 1 2)` returns one.  The answers are the same as they would be without the declarations; what changes is what the compiler is allowed to assume.  If you break the promise, the Standard says the consequences are undefined, which is why declarations are something to add with care.

To see what each macro does with types, `mentions` expands a form with `macroexpand-1`, as you learned in Chapter 1.11, prints the expansion to a string, and searches it.  It returns where it found the text, or `NIL` if it isn't there.  The `loop` expansion contains a type declaration, even though you didn't ask for one: SBCL's `loop`, like many others, declares the types of the variables it makes for you.

Iterate never does that unless you ask.  Its manual explains why: a declaration you didn't write can hide an error, by letting the compiler skip a check, and the problem is hard to find because you can't see the declaration in your own code.  So the plain `iter` has no `FIXNUM` in it.  Even `(the fixnum i)` in a driver doesn't produce a declaration by itself; it only tells Iterate the type, for when you ask.  You ask by putting `(declare (declare-variables))` at the top level of the `iter`, and then Iterate declares the types of all its variables, including the hidden ones it makes for its own use.  An ordinary `declare` of one of your own variables, as in the last form, is always passed through to the code Iterate generates, wherever you put it in the body.

If you want Iterate to declare its variables in every `iter`, the manual describes a variable, `iterate::*always-declare-variables*`, that does it; but notice that it isn't exported, which is a hint that you'll rarely need it.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-19-code-movement/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-21-own-clauses/">Next &raquo;</a><li>
</ul>
