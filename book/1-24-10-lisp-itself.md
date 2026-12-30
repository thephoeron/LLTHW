<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Asking Lisp about Itself</li>
</ol>

## Exercise 1.24.10

# Asking Lisp about Itself

There's one more thing that your program can ask about: the Lisp that it's running in, and the computer underneath.

### In the REPL

```lisp
(lisp-implementation-type)

(lisp-implementation-version)

(machine-type)

(software-type)

(find :ansi-cl *features*)

(find :mars *features*)

(defun home-lisp ()
  #+sbcl :sbcl
  #+lispworks :lispworks
  #-(or sbcl lispworks) :somewhere-else)

(home-lisp)

(let ((*features* (cons :mars *features*)))
  (read-from-string "(#+mars sols #-mars days)"))

(read-from-string "(#+mars sols #-mars days)")

(room nil)
```

### What You Should See

```lisp
* (lisp-implementation-type)
"SBCL"

* (lisp-implementation-version)
"2.6.11"

* (machine-type)
"X86-64"

* (software-type)
"Linux"

* (find :ansi-cl *features*)
:ANSI-CL

* (find :mars *features*)
NIL

* (defun home-lisp ()
    #+sbcl :sbcl
    #+lispworks :lispworks
    #-(or sbcl lispworks) :somewhere-else)
HOME-LISP

* (home-lisp)
:SBCL

* (let ((*features* (cons :mars *features*)))
    (read-from-string "(#+mars sols #-mars days)"))
(SOLS)
25

* (read-from-string "(#+mars sols #-mars days)")
(DAYS)
25

* (room nil)
Dynamic space usage is:   29,830,080 bytes.
Immobile space usage is:  15,487,312 bytes (15,056 bytes overhead).
Read-only space usage is:  9,790,480 bytes.
Static space usage is:         2,752 bytes.
Control stack usage is:        2,624 bytes.
Binding stack usage is:          384 bytes.
Control and binding stack usage is for the current thread only.
Garbage collection is currently enabled.
```

Your answers will be different, of course.  That's the point of asking.  Any of the first four may also be `NIL`, if your Lisp doesn't know.  They're what you should put at the top of a bug report, before anybody has to ask you for them.

`*features*` is a list of keywords that say what your Lisp is, and what it can do.  Libraries add to it as well.  The reader uses it for `#+` and `#-`: `#+sbcl` keeps the next form if `:sbcl` is in the list, and `#-sbcl` keeps it if it isn't.  You can combine them with `and`, `or` and `not`.  Now you can see why `#+(or)` hides a form, in Exercise 1.24.1.  An `or` with nothing in it is never true.

This all happens while your code is being *read*.  By the time that `home-lisp` was defined, there was only one keyword left in it.  Adding a feature afterwards won't change it.  It does change the next thing that's read, as the two forms about Mars show.

Use `#+` as little as you can.  Every one is a piece of your program that you can't test on your own computer.  When you do need one, wrap it in a small function, like `home-lisp`, so that it's all in one place and the rest of your code never has to know.  Better still, look for a library that's done it for you, such as UIOP, from Chapter 1.12.

`room` tells you how much memory your Lisp is using.  With `nil`, it keeps the answer short.  Try `(room t)`, and it'll go into detail.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-09-packages/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-11-unreadable/">Next &raquo;</a><li>
</ul>
