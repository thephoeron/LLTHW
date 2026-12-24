<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Jump Tables</li>
</ol>

## Extra Credit Exercise 2.2.21

# Jump Tables


`go` jumps to a tag written in the source, so `tagbody` has no *computed* jump, the kind that picks its destination from a number at run time.  You met the problem with `return` in Exercise 2.2.16, and solved it with `case`.  There are two ways to build a computed jump in Common Lisp, and both are worth knowing: a `case` over the possible destinations, and a vector of closures, each of which does a `go` to one tag.

Here's a counter that serves a dish by its number on the menu, written both ways.

### In the REPL

```lisp
(defun serve-by-case (number)
  "Serve the dish with NUMBER on the menu, jumping with CASE."
  (tagbody
     (case number
       (0 (go soup))
       (1 (go bread))
       (2 (go tea))
       (t (go nothing)))
   soup (return-from serve-by-case "Soup")
   bread (return-from serve-by-case "Bread")
   tea (return-from serve-by-case "Tea")
   nothing (return-from serve-by-case "Nothing today")))

(defun serve-by-table (number)
  "Serve the dish with NUMBER on the menu, jumping through a vector of closures."
  (tagbody
     (let ((table (vector (lambda () (go soup))
                          (lambda () (go bread))
                          (lambda () (go tea)))))
       (if (< -1 number (length table))
           (funcall (aref table number))
           (go nothing)))
   soup (return-from serve-by-table "Soup")
   bread (return-from serve-by-table "Bread")
   tea (return-from serve-by-table "Tea")
   nothing (return-from serve-by-table "Nothing today")))

(mapcar #'serve-by-case '(0 1 2 7))

(mapcar #'serve-by-table '(0 1 2 7))
```

### What You Should See

```lisp
* (defun serve-by-case (number)
    "Serve the dish with NUMBER on the menu, jumping with CASE."
    (tagbody
       (case number
         (0 (go soup))
         (1 (go bread))
         (2 (go tea))
         (t (go nothing)))
     soup (return-from serve-by-case "Soup")
     bread (return-from serve-by-case "Bread")
     tea (return-from serve-by-case "Tea")
     nothing (return-from serve-by-case "Nothing today")))
SERVE-BY-CASE

* (defun serve-by-table (number)
    "Serve the dish with NUMBER on the menu, jumping through a vector of closures."
    (tagbody
       (let ((table (vector (lambda () (go soup))
                            (lambda () (go bread))
                            (lambda () (go tea)))))
         (if (< -1 number (length table))
             (funcall (aref table number))
             (go nothing)))
     soup (return-from serve-by-table "Soup")
     bread (return-from serve-by-table "Bread")
     tea (return-from serve-by-table "Tea")
     nothing (return-from serve-by-table "Nothing today")))
SERVE-BY-TABLE

* (mapcar #'serve-by-case '(0 1 2 7))
("Soup" "Bread" "Tea" "Nothing today")

* (mapcar #'serve-by-table '(0 1 2 7))
("Soup" "Bread" "Tea" "Nothing today")
```

Both give the same answers.  `serve-by-case` is the clear one, and on its own it might compile to a chain of tests, one after another, which gets slower as the menu grows.  It doesn't have to: a compiler can see that the keys are small integers and compile the `case` into a *jump table*, a vector of machine addresses indexed by the number, so that the jump costs the same for the first dish as for the hundredth.  SBCL does this on x86-64: when this exercise was written, `disassemble` on SBCL 2.6.11 showed a `case` over six small integers compiled to a single indirect jump, `JMP [RDX+RDI*4]`, through a table.  `serve-by-case` is compiled more cleverly still, because each of its destinations only returns a constant string, so SBCL turns the whole function into a lookup in a vector of the strings.  Try `disassemble` on it to see.  The Standard says nothing about it either way, so it's an optimization you can hope for but not rely on.

`serve-by-table` builds the jump table by hand.  Each closure does a `go` to one tag, which is allowed because the closures are made inside the `tagbody`, as in Exercise 2.2.7, and `aref` picks one by its number in constant time.  Making the closures costs something on every call, so this version only pays for itself when the table is made once and used many times, or when the destinations change while the program runs, which a `case` can't do.

Either one would give the BASIC of this chapter a computed `goto`, `(goto (* 10 choice))`, with the dispatch built by the macro from the program's line numbers.  That's a good exercise to try on your own copy of `basic.lisp`.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-20-interpreter/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-00-structured/">Next &raquo;</a><li>
</ul>
