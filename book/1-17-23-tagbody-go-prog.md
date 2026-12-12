<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">TAGBODY, GO, and PROG: What DO Expands Into</li>
</ol>

## Extra Credit Exercise 1.17.23

# TAGBODY, GO, and PROG: What DO Expands Into

`do` is a macro, so you can ask Lisp what it expands into, with `macroexpand-1` from Exercise 1.11.14.  Underneath, you'll find two special operators you haven't used yet.  `tagbody` evaluates the forms in its body in order, except that any symbol or integer in the body is a *tag*, a label marking a place.  `go` jumps to a tag in an enclosing `tagbody`.  It's the oldest kind of loop there is, the same `goto` that older languages have.

### In the REPL

```lisp
(macroexpand-1 '(do ((i 0 (1+ i)))
                    ((= i 3) :done)
                  (print i)))

(let ((i 0))
  (tagbody
   top
     (print i)
     (incf i)
     (when (< i 3)
       (go top))))

(prog ((i 0))
 top
   (when (= i 3)
     (return :done))
   (print i)
   (incf i)
   (go top))

(go top)
```

### What You Should See

```lisp
* (macroexpand-1 '(do ((i 0 (1+ i)))
                      ((= i 3) :done)
                    (print i)))
(BLOCK NIL
  (LET ((I 0))
    (DECLARE (IGNORABLE I))
    (TAGBODY
      (GO #:G358)
     #:G357
      (TAGBODY (PRINT I))
      (PSETQ I (1+ I))
     #:G358
      (UNLESS (= I 3) (GO #:G357))
      (RETURN-FROM NIL (PROGN :DONE)))))
T

* (let ((i 0))
    (tagbody
     top
       (print i)
       (incf i)
       (when (< i 3)
         (go top))))

0 
1 
2 
NIL

* (prog ((i 0))
   top
     (when (= i 3)
       (return :done))
     (print i)
     (incf i)
     (go top))

0 
1 
2 
:DONE

* (go top)
;; Error (PROGRAM-ERROR): attempt to GO to nonexistent tag: TOP
```

The expansion is SBCL's own, and other implementations expand `do` differently, but you'll find the same pieces in all of them: a `block nil`, which is where `return` comes from; a `let` that binds the variables; and a `tagbody` that jumps back to the start of the loop for as long as the end test fails.  The body of the `do` sits in a `tagbody` of its own, because the Standard lets you put tags in a `do` body, too.  The step forms are done with `psetq`, which sets variables in parallel, the way `do` promises.  The tags are uninterned symbols made by `gensym`, so they can never clash with tags of your own, and the numbers in their names will be different on your computer.

The second form writes a loop by hand with `tagbody` and `go`.  It works, but it's harder to read than any of the loops in this chapter, which is why you'll almost never see `go` outside of a macro's expansion.  Notice, too, that `tagbody` always returns `NIL`.

`prog` bundles all three pieces together: it's a `block nil`, a `let` with the variables in its first argument, and a `tagbody` for the rest.  `prog*` is the same with `let*`.  They come from the oldest Lisps, before macros like `do` existed, and you'll still find them in very old code, but you shouldn't need them in your own.

The last form is the counterexample.  A tag is only visible inside its own `tagbody`, while the `tagbody` is running, so `go` at the top level has nowhere to go.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-22-loop-style/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-24-alexandria-mapping/">Next &raquo;</a><li>
</ul>
