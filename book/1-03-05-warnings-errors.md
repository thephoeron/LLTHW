<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Warnings and Errors</li>
</ol>

## Exercise 1.3.5

# Warnings and Errors

Not everything Lisp tells you about your code is an error.  When you define a function, your Lisp may *compile* it, and while it compiles, it checks your code for likely mistakes.  When it finds one, it signals a *warning* or a *style-warning*: advice, given at compile time, that something probably isn't right.  The definition still goes ahead.

Errors happen later, at *run time*, when the code actually runs and something goes wrong.  Errors are the ones that land you in the debugger, and that you can recover from with restarts.  Learning to tell the two apart, and to pay attention to warnings *before* they become errors, will save you a great deal of time.

### In the REPL

```lisp
(defun add-tax (price)
  (* price rate))

(add-tax 10)

(defun shout (text)
  (yell (string-upcase text)))

(shout "hello")

(warn "Running low on ~A." "broadcast power")

(error "Out of ~A." "broadcast power")
```

### What You Should See

```lisp
* (defun add-tax (price)
    (* price rate))
; in: DEFUN ADD-TAX
;     (* PRICE RATE)
; 
; caught WARNING:
;   undefined variable: COMMON-LISP-USER::RATE
; 
; compilation unit finished
;   Undefined variable:
;     RATE
;   caught 1 WARNING condition
ADD-TAX

* (add-tax 10)
;; Error (UNBOUND-VARIABLE): The variable RATE is unbound.

* (defun shout (text)
    (yell (string-upcase text)))
; in: DEFUN SHOUT
;     (YELL (STRING-UPCASE TEXT))
; 
; caught STYLE-WARNING:
;   undefined function: COMMON-LISP-USER::YELL
; 
; compilation unit finished
;   Undefined function:
;     YELL
;   caught 1 STYLE-WARNING condition
SHOUT

* (shout "hello")
;; Error (UNDEFINED-FUNCTION): The function COMMON-LISP-USER::YELL is undefined.

* (warn "Running low on ~A." "broadcast power")
WARNING: Running low on broadcast power.
NIL

* (error "Out of ~A." "broadcast power")
;; Error (SIMPLE-ERROR): Out of broadcast power.
```

When you define `add-tax`, SBCL notices that `rate` is never defined anywhere and signals a `WARNING`.  The lines beginning with a single semicolon are SBCL's compiler telling you what it found and where.  But look at the last line: `ADD-TAX`.  The function was defined anyway.  It is only when you *call* it that the missing variable becomes a real problem, and you get an `UNBOUND-VARIABLE` error at run time.

`shout` calls a function named `yell`, which doesn't exist yet.  This time SBCL only signals a `STYLE-WARNING`.  The Standard says that calling a function that isn't defined yet is not an error at compile time---it's perfectly legal to define functions in any order, and `yell` might be defined later.  Style-warnings are for code that is legal but suspicious: the Standard requires a warning about an unused variable to be a style-warning, and SBCL uses one for a call to a function nobody has defined yet.  If you never do define `yell`, though, calling `shout` signals an `UNDEFINED-FUNCTION` error.

You can signal warnings and errors yourself.  `warn` reports its message---SBCL prefixes it with `WARNING:`, but the Standard leaves the format to each implementation---and then returns `NIL` so that your program carries on.  `error` signals an error and enters the debugger.  Use `warn` when something is unusual but your program can continue, and `error` when it can't.

The exact text of compiler warnings varies a lot between implementations, but the distinction itself is part of the Standard: a warning is advice, and your program carries on, while an error is a problem that must be dealt with before it can go any further.  Read your warnings; they are the cheapest bugs you will ever fix.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-04-restarts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-06-sequences/">Next &raquo;</a><li>
</ul>
