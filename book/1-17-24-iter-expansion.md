<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">What ITER Expands Into</li>
</ol>

## Extra Credit Exercise 1.17.24

# What ITER Expands Into

In Extra Credit Exercise 1.16.24 you expanded a `do` form and found `block`, `tagbody` and `go` inside it.  `iter` is a macro too, so you can expand it the same way, with `macroexpand-1` from Chapter 1.11, and see where Iterate put each of your clauses.

### In the REPL

```lisp
(macroexpand-1 '(iter (for name in '(oscar star))
                      (initially (print :start))
                      (collect name)
                      (finally (print :end))))
```

### What You Should See

```lisp
* (macroexpand-1 '(iter (for name in '(oscar star))
                        (initially (print :start))
                        (collect name)
                        (finally (print :end))))
(LET* ((#:LIST1 '(OSCAR STAR))
       (NAME NIL)
       (#:RESULT0 NIL)
       (#:END-POINTER2 NIL)
       (#:TEMP3 NIL))
  (BLOCK NIL
    (BLOCK #:ITERATE378
      (TAGBODY
        (PROGN (PRINT :START))
       LOOP-TOP-NIL
        (PROGN
         (IF (ENDP #:LIST1)
             (GO LOOP-END-NIL))
         (SETQ NAME (CAR #:LIST1))
         (SETQ #:LIST1 (CDR #:LIST1))
         (PROGN
          (SETQ #:TEMP3 (LIST NAME))
          (SETQ #:END-POINTER2
                  (IF #:RESULT0
                      (SETF (CDR #:END-POINTER2) #:TEMP3)
                      (SETQ #:RESULT0 #:TEMP3)))
          #:RESULT0))
        (PROGN)
        (GO LOOP-TOP-NIL)
       LOOP-END-NIL
        (PROGN (PRINT :END)))
      #:RESULT0)))
T
```

Your output will look a little different: the numbers at the ends of the names that start with `#:` will be different, because Iterate makes those names with `gensym`, which you learned about in Exercise 1.11.18.  The shape will be the same.

`macroexpand-1` returns two values, and the second, `T`, just says that the form was a macro call and was expanded.  The first is the code.  Read it from the outside in.  The `let*` binds every variable the iteration needs: `name`, which you named, and the hidden ones Iterate made for itself: `#:LIST`, which holds the rest of the list, and `#:RESULT`, `#:END-POINTER` and `#:TEMP`, which build the collected list.  Then come two `block`s: the outer one named `NIL`, which is why `return` works, as you saw in Exercise 1.17.2, and an inner one with a generated name.  Expand an `iter` that uses `leave` and you'll find a `return-from` with that generated name, which is how `leave` always leaves the `iter` itself, as in Exercise 1.17.16.

Inside them is a `tagbody`, as in a `do`.  `(print :start)` comes before the first tag, `LOOP-TOP-NIL`, so it runs once: that's `initially`, moved out of the body, as Exercise 1.17.19 warned.  After the tag, the driver checks whether the list has run out, and jumps to `LOOP-END-NIL` if it has; then it sets `name` and steps the hidden list.  That code is at the top of the body because that's where you wrote the `for` clause.  Next comes the `collect`, which adds a new cons to the end of the list it's building.  The empty `(PROGN)` after it is where `after-each` code would go, from Exercise 1.17.17, and then `(go loop-top-nil)` jumps back to the top.  After `LOOP-END-NIL` comes `(print :end)`, the `finally` code, and the last form of the `block` returns `#:RESULT`.

Now expand the same job written with `loop`, and compare.  The `loop` expansion is a different shape again, and it uses macros and functions that are internal to your implementation, with names from its own packages, so it's different in every Lisp.  Iterate is a portable library written in Common Lisp, and its expansion is made of standard operators like the ones above, so you should find much the same code in any implementation, apart from the generated names.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-23-iterate-style/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-00-format/">Next &raquo;</a><li>
</ul>
