<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-05):</strong> Chapter 1.3 has been split into one file per exercise, starting at <code>1-03-00-getting-input.md</code>.  This single-file version is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: Getting Input From Users</li>
</ol>

## Chapter 1.3 --- Extra Credit

# Getting Input From Users

> "Never worry about theory as long as the machinery does what it's supposed to do."
> <footer>Robert A. Heinlein, <em>Waldo &amp; Magic, Inc.</em></footer>

Often, as a programmer you'll need to handle unpredictable user input. You have no way of knowing what a user might try to enter when you give them a prompt or a form, whether because of unfamiliarity with the system, ignorance of some arbitrary convention, or in the worst case, malicious intent.  Not all programs *need* a way to handle data entry or text commands---but when your program does, it's important to consider in advance how you will validate all user input before it is parsed, read, evaluated, or stored by Lisp---because as a programmer you have made certain assumptions about how your program will be used, and both your users and future-you will thank you for validating input and handling issues in a sensible and interactive way that can be easily understood.

Lisp has some particularly powerful tools for handling all these possibilities.  You can even give your users a complete Lisp REPL that allow them to live-hack your application for customizability---but it could also allow them to easily break everything.  Given a few best practices, however, you can implement a validated, sandboxed shell; prevent SQL injection attacks; and more.

We won't be going over every aspect of this task here, but this Extra Credit chapter should be enough to get you thinking about validating every possible interaction a user might have with your program, to keep it secure and stable.

This Chapter will contain exercises on:

* READ
* EVAL
* The Debugger
* Restarts
* Warnings and Errors
* Sequences
* Concatenation
* Splitting
* Replacing
* Parsing Numbers
* Custom Prompts

## Exercise 1.3.1

**READ: an introduction to the Lisp Reader**

Every time you type something at the REPL, the first thing that happens to it is the *R* in REPL: the Lisp reader turns the characters you typed into Lisp objects.  You can call the reader yourself with the function `read`, which reads one object from a stream---by default, whatever you type next---and `read-from-string`, which reads one object from a string.

The important thing to understand about the reader is that it reads *objects*, not lines.  It reads exactly as many characters as it needs to make one complete object, and no more.  When you want the raw text of a whole line instead, use `read-line`.

When you evaluate `(read)` and `(read-line)` below, Lisp will wait for you to type something.  Type `(+ 1 2)` and press Enter each time.

### In the REPL

```lisp
(read-from-string "42")

(read-from-string "hello")

(read-from-string "(1 2 3) and more")

(read-from-string "\"a string\"")

(read)

(read-line)

(read-from-string "(1 2")

(read-from-string ")")
```

### What You Should See

```lisp
* (read-from-string "42")
42
2

* (read-from-string "hello")
HELLO
5

* (read-from-string "(1 2 3) and more")
(1 2 3)
8

* (read-from-string "\"a string\"")
"a string"
10

* (read)
(+ 1 2)
(+ 1 2)

* (read-line)
(+ 1 2)
"(+ 1 2)"
NIL

* (read-from-string "(1 2")
;; Error (END-OF-FILE): end of file

* (read-from-string ")")
;; Error (READER-ERROR): unmatched close parenthesis
```

`read-from-string` returns two values.  The first is the object it read: the number `42`, the symbol `HELLO` (upper-cased, as the reader always does with symbols), the list `(1 2 3)`, or the string `"a string"`.  The second is the position in the string where the reader stopped, so you know where to start reading the next object.  Notice that it stopped after `(1 2 3)` and ignored the rest of the string; the words "and more" would be the next objects, if you asked for them.

Now compare `read` with `read-line`.  When you typed `(+ 1 2)`, `read` gave you back a list of three elements---it didn't add anything up, because reading is not evaluating.  `read-line` gave you back a string of seven characters, exactly what you typed, plus a second value telling you whether the line ended without a newline.

The last two forms are counterexamples.  The reader can't make a complete object out of `(1 2`, because the list is never closed, so it runs out of input and signals an `END-OF-FILE` error; and `)` on its own isn't the start of any object at all.  Your Lisp will drop you into the debugger for each of these.  For now, choose the `ABORT` restart to get back to the REPL---you'll learn all about the debugger in Exercise 1.3.3.  In the transcripts in this book, each error is shown as a single comment line with the type of error and its message; what your Lisp prints will be longer, and its wording varies between implementations.

## Exercise 1.3.2

**EVAL: an introduction to the Lisp Evaluator**

The *E* in REPL is `eval`.  Once the reader has turned your input into Lisp objects, `eval` takes each object and evaluates it as code.  You can call `eval` yourself, and when you combine it with `read`, you have the first two letters of your very own REPL.

This is one of Lisp's great powers---and, when the input comes from someone else, one of its great dangers.

### In the REPL

```lisp
(eval '(+ 1 2))

(read-from-string "(* 6 7)")

(eval (read-from-string "(* 6 7)"))

(eval (read))

(eval (read-from-string "(+ 1 \"two\")"))

*read-eval*

(read-from-string "#.(+ 1 2)")

(let ((*read-eval* nil))
  (read-from-string "#.(+ 1 2)"))
```

### What You Should See

```lisp
* (eval '(+ 1 2))
3

* (read-from-string "(* 6 7)")
(* 6 7)
7

* (eval (read-from-string "(* 6 7)"))
42

* (eval (read))
(format nil "Hello, ~A!" "multiverse")
"Hello, multiverse!"

* (eval (read-from-string "(+ 1 \"two\")"))
;; Error (TYPE-ERROR): The value "two" is not of type NUMBER

* *read-eval*
T

* (read-from-string "#.(+ 1 2)")
3
9

* (let ((*read-eval* nil))
    (read-from-string "#.(+ 1 2)"))
;; Error (READER-ERROR): can't read #. while *READ-EVAL* is NIL
```

`(eval '(+ 1 2))` evaluates the quoted list as code and returns `3`.  `read-from-string` turns the string `"(* 6 7)"` into a list, and `eval` turns that list into `42`.  When you evaluate `(eval (read))`, Lisp waits for you to type something; type `(format nil "Hello, ~A!" "multiverse")` and press Enter, and whatever you typed is read and then run.

Did you notice what happened when the code you read was broken?  `(+ 1 "two")` is a perfectly good list, so reading it worked fine; it is only when `eval` tries to add a number to a string that you get a `TYPE-ERROR`.  Reading and evaluating are separate steps, and they fail in different ways.

The last three forms show why you must be careful when reading input from users.  The variable `*read-eval*` is true by default, and while it is, the reader macro `#.` evaluates the form that follows it *at read time*.  So `(read-from-string "#.(+ 1 2)")` doesn't return a list at all: it returns `3`, because the reader ran the code before `read-from-string` ever returned.  If the string came from a user, they could have put any code there at all.  Binding `*read-eval*` to `nil` turns this off, and the reader signals an error instead.  Whenever you read data you didn't write yourself, bind `*read-eval*` to `nil` first.

## Exercise 1.3.3

**The Debugger**

Sooner or later, every Lisp programmer sees the debugger.  If you've used other languages, you might expect an error to mean that your program has crashed and that you'll have to start over.  In Lisp, it means something quite different: your program has *paused*, right at the point where the problem occurred, and the debugger is asking you what you would like to do about it.  The debugger is your friend.  It stops time so that you can look around.

Elsewhere in this book, errors in transcripts are shown as a single comment line.  In this exercise and the next, you will see exactly what SBCL prints, so that you can learn to read it.  Inside the debugger, the prompt changes to `0]`; lines marked with `>` below are what you type at that prompt.

### In the REPL

```lisp
(/ 10 0)
> abort

(defun per-person (total people)
  (format nil "~A each" (/ total people)))

(per-person 12 0)
> backtrace 3
> abort
```

### What You Should See

```lisp
* (/ 10 0)

debugger invoked on a DIVISION-BY-ZERO in thread
#<THREAD tid=331 "main thread" RUNNING {1200038003}>:
  arithmetic error DIVISION-BY-ZERO signalled
Operation was (/ 10 0).

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::INTEGER-/-INTEGER 10 0)
0] abort

* (defun per-person (total people)
    (format nil "~A each" (/ total people)))
PER-PERSON

* (per-person 12 0)

debugger invoked on a DIVISION-BY-ZERO in thread
#<THREAD tid=331 "main thread" RUNNING {1200038003}>:
  arithmetic error DIVISION-BY-ZERO signalled
Operation was (/ 12 0).

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::INTEGER-/-INTEGER 12 0)
0] backtrace 3

Backtrace for: #<SB-THREAD:THREAD tid=331 "main thread" RUNNING {1200038003}>
0: (SB-KERNEL::INTEGER-/-INTEGER 12 0)
1: (PER-PERSON 12 0)
2: (SB-INT:SIMPLE-EVAL-IN-LEXENV (PER-PERSON 12 0) #<NULL-LEXENV>)

0] abort
```

When `(/ 10 0)` divides by zero, SBCL enters the debugger and tells you three things.  First, it names the *condition* that was signalled---here, a `DIVISION-BY-ZERO`---and describes it: the operation was `(/ 10 0)`.  The line about a "thread" you can safely ignore for now; its numbers will be different on your machine.  Second, it lists the *restarts* that are available, the ways you can choose to carry on.  Division by zero only offers one, `ABORT`, which abandons what you were doing and returns you to the top-level REPL.  You can choose a restart by typing its number or its name.  Third, it shows you the function that was running when the problem occurred, which here is one of SBCL's internal functions for dividing integers.

The second half of the exercise shows the debugger earning its keep.  When `per-person` divides by zero, the `backtrace` command shows you the chain of function calls that led to the error, most recent first.  Frame `0` is SBCL's division function, and frame `1` is the culprit, `(PER-PERSON 12 0)`, complete with the arguments it was called with.  In a larger program, the backtrace tells you exactly where to look.

Every Lisp has a debugger, but each one looks a little different.  If you use Emacs and SLIME, the debugger opens in its own window with the same information, and you can choose a restart by clicking it or pressing its number.

## Exercise 1.3.4

**Restarts**

`ABORT` is almost always there when you need it---the Standard encourages every implementation to provide it around any code you run---but it throws away whatever you were in the middle of.  Many errors offer you better options.  A restart is a way to *recover* from an error and let the computation carry on, as if the problem had never happened.

When the debugger asks you for a value, it reads and evaluates what you type, so you can type any Lisp form.

### In the REPL

```lisp
(+ *apples* 1)
> use-value
> 10

*apples*
> abort

(+ *apples* 1)
> store-value
> 5

*apples*

(defparameter *answer* "forty-two")

(check-type *answer* integer)
> store-value
> 42

*answer*
```

### What You Should See

```lisp
* (+ *apples* 1)

debugger invoked on a UNBOUND-VARIABLE @B80077E5C4 in thread
#<THREAD tid=335 "main thread" RUNNING {1200038003}>:
  The variable *APPLES* is unbound.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE   ] Retry using *APPLES*.
  1: [USE-VALUE  ] Use specified value.
  2: [STORE-VALUE] Set specified value and use it.
  3: [ABORT      ] Exit debugger, returning to top level.

(SB-INT:SIMPLE-EVAL-IN-LEXENV *APPLES* #<NULL-LEXENV>)
0] use-value

Enter a form to be evaluated: 10
11

* *apples*

debugger invoked on a UNBOUND-VARIABLE @B80077E5C4 in thread
#<THREAD tid=335 "main thread" RUNNING {1200038003}>:
  The variable *APPLES* is unbound.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE   ] Retry using *APPLES*.
  1: [USE-VALUE  ] Use specified value.
  2: [STORE-VALUE] Set specified value and use it.
  3: [ABORT      ] Exit debugger, returning to top level.

(SB-INT:SIMPLE-EVAL-IN-LEXENV *APPLES* #<NULL-LEXENV>)
0] abort

* (+ *apples* 1)

debugger invoked on a UNBOUND-VARIABLE @B80077E5C4 in thread
#<THREAD tid=335 "main thread" RUNNING {1200038003}>:
  The variable *APPLES* is unbound.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE   ] Retry using *APPLES*.
  1: [USE-VALUE  ] Use specified value.
  2: [STORE-VALUE] Set specified value and use it.
  3: [ABORT      ] Exit debugger, returning to top level.

(SB-INT:SIMPLE-EVAL-IN-LEXENV *APPLES* #<NULL-LEXENV>)
0] store-value

Enter a form to be evaluated: 5
6

* *apples*
5

* (defparameter *answer* "forty-two")
*ANSWER*

* (check-type *answer* integer)

debugger invoked on a SIMPLE-TYPE-ERROR @B800CDDEF7 in thread
#<THREAD tid=335 "main thread" RUNNING {1200038003}>:
  The value of *ANSWER* is "forty-two", which is not of type INTEGER.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [STORE-VALUE] Supply a new value for *ANSWER*.
  1: [ABORT      ] Exit debugger, returning to top level.

("top level form") [toplevel]
   source: (SB-KERNEL:CHECK-TYPE-ERROR-TRAP '*ANSWER* #:G337 'INTEGER)
0] store-value

Enter a form to be evaluated: 42
NIL

* *answer*
42
```

Asking for the value of `*apples*`, which has never been defined, signals an `UNBOUND-VARIABLE` error, and this time SBCL's debugger offers four restarts; other Lisps may offer different ones.  `USE-VALUE` asks you for a value to use *just this once*: you typed `10`, and `(+ *apples* 1)` carried on and returned `11`.  But `*apples*` is still unbound, as the next form shows---`USE-VALUE` didn't store anything.

`STORE-VALUE` is different: it uses the value you give it *and* stores it in the variable.  After choosing it and typing `5`, the addition returned `6`, and from then on `*apples*` is `5`.

The last part of the exercise shows that you can offer restarts in your own code.  `check-type` checks that a variable holds a value of the type you expect, and if it doesn't, it signals an error with a `STORE-VALUE` restart, so whoever is at the keyboard can supply a correct value and carry on.  Did you notice that, apart from the one `ABORT` after checking `*apples*`, every error in this exercise was fixed in place, and the program kept going?  This is what makes the debugger your friend: an error in Lisp is a question, not a crash.

## Exercise 1.3.5

**Warnings and Errors**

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

(warn "Running low on ~A." "coffee")

(error "Out of ~A." "coffee")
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

* (warn "Running low on ~A." "coffee")
WARNING: Running low on coffee.
NIL

* (error "Out of ~A." "coffee")
;; Error (SIMPLE-ERROR): Out of coffee.
```

When you define `add-tax`, SBCL notices that `rate` is never defined anywhere and signals a `WARNING`.  The lines beginning with a single semicolon are SBCL's compiler telling you what it found and where.  But look at the last line: `ADD-TAX`.  The function was defined anyway.  It is only when you *call* it that the missing variable becomes a real problem, and you get an `UNBOUND-VARIABLE` error at run time.

`shout` calls a function named `yell`, which doesn't exist yet.  This time SBCL only signals a `STYLE-WARNING`.  The Standard says that calling a function that isn't defined yet is not an error at compile time---it's perfectly legal to define functions in any order, and `yell` might be defined later.  Style-warnings are for code that is legal but suspicious: the Standard requires a warning about an unused variable to be a style-warning, and SBCL uses one for a call to a function nobody has defined yet.  If you never do define `yell`, though, calling `shout` signals an `UNDEFINED-FUNCTION` error.

You can signal warnings and errors yourself.  `warn` reports its message---SBCL prefixes it with `WARNING:`, but the Standard leaves the format to each implementation---and then returns `NIL` so that your program carries on.  `error` signals an error and enters the debugger.  Use `warn` when something is unusual but your program can continue, and `error` when it can't.

The exact text of compiler warnings varies a lot between implementations, but the distinction itself is part of the Standard: a warning is advice, and your program carries on, while an error is a problem that must be dealt with before it can go any further.  Read your warnings; they are the cheapest bugs you will ever fix.

## Exercise 1.3.6

**Sequences**

Strings, as you learned in Chapter 1.2, are vectors of characters---and vectors are one kind of *sequence*.  Common Lisp has a large family of functions that work on any sequence at all, which makes them very handy for working with text a user has typed.  Lists are sequences too; you will meet them properly in the next chapter.

`length` tells you how many elements a sequence has, `elt` gets the element at an index (counting from zero), `subseq` copies part of a sequence, and `reverse` returns a reversed copy.

### In the REPL

```lisp
(length "multiverse")

(elt "multiverse" 0)

(elt "multiverse" 5)

(subseq "multiverse" 5)

(subseq "multiverse" 0 5)

(reverse "stressed")

(length #(1 2 3))

(elt "abc" 3)

(subseq "abc" 2 5)
```

### What You Should See

```lisp
* (length "multiverse")
10

* (elt "multiverse" 0)
#\m

* (elt "multiverse" 5)
#\v

* (subseq "multiverse" 5)
"verse"

* (subseq "multiverse" 0 5)
"multi"

* (reverse "stressed")
"desserts"

* (length #(1 2 3))
3

* (elt "abc" 3)
;; Error (TYPE-ERROR): Invalid index 3 for (SIMPLE-ARRAY CHARACTER (3)), should be a non-negative integer below 3.

* (subseq "abc" 2 5)
;; Error (TYPE-ERROR): The bounding indices 2 and 5 are bad for a sequence of length 3.
```

`length`, `elt`, `subseq`, and `reverse` all work on the string `"multiverse"` just as you would expect, returning characters when you ask for one element and strings when you ask for several.  `subseq` takes a start index and an optional end index; the end index is *exclusive*, so `(subseq "multiverse" 0 5)` gives you the five characters from index 0 up to, but not including, index 5.  The same functions work on any vector, like `#(1 2 3)`.

The last two forms are counterexamples.  Asking for an element or a subsequence beyond the end of a sequence signals an error; unlike the list functions you will meet in the next chapter, these don't quietly return `NIL`.  When you are working with user input, you never know how long it will be, so check the length first.

## Exercise 1.3.7

**More Sequences**

Once a user has typed something in, you will often want to look for something in it.  `find` returns the first element that matches an item, `position` returns its index, `count` tells you how many times it appears, and `search` looks for a whole subsequence, like a word in a string.

By default, these functions compare elements exactly, so `#\v` and `#\V` are different characters.  You can change how they compare by passing a different test function with `:test`.

### In the REPL

```lisp
(find #\v "multiverse")

(find #\z "multiverse")

(position #\v "multiverse")

(position #\V "multiverse")

(position #\V "multiverse" :test #'char-equal)

(search "verse" "multiverse")

(search "Verse" "multiverse")

(search "Verse" "multiverse" :test #'char-equal)

(count #\e "multiverse")
```

### What You Should See

```lisp
* (find #\v "multiverse")
#\v

* (find #\z "multiverse")
NIL

* (position #\v "multiverse")
5

* (position #\V "multiverse")
NIL

* (position #\V "multiverse" :test #'char-equal)
5

* (search "verse" "multiverse")
5

* (search "Verse" "multiverse")
NIL

* (search "Verse" "multiverse" :test #'char-equal)
5

* (count #\e "multiverse")
2
```

`find` returns the character it found, or `NIL` if it isn't there.  `position` returns the index `5` for `#\v`, but `NIL` for `#\V`---Lisp is case-sensitive about characters.  Passing `:test #'char-equal`, which compares characters without regard to case, finds it.  The same goes for `search`: `"verse"` is found at index 5, but `"Verse"` isn't, until you tell `search` to ignore case.

Users don't type consistently, so case-insensitive matching is often exactly what you want when you're checking their input.

## Exercise 1.3.8

**Sequence Operations**

User input is messy: people type extra spaces, inconsistent capitals, and punctuation you didn't ask for.  Common Lisp gives you plenty of tools to clean it up.  `string-trim` removes unwanted characters from both ends of a string, and `string-left-trim` and `string-right-trim` from one end.  `string-upcase` and `string-downcase` change the case of every letter.  `remove` removes every occurrence of an item from a sequence, and `remove-if` and `remove-if-not` remove the elements that do, or don't, satisfy a test function.

### In the REPL

```lisp
(string-trim " " "   hello   ")

(string-left-trim " " "   hello   ")

(string-trim " .!" "  ...hello!!  ")

(string-upcase "Hello, Multiverse!")

(string-downcase "YES")

(string-upcase 'yes)

(string-upcase 42)

(remove #\- "555-0199")

(remove-if #'digit-char-p "R2D2")

(remove-if-not #'digit-char-p "Call 555-0199 now")
```

### What You Should See

```lisp
* (string-trim " " "   hello   ")
"hello"

* (string-left-trim " " "   hello   ")
"hello   "

* (string-trim " .!" "  ...hello!!  ")
"hello"

* (string-upcase "Hello, Multiverse!")
"HELLO, MULTIVERSE!"

* (string-downcase "YES")
"yes"

* (string-upcase 'yes)
"YES"

* (string-upcase 42)
;; Error (SIMPLE-TYPE-ERROR): 42 is not a string designator.

* (remove #\- "555-0199")
"5550199"

* (remove-if #'digit-char-p "R2D2")
"RD"

* (remove-if-not #'digit-char-p "Call 555-0199 now")
"5550199"
```

The first argument to `string-trim` is a sequence of the characters to remove---a string works fine---so `" .!"` trims spaces, periods, and exclamation marks from both ends, and leaves the middle alone.

`string-upcase` accepts any *string designator*: a string, a symbol (which designates its name), or a character.  A number is not a string designator, so `(string-upcase 42)` signals an error.  If you need to turn a number into a string, you will see how in the next exercise.

`remove` takes out every `#\-` from the phone number.  `remove-if` with `#'digit-char-p` removes all the digits from `"R2D2"`, and `remove-if-not` does the opposite, keeping only the digits---a quick way to pull a phone number out of a sentence.  None of these functions change the original string.  When there is something to change, they return a new string; when there isn't, the Standard allows them to hand back the original string itself.

## Exercise 1.3.9

**Concatenation**

To join strings together, use `concatenate`.  Its first argument is the type of sequence you want back---for strings, `'string`---and the rest are the sequences to join.  For building a string out of different kinds of values, `format` with `nil` as its destination, which you met in Chapter 1.2, is often easier.

### In the REPL

```lisp
(concatenate 'string "Hello, " "multiverse" "!")

(concatenate 'string "Number " 42)

(format nil "Number ~A" 42)

(format nil "~A, ~A!" "Hello" "multiverse")

(format nil "~{~A~^, ~}" '("red" "green" "blue"))

(concatenate 'vector "abc" "def")
```

### What You Should See

```lisp
* (concatenate 'string "Hello, " "multiverse" "!")
"Hello, multiverse!"

* (concatenate 'string "Number " 42)
;; Error (TYPE-ERROR): The value 42 is not of type SEQUENCE

* (format nil "Number ~A" 42)
"Number 42"

* (format nil "~A, ~A!" "Hello" "multiverse")
"Hello, multiverse!"

* (format nil "~{~A~^, ~}" '("red" "green" "blue"))
"red, green, blue"

* (concatenate 'vector "abc" "def")
#(#\a #\b #\c #\d #\e #\f)
```

`concatenate` joins `"Hello, "`, `"multiverse"`, and `"!"` into one string.  But it only joins *sequences*, so it signals an error when you give it the number `42`.  `format nil` doesn't mind: `~A` prints any object as a human-readable string, so it's the easiest way to mix strings and numbers.

`"~{~A~^, ~}"` is a handy `format` recipe for joining several strings with a separator.  `~{` and `~}` loop over a list, `~A` prints each element, and `~^` stops before the separator after the last element.

The last form shows why `concatenate` asks for a result type.  It can join any sequences into any kind of sequence, so asking for a `'vector` gives you a vector of characters instead of a string.

## Exercise 1.3.10

**Splitting**

Going the other way, you will often need to split a line of input into pieces, like the fields of a comma-separated line.  There is no function in the ANSI Standard that does this for you, but you already know everything you need to write one: `position` finds the delimiter, and `subseq` copies the parts on either side of it.

To split a string into *all* of its pieces, the function below splits off the first piece and then calls itself on the rest of the string, until there are no delimiters left.  A function that calls itself like this is called *recursive*.  It returns a list of strings, built with `cons` and `list`; you will learn all about lists and functions in later chapters, so for now, just type it in carefully and watch what it does.

### In the REPL

```lisp
(defparameter *input* "Colin,Toronto,Lisp")

(position #\, *input*)

(subseq *input* 0 (position #\, *input*))

(subseq *input* (1+ (position #\, *input*)))

(defun split-string (string delimiter)
  (let ((end (position delimiter string)))
    (if end
        (cons (subseq string 0 end)
              (split-string (subseq string (1+ end)) delimiter))
        (list string))))

(split-string *input* #\,)

(split-string "no delimiters here" #\,)

(split-string "a,,b," #\,)
```

### What You Should See

```lisp
* (defparameter *input* "Colin,Toronto,Lisp")
*INPUT*

* (position #\, *input*)
5

* (subseq *input* 0 (position #\, *input*))
"Colin"

* (subseq *input* (1+ (position #\, *input*)))
"Toronto,Lisp"

* (defun split-string (string delimiter)
    (let ((end (position delimiter string)))
      (if end
          (cons (subseq string 0 end)
                (split-string (subseq string (1+ end)) delimiter))
          (list string))))
SPLIT-STRING

* (split-string *input* #\,)
("Colin" "Toronto" "Lisp")

* (split-string "no delimiters here" #\,)
("no delimiters here")

* (split-string "a,,b," #\,)
("a" "" "b" "")
```

`(position #\, *input*)` finds the first comma at index 5.  Everything before it, `(subseq *input* 0 5)`, is the first field, and everything after it, starting at index 6, is the rest of the line.

`split-string` does the same thing over and over.  Each time it finds a delimiter, it keeps the part before it and splits the rest; when there are no more delimiters, the rest of the string is the last piece.  So `"Colin,Toronto,Lisp"` becomes a list of three strings, and a string with no delimiters at all becomes a list of one.

Did you notice what happened with `"a,,b,"`?  Two delimiters in a row produce an empty string between them, and a delimiter at the end produces an empty string after it.  Whether that is what you want depends on your program, but either way, you need to decide how to handle empty fields before a user sends you some.

Later in the book, once you have learned about ASDF, you will meet libraries that provide ready-made splitting functions.  It is still worth knowing how to build one yourself from standard parts.

## Exercise 1.3.11

**Replacing**

To replace characters in a string, use `substitute`, which takes the new item, the old item, and the sequence, and returns a copy with every occurrence replaced.  `substitute-if` replaces every element that satisfies a test function instead.

Replacing a *word* is a different job, since a word is a subsequence rather than a single element.  There is no standard function for it, but `search`, `subseq`, and `concatenate` will do it between them.

### In the REPL

```lisp
(substitute #\_ #\Space "hello multiverse")

(substitute-if #\* #'digit-char-p "PIN 1234")

(substitute #\a #\A "Abracadabra")

(defparameter *greeting* "Hello, world!")

(search "world" *greeting*)

(let ((start (search "world" *greeting*)))
  (concatenate 'string
               (subseq *greeting* 0 start)
               "multiverse"
               (subseq *greeting* (+ start (length "world")))))

(substitute "_" #\Space "hello multiverse")
```

### What You Should See

```lisp
* (substitute #\_ #\Space "hello multiverse")
"hello_multiverse"

* (substitute-if #\* #'digit-char-p "PIN 1234")
"PIN ****"

* (substitute #\a #\A "Abracadabra")
"abracadabra"

* (defparameter *greeting* "Hello, world!")
*GREETING*

* (search "world" *greeting*)
7

* (let ((start (search "world" *greeting*)))
    (concatenate 'string
                 (subseq *greeting* 0 start)
                 "multiverse"
                 (subseq *greeting* (+ start (length "world")))))
"Hello, multiverse!"

* (substitute "_" #\Space "hello multiverse")
;; Error (TYPE-ERROR): The value "_" is not of type CHARACTER
```

`substitute` replaces every space with an underscore, and `substitute-if` uses `#'digit-char-p` to mask out every digit of the PIN.  Did you notice that only the first letter of `"Abracadabra"` changed?  It is the only capital `A`; the others are already lower case, and `substitute` compares characters exactly.

To replace the word `"world"`, the `let` form finds where it starts, then glues together three pieces: everything before the word, the replacement, and everything after it.  This only replaces the first occurrence---replacing them all is a good exercise to try once you have finished this chapter.

The last form is a counterexample.  A string can only hold characters, so trying to put the string `"_"` into one signals a `TYPE-ERROR`.  Be careful to use `#\_`, the character, when substituting into a string.

For more complicated patterns, you will want *regular expressions*, which you will learn about in Chapter 2.2.

## Exercise 1.3.12

**Numbers**

Everything a user types arrives as text, so when you ask for a number, you have to turn that text into one.  `parse-integer` reads an integer from a string, ignoring whitespace at either end.  It accepts a `:radix` for numbers in other bases, and `:junk-allowed` to make it more forgiving.

For other kinds of numbers, like floats, you can use the reader---as long as you remember Exercise 1.3.2, and bind `*read-eval*` to `nil` first.

### In the REPL

```lisp
(parse-integer "42")

(parse-integer "  -17  ")

(parse-integer "ff" :radix 16)

(parse-integer "101010" :radix 2)

(parse-integer "42 apples")

(parse-integer "42 apples" :junk-allowed t)

(parse-integer "apples" :junk-allowed t)

(parse-integer "3.14")

(let ((*read-eval* nil))
  (read-from-string "3.14"))

(let ((*read-eval* nil))
  (numberp (read-from-string "hello")))
```

### What You Should See

```lisp
* (parse-integer "42")
42
2

* (parse-integer "  -17  ")
-17
7

* (parse-integer "ff" :radix 16)
255
2

* (parse-integer "101010" :radix 2)
42
6

* (parse-integer "42 apples")
;; Error (PARSE-ERROR): junk in string "42 apples"

* (parse-integer "42 apples" :junk-allowed t)
42
2

* (parse-integer "apples" :junk-allowed t)
NIL
0

* (parse-integer "3.14")
;; Error (PARSE-ERROR): junk in string "3.14"

* (let ((*read-eval* nil))
    (read-from-string "3.14"))
3.14
4

* (let ((*read-eval* nil))
    (numberp (read-from-string "hello")))
NIL
```

`parse-integer` happily reads `"42"`, and `"  -17  "` with its spaces and minus sign, returning the number and the position where it stopped.  With `:radix 16`, `"ff"` is `255`, and with `:radix 2`, `"101010"` is `42`.

But by default, `parse-integer` is strict: the whole string, apart from whitespace, must be an integer.  `"42 apples"` signals a `PARSE-ERROR`.  With `:junk-allowed t`, it reads as much as it can instead and stops at the first character that doesn't belong; and if there's no number at all, it returns `NIL` rather than signalling an error.  `"3.14"` isn't an integer, so `parse-integer` rejects it too.

To read a float, use `read-from-string` with `*read-eval*` bound to `nil`.  But the reader will read *any* object, so always check that you got a number: reading `"hello"` gives you a symbol, and `numberp` tells you it isn't a number.

## Exercise 1.3.13

**Input and Output Streams**

As you learned in Chapter 1.2, Lisp reads and writes through *streams*.  Your Lisp provides some standard streams in special variables: `*standard-output*` is where output normally goes, `*standard-input*` is where input normally comes from, and `*query-io*` is a two-way stream meant for asking the user questions and reading their answers.

When you evaluate `(read-line *query-io*)` below, type `Colin` and press Enter.

### In the REPL

```lisp
(format *standard-output* "Hello, multiverse!~%")

(input-stream-p *query-io*)

(output-stream-p *query-io*)

(format *query-io* "What is your name? ")

(read-line *query-io*)

(finish-output *query-io*)
```

### What You Should See

```lisp
* (format *standard-output* "Hello, multiverse!~%")
Hello, multiverse!
NIL

* (input-stream-p *query-io*)
T

* (output-stream-p *query-io*)
T

* (format *query-io* "What is your name? ")
What is your name? 
NIL

* (read-line *query-io*)
Colin
"Colin"
NIL

* (finish-output *query-io*)
NIL
```

`format` with `*standard-output*` as its destination prints to the REPL, just like `format t`.  `input-stream-p` and `output-stream-p` confirm that `*query-io*` goes both ways: you can write a question to it and read the answer back from it.

The last form is easy to overlook, but it matters.  Output streams are often *buffered*: the characters you write are collected and sent to the screen in batches, for efficiency.  If you write a question without a newline and then wait for input, your user might see nothing at all, because the question is still sitting in the buffer.  `finish-output` does its best to make sure that everything in the buffer has reached its destination before your program carries on.  At the REPL, you probably saw the question either way, but in a compiled program, or in another implementation, you might not---so always call `finish-output` after writing a prompt.

## Exercise 1.3.14

**Simple Prompts**

In Exercise 1.2.18, you used `y-or-n-p` and `yes-or-no-p` to ask yes-or-no questions.  Now you have everything you need to write a prompt that asks any question at all: write the question to `*query-io*`, call `finish-output`, and read a line back.

When you evaluate the forms below, answer each question as shown in the transcript.  For the third question, just press Enter without typing anything.

### In the REPL

```lisp
(defun prompt (message)
  (format *query-io* "~A " message)
  (finish-output *query-io*)
  (let ((answer (read-line *query-io*)))
    answer))

(prompt "What is your name?")

(prompt "What is your quest?")

(prompt "What is your favourite colour?")

(y-or-n-p "Ready to move on?")
```

### What You Should See

```lisp
* (defun prompt (message)
    (format *query-io* "~A " message)
    (finish-output *query-io*)
    (let ((answer (read-line *query-io*)))
      answer))
PROMPT

* (prompt "What is your name?")
What is your name? Colin
"Colin"

* (prompt "What is your quest?")
What is your quest? To finish this book.
"To finish this book."

* (prompt "What is your favourite colour?")
What is your favourite colour? 
""

* (y-or-n-p "Ready to move on?")
Ready to move on? (y or n) y
T
```

`prompt` writes its message followed by a space, makes sure it's visible, and returns whatever the user types as a string.  You can see the question and the answer on the same line in the transcript, just as they would appear on your screen.

Did you notice what happened when you pressed Enter without typing anything?  `prompt` returned an empty string, `""`.  It didn't fail, but your program probably can't do much with an empty answer, so you'll need to check for it.

The last form shows `y-or-n-p` again for comparison: it adds its own hint, `(y or n)`, and returns true or false---`T` or `NIL` in SBCL---instead of a string.  The exact hint it prints varies between implementations.

## Exercise 1.3.15

**Custom Prompts**

A prompt that accepts anything isn't much use when you need a particular kind of answer.  A better prompt checks the answer, explains what it wants if the answer isn't right, and asks again.

`prompt-for-number` below asks for a whole number in a range.  It uses `parse-integer` with `:junk-allowed t`, so that an answer which isn't a number gives you `NIL` instead of an error, and if the answer isn't acceptable, it calls itself to ask again.  If you're continuing from the last exercise, you've already defined `prompt`; otherwise, define it again first.

The first time you call `prompt-for-number`, answer `seven`, then `11`, then `7`.  The second time, answer `7 dwarves`.

### In the REPL

```lisp
(defun prompt (message)
  (format *query-io* "~A " message)
  (finish-output *query-io*)
  (let ((answer (read-line *query-io*)))
    answer))

(defun prompt-for-number (message low high)
  (let* ((answer (prompt message))
         (number (parse-integer answer :junk-allowed t)))
    (if (and number (<= low number high))
        number
        (progn
          (format *query-io* "Please enter a whole number from ~A to ~A.~%" low high)
          (prompt-for-number message low high)))))

(prompt-for-number "Pick a number from 1 to 10:" 1 10)

(prompt-for-number "Pick a number from 1 to 10:" 1 10)
```

### What You Should See

```lisp
* (defun prompt (message)
    (format *query-io* "~A " message)
    (finish-output *query-io*)
    (let ((answer (read-line *query-io*)))
      answer))
PROMPT

* (defun prompt-for-number (message low high)
    (let* ((answer (prompt message))
           (number (parse-integer answer :junk-allowed t)))
      (if (and number (<= low number high))
          number
          (progn
            (format *query-io* "Please enter a whole number from ~A to ~A.~%" low high)
            (prompt-for-number message low high)))))
PROMPT-FOR-NUMBER

* (prompt-for-number "Pick a number from 1 to 10:" 1 10)
Pick a number from 1 to 10: seven
Please enter a whole number from 1 to 10.
Pick a number from 1 to 10: 11
Please enter a whole number from 1 to 10.
Pick a number from 1 to 10: 7
7

* (prompt-for-number "Pick a number from 1 to 10:" 1 10)
Pick a number from 1 to 10: 7 dwarves
7
```

The first call shows the prompt doing its job.  `seven` isn't a number that `parse-integer` can read, and `11` is out of range, so each time it explains what it wants and asks again.  When you finally type `7`, it returns the number.

The second call is a counterexample to the way `prompt-for-number` is written.  `"7 dwarves"` was accepted as `7`, because `:junk-allowed t` reads as much of a number as it can and quietly ignores the rest.  Depending on your program, that might be fine, or it might be a bug.  Being too forgiving with user input can be just as much of a problem as being too strict---and in the next exercise, you'll see another way to handle it.

## Exercise 1.3.16

**Handling Input from Custom Prompts**

Instead of making `parse-integer` forgiving, you can let it be strict, and *handle* the error it signals when the answer isn't a number.  `handler-case` evaluates a form, and if that form signals a condition of a type you name, it runs your handler code instead of entering the debugger.

This is the same machinery you explored in Exercises 1.3.3 through 1.3.5, seen from the other side: instead of choosing what to do about an error by hand, at the debugger, you decide in advance, in your code.  You will learn the whole of Common Lisp's condition system in Chapter 2.13.

When you call `ask-for-number`, answer `a dozen`, and then `12`.

### In the REPL

```lisp
(defun prompt (message)
  (format *query-io* "~A " message)
  (finish-output *query-io*)
  (let ((answer (read-line *query-io*)))
    answer))

(parse-integer "a dozen")

(defun ask-for-number (message)
  (handler-case (parse-integer (prompt message))
    (parse-error ()
      (format *query-io* "That isn't a whole number; please try again.~%")
      (ask-for-number message))))

(ask-for-number "How many apples?")

(defparameter *people* 0)

(handler-case (/ 12 *people*)
  (parse-error ()
    :caught))
```

### What You Should See

```lisp
* (defun prompt (message)
    (format *query-io* "~A " message)
    (finish-output *query-io*)
    (let ((answer (read-line *query-io*)))
      answer))
PROMPT

* (parse-integer "a dozen")
;; Error (PARSE-ERROR): junk in string "a dozen"

* (defun ask-for-number (message)
    (handler-case (parse-integer (prompt message))
      (parse-error ()
        (format *query-io* "That isn't a whole number; please try again.~%")
        (ask-for-number message))))
ASK-FOR-NUMBER

* (ask-for-number "How many apples?")
How many apples? a dozen
That isn't a whole number; please try again.
How many apples? 12
12
2

* (defparameter *people* 0)
*PEOPLE*

* (handler-case (/ 12 *people*)
    (parse-error ()
      :caught))
;; Error (DIVISION-BY-ZERO): arithmetic error DIVISION-BY-ZERO signalled Operation was (/ 12 0).
```

On its own, `(parse-integer "a dozen")` signals a `PARSE-ERROR`, which would take your user into the debugger---not what they want to see.  `ask-for-number` wraps the call in `handler-case`.  If `parse-integer` signals a `PARSE-ERROR`, the handler explains the problem and calls `ask-for-number` again; if it doesn't, `handler-case` simply returns whatever `parse-integer` returned.  That's why you see two values at the end: `12`, and the position where `parse-integer` stopped.

Did you notice what happened in the last form?  `handler-case` only handles the condition types you name.  Dividing by zero signals a `DIVISION-BY-ZERO` error, not a `PARSE-ERROR`, so the handler doesn't apply and you end up in the debugger after all.  This is exactly what you want: handle the problems you expect, and let the debugger help you with the ones you didn't.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-00-input-output/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-04-lists/">Next &raquo;</a><li>
</ul>
