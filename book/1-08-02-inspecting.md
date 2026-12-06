<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Inspecting Objects: DESCRIBE and INSPECT</li>
</ol>

## Exercise 1.8.2

# Inspecting Objects: DESCRIBE and INSPECT

When you want to know what Lisp knows about an object, ask it.  `describe` prints a description of any object, and `inspect` opens an interactive browser on it, which you'll use again in Exercise 1.13.3.  `inspect` shows a numbered list of the object's parts and gives you a new prompt, `>`.  Type a number to inspect that part, `u` to go back up a level, and `q` to return to the REPL.  When you get to the `>` prompt, type `0`, then `u`, then `q`, one per line.

### In the REPL

```lisp
(defparameter *gear* (list "Oscar" "Madame Pompadour" "happy thing"))

(describe '*gear*)

(inspect *gear*)

(first *gear*)
```

### What You Should See

```lisp
* (defparameter *gear* (list "Oscar" "Madame Pompadour" "happy thing"))
*GEAR*

* (describe '*gear*)
COMMON-LISP-USER::*GEAR*
  [symbol]

*GEAR* names a special variable:
  Value: ("Oscar" "Madame Pompadour" "happy thing")

* (inspect *gear*)

The object is a proper list of length 3.
0. 0: "Oscar"
1. 1: "Madame Pompadour"
2. 2: "happy thing"
> 0

The object is a (VECTOR CHARACTER) of length 5.
0. #\O
1. #\s
2. #\c
3. #\a
4. #\r
> u

The object is a proper list of length 3.
0. 0: "Oscar"
1. 1: "Madame Pompadour"
2. 2: "happy thing"
> q

* (first *gear*)
"Oscar"
```

`describe` tells you that `*gear*` is a symbol, that it names a special variable---that's what `defparameter` made it---and what the variable's value is.  `inspect` goes the other way: it starts from the value, the list, and shows you its elements.  Choosing `0` takes you into the first element, the string `"Oscar"`, which turns out to be a vector of five characters, as you learned in Chapter 1.7.  `u` takes you back up to the list, and `q` back to the REPL.

These are tools for you, not for your programs: the Standard leaves what `describe` and `inspect` print, and how you move around in `inspect`, to each implementation.  The transcript is SBCL's, and yours will look different in another Lisp.  Whatever your implementation, though, they are the quickest way to answer the question "what is this thing?" when you're working at the REPL.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-01-symbols-variables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-03-binding-assignment/">Next &raquo;</a><li>
</ul>
