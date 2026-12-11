<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-conditionals/">Conditionals</a></li>
  <li class="active">Comparing Numbers</li>
</ol>

## Exercise 1.15.8

# Comparing Numbers

You've used `<` and `>` since Chapter 1.6, but Common Lisp's numeric comparisons do more than you might expect.  `=`, `/=`, `<`, `>`, `<=` and `>=` all take any number of arguments, and they compare numbers by their mathematical value, whatever their types.  Alongside them are a handful of one-argument predicates for the most common questions: `zerop`, `plusp`, `minusp`, `evenp` and `oddp`.

### In the REPL

```lisp
(= 3 3.0 3/1)

(= 0.0 -0.0)

(= 1/10 0.1)

(= 1/2 0.5)

(/= 1 2 3)

(/= 1 2 1)

(< 1 2 3)

(< 1 3 2)

(<= 1 1 2)

(> 160 100)

(zerop 0.0)

(plusp -3)

(minusp -3)

(oddp 7)

(= #c(1 2) #c(1 2))

(< #c(1 2) 3)

(= 'gail 'gail)
```

### What You Should See

```lisp
* (= 3 3.0 3/1)
T

* (= 0.0 -0.0)
T

* (= 1/10 0.1)
NIL

* (= 1/2 0.5)
T

* (/= 1 2 3)
T

* (/= 1 2 1)
NIL

* (< 1 2 3)
T

* (< 1 3 2)
NIL

* (<= 1 1 2)
T

* (> 160 100)
T

* (zerop 0.0)
T

* (plusp -3)
NIL

* (minusp -3)
T

* (oddp 7)
T

* (= #c(1 2) #c(1 2))
T

* (< #c(1 2) 3)
;; Error (TYPE-ERROR): The value #C(1 2) is not of type REAL

* (= 'gail 'gail)
;; Error (TYPE-ERROR): The value GAIL is not of type NUMBER
```

`=` says `3`, `3.0` and `3/1` are all the same number, which `eql` would never do.  `(< 1 2 3)` asks whether the numbers are in increasing order, all at once, which saves you from writing `(and (< 1 2) (< 2 3))`.  `/=` is the odd one out: it's true only when *no two* arguments are equal, so `(/= 1 2 1)` is false even though neighbouring arguments differ.

`=` also says `0.0` and `-0.0` are the same number, where `eql` said they weren't, and that `1/2` equals `0.5`.  But it says `1/10` doesn't equal `0.1`.  When the Standard compares a float and a rational, it converts the float to a rational first, and the float `0.1` isn't exactly one tenth---it.s the nearest binary fraction to it, as you saw in Exercise 1.6.7.  `0.5` is an exact binary fraction, so it passes.  Never use `=` to test floats you've calculated for equality; test whether they're close enough instead.

`=` compares complex numbers, but the ordering comparisons need *real* numbers, so `<` signals a `type-error` for `#c(1 2)`.  And none of them accept anything that isn't a number at all, like the symbol `gail`.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-07-choosing-equality/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-09-comparing-characters-strings/">Next &raquo;</a><li>
</ul>
