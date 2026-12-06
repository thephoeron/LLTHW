<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">Function and Variable Namespaces, Revisited</li>
</ol>

## Exercise 1.13.3

# Function and Variable Namespaces, Revisited

Common Lisp has separate namespaces for functions and variables, so the same symbol can name a function and a variable at the same time.  Lisp tells them apart by where the symbol appears: as the first element of a form that is evaluated, it means the function; anywhere else, it means the variable.

You can look inside any object with `inspect`.  For a symbol, it shows a numbered menu of the symbol's parts, including its value and its function, and gives you a new prompt, `>`.  Type a number to inspect that part, `u` to go back up a level, and `q` to return to the REPL.  When you get to the `>` prompt, type the commands shown in the transcript, one per line.

### In the REPL

```lisp
(defparameter nonce 1.4)

(defun nonce (n)
  (* (random 128) n))

(inspect 'nonce)

(nonce nonce)
```

### What You Should See

```lisp
* (defparameter nonce 1.4)
NONCE

* (defun nonce (n)
    (* (random 128) n))
NONCE

* (inspect 'nonce)

The object is a SYMBOL.
0. Name: "NONCE"
1. Package: #<PACKAGE "COMMON-LISP-USER">
2. Value: 1.4
3. Function: #<FUNCTION NONCE>
4. Plist: NIL
> 2

The object is an ATOM:
  1.4
> u

The object is a SYMBOL.
0. Name: "NONCE"
1. Package: #<PACKAGE "COMMON-LISP-USER">
2. Value: 1.4
3. Function: #<FUNCTION NONCE>
4. Plist: NIL
> 3

The object is a FUNCTION named NONCE.
0. Lambda-list: (N)
1. Ftype: (FUNCTION (T) (VALUES NUMBER &OPTIONAL))
> 0

The object is a CONS.
0. CAR: N
1. CDR: NIL
> u

The object is a FUNCTION named NONCE.
0. Lambda-list: (N)
1. Ftype: (FUNCTION (T) (VALUES NUMBER &OPTIONAL))
> q

* (nonce nonce)
128.8
```

`nonce` is a variable whose value is `1.4`, and a function that multiplies its argument by a random number.  `inspect` shows both, side by side, as parts of the same symbol: item 2 is its value, and item 3 is its function.  Choosing `3` and then `0` takes you into the function's lambda list, `(N)`.  The variable doesn't have earmuffs here, so that you can see one symbol doing both jobs; in your own code, give special variables earmuffs.

In `(nonce nonce)`, the first `nonce` is in the function position and the second isn't, so Lisp calls the function with the variable's value.  Your result will be different, because it's random.  What `inspect` shows, and how you move around in it, is left to each implementation by the Standard; this transcript is SBCL's.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-02-implicit-scope/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-04-first-class-functions/">Next &raquo;</a><li>
</ul>
