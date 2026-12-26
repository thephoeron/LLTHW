<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Fermata: A Language of Coroutines</li>
</ol>

## Exercise 2.10.5

# Fermata: A Language of Coroutines

You now know what the macro has to write.  As in Exercise 1.29.16, the next step is to decide on paper what you want to be able to write instead, and for coroutines, that's as close as possible to an ordinary function.  This is Fermata:

* `(coroutine (first-value) ...)` returns a new coroutine, in the same way that `lambda` returns a function.  Its body is ordinary Common Lisp, and nothing in it runs until the coroutine is resumed for the first time.  The optional variable is bound to the value passed to that first `resume`.
* `(yield value)` stops the coroutine with `value`, and can appear anywhere that a value can.  When the coroutine is resumed, the `yield` form's own value is whatever was passed to `resume`.
* The value of the last form in the body is the value that the coroutine finishes with.

A `yield` can stand inside `progn`, `let`, `let*`, `setq`, `if`, `when`, `unless`, `cond`, `block`, `return`, `return-from`, `loop` in its simple form, `dolist`, `dotimes`, and the arguments of a function call.  Any part of the body with no `yield` in it is left exactly as you wrote it, so the rest of Common Lisp is there for you to use, extended `loop`, `handler-case` and all.

That list needs a reason, because Exercise 2.7.14 showed you a way to have no list at all: expand every macro in the body first, and then handle the twenty-five special operators that are left.  Here's what stands in the way.

### In the REPL

```lisp
(ql:quickload "trivial-macroexpand-all" :silent t)

(trivial-macroexpand-all:macroexpand-all
 '(dolist (relativist relativists) (yield relativist)))

(trivial-macroexpand-all:macroexpand-all
 '(loop for relativist in relativists collect (yield relativist)))
```

### What You Should See

```lisp
* (ql:quickload "trivial-macroexpand-all" :silent t)
("trivial-macroexpand-all")

* (trivial-macroexpand-all:macroexpand-all
   '(dolist (relativist relativists) (yield relativist)))
(BLOCK NIL
  (LET ((#:LIST394
         (SB-KERNEL:THE* (LIST :USE-ANNOTATIONS T :SOURCE-FORM RELATIVISTS) RELATIVISTS)))
    (TAGBODY
     #:START395
      (IF (ENDP #:LIST394)
          NIL
          (PROGN
           (LET ((RELATIVIST (CAR #:LIST394)))
             (DECLARE (IGNORABLE RELATIVIST))
             (SETQ #:LIST394 (CDR #:LIST394))
             (TAGBODY (YIELD RELATIVIST)))
           (GO #:START395))))))

* (trivial-macroexpand-all:macroexpand-all
   '(loop for relativist in relativists collect (yield relativist)))
(BLOCK NIL
  (LET ((RELATIVIST NIL)
        (#:L396
         (SB-KERNEL:THE* (LIST :USE-ANNOTATIONS T :SOURCE-FORM RELATIVISTS) RELATIVISTS)))
    (DECLARE (IGNORABLE #:L396)
             (IGNORABLE RELATIVIST))
    (LET* ((#:HEAD397 (SB-KERNEL:UNALIGNED-DX-CONS NIL)) (#:TAIL398 #:HEAD397))
      (DECLARE (DYNAMIC-EXTENT #:HEAD397)
               (SB-C::NO-DEBUG #:HEAD397 #:TAIL398))
      (TAGBODY
       SB-LOOP::NEXT-LOOP
        (IF (ENDP #:L396)
            (GO SB-LOOP::END-LOOP))
        (SETQ RELATIVIST (CAR #:L396))
        (SETQ #:L396 (CDR #:L396))
        (RPLACD #:TAIL398 (SETQ #:TAIL398 (LIST (YIELD RELATIVIST))))
        (GO SB-LOOP::NEXT-LOOP)
       SB-LOOP::END-LOOP
        (RETURN-FROM NIL (TRULY-THE LIST (CDR #:HEAD397)))))))
```

The `dolist` expands into a `block`, a `let`, and a `tagbody`, and you could turn each of those into closures.  The `loop` looks much the same at first, but look at its declarations.  SBCL makes the first cons of the list it's collecting with a special function, and declares it `dynamic-extent`, so that it lives on the stack, where it costs nothing to get rid of.

As code that runs straight through, that's correct, and it's faster.  In a coroutine, every `yield` leaves the function that the cons belongs to, and the closure that carries on afterwards would still be using it.  The Standard says that the consequences are undefined when an object with dynamic extent is used after its extent is over, and in practice, the memory it was in may already hold something else.

An implementation can expand its own macros into anything that has the right effect in ordinary code, and has no reason to keep your coroutines in mind when it does.  Fermata therefore only looks inside forms whose meaning the Standard gives, translates each of them itself, and refuses a `yield` anywhere else.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-04-life/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-06-sequences/">Next &raquo;</a><li>
</ul>
