<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Case-Insensitive Tables with EQUALP</li>
</ol>

## Exercise 1.14.5

# Case-Insensitive Tables with EQUALP

When your keys are strings that people type, you often don't want to care about case.  An `equalp` table ignores it, because `equalp` does.

But as you saw in Exercise 1.13.6, `equalp` forgives more than case, and a table that uses it forgives those things, too.

### In the REPL

```lisp
(defparameter *cadets* (make-hash-table :test 'equalp))

(setf (gethash "Tex" *cadets*) :randolph)

(gethash "TEX" *cadets*)

(gethash "tex" *cadets*)

(setf (gethash "TEX" *cadets*) :aes-triplex)

(hash-table-count *cadets*)

(defparameter *orbits* (make-hash-table :test 'equalp))

(setf (gethash 3 *orbits*) :third)

(gethash 3.0 *orbits*)

(setf (gethash #\a *orbits*) :first)

(gethash #\A *orbits*)

(make-hash-table :test 'string-equal)
```

### What You Should See

```lisp
* (defparameter *cadets* (make-hash-table :test 'equalp))
*CADETS*

* (setf (gethash "Tex" *cadets*) :randolph)
:RANDOLPH

* (gethash "TEX" *cadets*)
:RANDOLPH
T

* (gethash "tex" *cadets*)
:RANDOLPH
T

* (setf (gethash "TEX" *cadets*) :aes-triplex)
:AES-TRIPLEX

* (hash-table-count *cadets*)
1

* (defparameter *orbits* (make-hash-table :test 'equalp))
*ORBITS*

* (setf (gethash 3 *orbits*) :third)
:THIRD

* (gethash 3.0 *orbits*)
:THIRD
T

* (setf (gethash #\a *orbits*) :first)
:FIRST

* (gethash #\A *orbits*)
:FIRST
T

* (make-hash-table :test 'string-equal)
;; Error (SIMPLE-ERROR): Unknown :TEST for MAKE-HASH-TABLE: STRING-EQUAL
```

`"Tex"`, `"TEX"` and `"tex"` are one key to `*cadets*`, so storing a value under `"TEX"` changed Tex's entry rather than adding another.

`*orbits*` shows the price.  To `equalp`, `3` and `3.0` are the same number, and `#\a` and `#\A` are the same character.  If your program needs to tell those apart, an `equalp` table will quietly mix them up.  Use one when you know that all of your keys are strings, and you know that you want case ignored.

You might think of asking for exactly what you want, `string-equal`, which only compares strings.  The Standard doesn't allow it: `eq`, `eql`, `equal` and `equalp` are the only tests it promises.  Some implementations, SBCL among them, let you define tests of your own, but code that relies on that won't run everywhere.  A portable alternative is to use an `equal` table, and to pass every key through `string-downcase`, which you met in Chapter 1.3, before you store it or look it up.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-04-choosing-test/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-06-lists-as-keys/">Next &raquo;</a><li>
</ul>
