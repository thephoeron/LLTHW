<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-05):</strong> Chapter 1.4 has been split into one file per exercise, starting at <code>1-04-00-lists.md</code>.  This single-file version is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Lists and List Operations</li>
</ol>

## Chapter 1.4

# Lists and List Operations

> "While the laws of statistics tell you how unlikely a particular coincidence is, they state just as firmly that coincidences <em>do happen</em>."
> <footer>Robert A. Heinlein, <em>The Door into Summer</em></footer>

In the spirit of Lambda Calculus and a pure functional heritage, the Lisp-family of programming languages gets its name from its purpose---*LISt Processing*.  Even though Common Lisp is not a purely-functional programming language, its fundamental syntax has not deviated from this heritage; as you should remember from Chapter 1.1, cons-cells are one of two essential forms of Expressions in Lisp, and they are represented using List syntax; and since the other---Atoms---are, by definition, self-evaluating, everything interesting that you can do in Lisp is *effectively* a List operation.  And these are divided into *consing* and *non-consing* operations.

This is important to remember---it's the reason there are *so many* parentheses in Lisp source-code.  Every form surrounded by parentheses is a list. The only difference between code and data, syntactically speaking, is that *code is read and evaluated* whereas *data is only read*; you can switch to "data mode" by quoting an expression, but quoting isn't a free pass.  Lisp still expects to be able to *Read* the forms you've quoted as valid forms, so the syntax is just as important to data as it is to code.

This is also the key to Lisp's homoiconicity---the same syntax is used to represent both Code and Data, and as a result you can treat Code as Data, and Data as Code.  As far as Lisp is concerned, there is no difference between the two.

But Lists are also a proper type in Common Lisp, that descends from sequences.  We have already seen some sequence operations on other data types, like Strings, and will explore them further.  However, in this chapter, we will focus on Lists as a proper data type and Consing operations on these Lists.

This chapter will contain exercises on:

* Cons-Cells
* Consing and Dot-Notation
* CAR and CDR
* The LIST Function
* CADR and Friends
* PUSH and POP
* FIRST, REST, and LAST
* List Position
* APPEND and NCONC
* Circular Lists and Shared Structure
* Quoting and Backquote

## Exercise 1.4.1

**Cons-Cells**

Before you can understand lists, you need to understand what they are made of.  Every list in Lisp is built out of *cons-cells*---the basic building block of nearly every compound structure you will create in this chapter.  A cons-cell is a pair of two slots, called the *car* and the *cdr*, and each slot can hold a reference to any Lisp object at all: a number, a string, a symbol, or even another cons-cell.

A list is just a chain of cons-cells.  The car of each cell holds one element of the list, and the cdr holds the next cell in the chain; the cdr of the last cell holds `nil`, which marks the end of the list.  If you were to draw the list `(1 2 3)` as boxes and arrows, it would look like this:

```mermaid
flowchart LR
    c1["1 | •"] --> c2["2 | •"] --> c3["3 | NIL"]
```

The names *car* and *cdr* are a holdover from the IBM 704, the machine on which John McCarthy's team first implemented Lisp---they stand for "Contents of the Address part of Register" and "Contents of the Decrement part of Register".  You will meet the functions named after them in Exercise 1.4.5; for now, all you need to know is that every cons-cell has exactly two parts.

Common Lisp gives you a handful of predicates to tell cons-cells apart from everything else.  `consp` returns true for a cons-cell, `atom` returns true for anything that *isn't* a cons-cell, and `listp` returns true for a cons-cell or the empty list.

### In the REPL

```lisp
(consp '(1 2 3))

(consp 1)

(consp "Hello, multiverse!")

(atom 1)

(atom '(1 2 3))

(consp nil)

(atom nil)

(listp nil)

(listp '(1 2 3))

(type-of '(1 2 3))
```

### What You Should See

```lisp
* (consp '(1 2 3))
T

* (consp 1)
NIL

* (consp "Hello, multiverse!")
NIL

* (atom 1)
T

* (atom '(1 2 3))
NIL

* (consp nil)
NIL

* (atom nil)
T

* (listp nil)
T

* (listp '(1 2 3))
T

* (type-of '(1 2 3))
CONS
```

Did you notice how `nil` behaves?  It is not a cons-cell, so `consp` returns `NIL` and `atom` returns `T`---but `listp` returns `T` as well.  That is because `nil` is the empty list.  The ANSI Standard defines the type `list` as the union of the types `cons` and `null`, and `nil` is the only object of type `null`; so the empty list is an atom *and* a list, the one object in Lisp that is both.

The last form asks Lisp what type the list `(1 2 3)` is, and the answer is `CONS`, not `LIST`.  As far as Lisp is concerned, a non-empty list is nothing more than its first cons-cell; the rest of the list is reached by following the chain of cdrs from there.  Strictly speaking, the Standard gives each implementation some latitude in what `type-of` returns, so another Lisp could in principle answer with a different but equally valid type specifier---in practice, you should see `CONS` everywhere.

## Exercise 1.4.2

**Consing**

Now that you know what a cons-cell is, it's time to make some.  The function `cons` takes two arguments, allocates a brand new cons-cell, and puts the first argument in its car and the second in its cdr.  This is where the word *consing* comes from: any operation that allocates new cons-cells is said to *cons*, and keeping an eye on how much your code conses is one of the first things Lispers look at when they tune for performance.

If the second argument to `cons` is a list, the new cell becomes the head of a longer list, with the first argument as its first element.  Consing onto `nil`, the empty list, gives you a list of one element.

### In the REPL

```lisp
(cons 1 nil)

(cons 1 '(2 3))

(cons 1 (cons 2 (cons 3 nil)))

(cons '(1 2) '(3 4))
```

### What You Should See

```lisp
* (cons 1 nil)
(1)

* (cons 1 '(2 3))
(1 2 3)

* (cons 1 (cons 2 (cons 3 nil)))
(1 2 3)

* (cons '(1 2) '(3 4))
((1 2) 3 4)
```

The first three forms show `cons` doing exactly what you would expect: consing `1` onto the empty list gives you `(1)`, and consing `1` onto `(2 3)` gives you `(1 2 3)`.  The third form builds the same three-element list from scratch, one cell at a time, starting from the innermost `(cons 3 nil)`; that is all a list really is.

Did you notice what happened in the last form?  You might have expected `(1 2 3 4)`, but `cons` doesn't join lists together---it puts its first argument, whatever it is, in the car of one new cell.  Here, that argument is the whole list `(1 2)`, so it becomes a single element of the result.  Joining lists is a job for `append`, which you will meet in Exercise 1.4.15.

## Exercise 1.4.3

**Dot-Notation**

So far you've only consed things onto lists.  What happens when the cdr of a cell holds something that *isn't* a list?  The Lisp printer can't show it as an ordinary list, so it uses *dot-notation*: the car and the cdr, separated by a dot and surrounded by parentheses.  A cons-cell printed this way is often called a *dotted pair*.

You can also type dot-notation yourself, as long as you quote it so that Lisp doesn't try to evaluate it.  Be sure to put spaces on both sides of the dot.

### In the REPL

```lisp
(cons 1 2)

'(1 . 2)

'(1 . nil)

'(1 . (2 . (3 . nil)))

'(1 . (2 . 3))

(consp '(1 . 2))

(listp '(1 . 2))
```

### What You Should See

```lisp
* (cons 1 2)
(1 . 2)

* '(1 . 2)
(1 . 2)

* '(1 . nil)
(1)

* '(1 . (2 . (3 . nil)))
(1 2 3)

* '(1 . (2 . 3))
(1 2 . 3)

* (consp '(1 . 2))
T

* (listp '(1 . 2))
T
```

`(cons 1 2)` gives you a cell with `1` in its car and `2` in its cdr, and since `2` isn't a list, it prints as `(1 . 2)`.  Typing `'(1 . 2)` gets you the same structure directly.

Now look at the next three forms.  Every list you have seen so far is really just dot-notation in disguise: `(1 . nil)` is `(1)`, and `(1 . (2 . (3 . nil)))` is `(1 2 3)`.  Whenever the cdr of a cell is another cons-cell, the printer leaves out the dot and the extra parentheses, and when the chain ends in `nil`, it leaves out the `nil` too.  A list that ends in `nil` like this is called a *proper list*.

When the chain ends in something other than `nil`, as in `(1 . (2 . 3))`, the printer can only tidy up the part before the last cell, so you get `(1 2 . 3)`.  This is called a *dotted list*, or an *improper list*.

Did you notice that `listp` returned `T` for the dotted pair?  `listp` only checks whether its argument is a cons-cell or `nil`; it doesn't walk the chain to see how it ends.  Many list functions expect proper lists, though, as you will discover in Exercise 1.4.8.

## Exercise 1.4.4

**More Consing**

A cons-cell doesn't care what you put in it.  Either slot can hold any Lisp object: numbers, strings, symbols, `nil`, or other cons-cells, in any combination.

### In the REPL

```lisp
(cons "one" 1)

(cons 'a "b")

(cons nil nil)

(cons '(1 2) nil)

(cons (cons 1 2) (cons 3 4))
```

### What You Should See

```lisp
* (cons "one" 1)
("one" . 1)

* (cons 'a "b")
(A . "b")

* (cons nil nil)
(NIL)

* (cons '(1 2) nil)
((1 2))

* (cons (cons 1 2) (cons 3 4))
((1 . 2) 3 . 4)
```

The first two forms put a string and a number, and then a symbol and a string, into the two slots of a single cell; Lisp is perfectly happy with either.  `(cons nil nil)` is a list of one element, and that element happens to be `nil`---which is not the same thing as the empty list itself.  Likewise, `(cons '(1 2) nil)` is a list whose only element is the list `(1 2)`.

The last form is the most interesting one.  The car of the outer cell holds another cons-cell, `(1 . 2)`, and its cdr holds `(3 . 4)`.  If you were to draw it, it would branch:

```mermaid
flowchart LR
    c1["• | •"] -- cdr --> c2["3 | 4"]
    c1 -- car --> c0["1 | 2"]
```

As soon as cons-cells start holding other cons-cells in their car as well as their cdr, you are no longer building a simple chain---you are building a *tree*.  Trees get a whole chapter of their own later on, but they are made out of exactly the same parts you are using here.

## Exercise 1.4.5

**CAR and CDR**

To get things back out of a cons-cell, you use the functions `car` and `cdr`, which return the contents of the slots with the same names.  Called on a list, `car` returns the first element, and `cdr` returns the rest of the list---everything after the first element.

Some of the forms below are meant to fail.  When they do, read what the debugger tells you, and then choose the `ABORT` restart to get back to the REPL, just as you learned in Exercise 1.3.3.  In the transcripts, each error is shown as a single comment line with the type of error and its message; the exact wording varies between implementations.

### In the REPL

```lisp
(car '(1 2 3))

(cdr '(1 2 3))

(car '(1 . 2))

(cdr '(1 . 2))

(cdr '(3))

(car nil)

(cdr nil)

(car 5)

(cdr "Hello")
```

### What You Should See

```lisp
* (car '(1 2 3))
1

* (cdr '(1 2 3))
(2 3)

* (car '(1 . 2))
1

* (cdr '(1 . 2))
2

* (cdr '(3))
NIL

* (car nil)
NIL

* (cdr nil)
NIL

* (car 5)
;; Error (TYPE-ERROR): The value 5 is not of type LIST

* (cdr "Hello")
;; Error (TYPE-ERROR): The value "Hello" is not of type LIST
```

On the list `(1 2 3)`, `car` gives you the first element, `1`, and `cdr` gives you the rest of the list, `(2 3)`.  On the dotted pair `(1 . 2)`, you can see what `car` and `cdr` really do: they just return what is in each slot, `1` and `2`.

The cdr of a one-element list is `nil`, because that is what the last cell in a proper list holds.  And notice that `car` and `cdr` both return `NIL` when called on `nil`---the Standard defines them that way, which means you can keep taking the `cdr` of a list without checking first whether you have run off the end.  You will make use of that in the next exercise.

The last two forms are counterexamples.  `car` and `cdr` only work on lists, so calling them on a number or a string signals a `TYPE-ERROR`.  A string may *look* like a sequence of things, but it is not made of cons-cells.

## Exercise 1.4.6

**More CAR and CDR**

`car` and `cdr` never change the list you give them; they only look inside it.  This means you can take the `cdr` of a list over and over again to walk along it, one cell at a time, without disturbing the original.

This time, you'll store a list in a variable with `defparameter` so that you can look at it again afterwards.  We use the `list` function to make it, which you will learn more about in the next exercise.

### In the REPL

```lisp
(defparameter *numbers* (list 1 2 3 4))

(cdr *numbers*)

*numbers*

(cdr (cdr *numbers*))

(car (cdr (cdr *numbers*)))

(cdr (cdr (cdr (cdr *numbers*))))

(cdr (cdr (cdr (cdr (cdr *numbers*)))))
```

### What You Should See

```lisp
* (defparameter *numbers* (list 1 2 3 4))
*NUMBERS*

* (cdr *numbers*)
(2 3 4)

* *numbers*
(1 2 3 4)

* (cdr (cdr *numbers*))
(3 4)

* (car (cdr (cdr *numbers*)))
3

* (cdr (cdr (cdr (cdr *numbers*))))
NIL

* (cdr (cdr (cdr (cdr (cdr *numbers*)))))
NIL
```

Taking the `cdr` of `*numbers*` gives you `(2 3 4)`, but when you check `*numbers*` again, it is still `(1 2 3 4)`.  `cdr` didn't remove anything; it returned a reference to the second cell in the chain, which was already there.

Each further `cdr` moves you one cell along, and the `car` of wherever you end up is the element at that position: `(car (cdr (cdr *numbers*)))` is the third element, `3`.  After four `cdr`s, you have walked off the end of the list and reached `nil`.  The fifth `cdr` doesn't signal an error, because the `cdr` of `nil` is `nil`.  That is convenient, but it can also hide mistakes---so when it matters, check whether you have reached the end of a list instead of relying on it.

## Exercise 1.4.7

**Lists**

Building lists one cons-cell at a time gets tedious quickly.  The `list` function takes any number of arguments and returns a fresh proper list containing them, in order.  It evaluates its arguments first, just like any other function.

You have also been typing lists directly as quoted *literals*, like `'(1 2 3)`.  The two look alike when printed, but they are not interchangeable.

### In the REPL

```lisp
(list 1 2 3)

'(1 2 3)

(list 1 (+ 1 1) (* 3 1))

'(1 (+ 1 1) (* 3 1))

(list)

(list nil)

(list '(1 2) 3)

(equal (list 1 2 3) '(1 2 3))
```

### What You Should See

```lisp
* (list 1 2 3)
(1 2 3)

* '(1 2 3)
(1 2 3)

* (list 1 (+ 1 1) (* 3 1))
(1 2 3)

* '(1 (+ 1 1) (* 3 1))
(1 (+ 1 1) (* 3 1))

* (list)
NIL

* (list nil)
(NIL)

* (list '(1 2) 3)
((1 2) 3)

* (equal (list 1 2 3) '(1 2 3))
T
```

`(list 1 2 3)` and `'(1 2 3)` print the same, and `equal` agrees that they have the same contents.  The difference shows up when the elements are expressions.  `list` evaluates `(+ 1 1)` and `(* 3 1)` before building the list, so you get `(1 2 3)`; the quoted version isn't evaluated at all, so you get back exactly what you typed, sub-expressions and all.

Calling `list` with no arguments gives you the empty list, `NIL`.  Calling it with `nil` as its only argument gives you a list of one element, `(NIL)`---just like `(cons nil nil)` in Exercise 1.4.4.  And like `cons`, `list` takes each argument as a single element, so `(list '(1 2) 3)` is a two-element list whose first element is itself a list.

There is one more difference you can't see in the REPL.  `list` always makes a fresh list that belongs to you, but a quoted literal is part of your program's source code, and the Standard says that modifying one has undefined consequences.  Any time you intend to change a list later, build it with `list`.

## Exercise 1.4.8

**More Lists**

Once you have a list, you will often need to know how long it is, or whether it is empty.  `length` counts the elements of a list.  `null` returns true if its argument is `nil`, and `endp` returns true if a list has no more elements---the difference is that `endp` insists on being given a list.

### In the REPL

```lisp
(length '(a b c))

(length nil)

(length '((a b) (c d e)))

(length '(1 . 2))

(null nil)

(null '(1))

(null 0)

(endp nil)

(endp '(1))

(endp 5)
```

### What You Should See

```lisp
* (length '(a b c))
3

* (length nil)
0

* (length '((a b) (c d e)))
2

* (length '(1 . 2))
;; Error (TYPE-ERROR): The value 2 is not of type LIST

* (null nil)
T

* (null '(1))
NIL

* (null 0)
NIL

* (endp nil)
T

* (endp '(1))
NIL

* (endp 5)
;; Error (TYPE-ERROR): The value 5 is not of type LIST
```

`length` counts only the top-level elements, so `((a b) (c d e))` has a length of 2, no matter what is inside each element.  The length of `nil` is 0, of course.

Here is the trouble with dotted lists that Exercise 1.4.3 warned you about: `length` expects a proper list, so when it reaches the `2` at the end of `(1 . 2)`, where it expected another cons-cell or `nil`, it signals a `TYPE-ERROR`.

`null` returns `T` only for `nil`.  Did you notice that `(null 0)` returns `NIL`?  If you're coming from a language like C, you might expect zero to count as false, but in Lisp, `nil` is the only false value; `0` is a perfectly ordinary, true number.

`endp` gives the same answers as `null` on lists, but it is meant to be given a list, and SBCL signals an error when its argument isn't one.  Use `endp` when you are walking down a list and want to know whether you have reached the end, and use `null` when you want to know whether something is `nil`; the choice tells the reader of your code which question you are asking.

## Exercise 1.4.9

**CADR and Friends**

Reaching deep into a list with nested calls to `car` and `cdr` gets hard to read very quickly.  Common Lisp provides shorthand functions for every combination of `car` and `cdr` up to four levels deep: read the letters between the `c` and the `r` from left to right, and they tell you which operations are applied, innermost last.  So `cadr` means "the `car` of the `cdr`", and `cdadr` means "the `cdr` of the `car` of the `cdr`".

Here is the list used in this exercise, with its second element---itself a list---branching off below:

```mermaid
flowchart LR
    a["1 | •"] --> b["• | •"] --> c["4 | •"] --> d["5 | NIL"]
    b -- car --> e["2 | •"] --> f["3 | NIL"]
```

### In the REPL

```lisp
(defparameter *nested* '(1 (2 3) 4 5))

(cadr *nested*)

(car (cdr *nested*))

(cddr *nested*)

(caddr *nested*)

(caadr *nested*)

(cdadr *nested*)

(cadddr *nested*)

(cddddr *nested*)

(caddr '(1 2))
```

### What You Should See

```lisp
* (defparameter *nested* '(1 (2 3) 4 5))
*NESTED*

* (cadr *nested*)
(2 3)

* (car (cdr *nested*))
(2 3)

* (cddr *nested*)
(4 5)

* (caddr *nested*)
4

* (caadr *nested*)
2

* (cdadr *nested*)
(3)

* (cadddr *nested*)
5

* (cddddr *nested*)
NIL

* (caddr '(1 2))
NIL
```

`(cadr *nested*)` and `(car (cdr *nested*))` return the same thing, the second element `(2 3)`; the short form is just easier to read.  `cddr` skips the first two elements, `caddr` returns the third element, and `cadddr` returns the fourth.

`caadr` and `cdadr` reach *into* the second element: first `cdr` to move to the second cell, then `car` to get the list `(2 3)` stored there, and then either `car` to get its first element, `2`, or `cdr` to get the rest of it, `(3)`.  It helps to trace each one on the diagram above.

The last form is a quiet counterexample.  `(caddr '(1 2))` asks for the third element of a two-element list, and because the `car` and `cdr` of `nil` are both `nil`, you get `NIL` back instead of an error.  Lisp can't tell the difference between a third element that is `nil` and one that doesn't exist, so keep that in mind when you use these functions.

## Exercise 1.4.10

**Push**

`cons` builds a new list, but it doesn't change anything: cons an element onto a list stored in a variable, and the variable still holds the old list.  When you want to add an element to the front of a list *and* update the variable, use `push`.  `push` is a macro that conses its first argument onto the list stored in a *place*---for now, a variable---and stores the result back in that place.

### In the REPL

```lisp
(defparameter *stack* nil)

(push 1 *stack*)

(push 2 *stack*)

(push 3 *stack*)

*stack*

(defparameter *letters* (list 'a 'b))

(cons 'z *letters*)

*letters*

(push 'z *letters*)

*letters*
```

### What You Should See

```lisp
* (defparameter *stack* nil)
*STACK*

* (push 1 *stack*)
(1)

* (push 2 *stack*)
(2 1)

* (push 3 *stack*)
(3 2 1)

* *stack*
(3 2 1)

* (defparameter *letters* (list 'a 'b))
*LETTERS*

* (cons 'z *letters*)
(Z A B)

* *letters*
(A B)

* (push 'z *letters*)
(Z A B)

* *letters*
(Z A B)
```

Starting with an empty `*stack*`, each `push` adds a new element to the front and returns the updated list, so the most recently pushed element always comes first.

Now compare `cons` with `push` on `*letters*`.  `(cons 'z *letters*)` returns `(Z A B)`, but `*letters*` is still `(A B)` afterwards---the new list was returned to the REPL and then forgotten.  `(push 'z *letters*)` returns the same list, but this time it also stores it in `*letters*`.

`push` doesn't copy or modify the old list, either.  It conses one new cell onto the front, and the rest of the list is the same chain of cells that was there before.

## Exercise 1.4.11

**Pop**

`pop` is the other half of `push`.  It removes the first element from the list stored in a place, stores the rest of the list back in that place, and returns the element it removed.

### In the REPL

```lisp
(defparameter *stack* (list 3 2 1))

(pop *stack*)

*stack*

(pop *stack*)

(pop *stack*)

*stack*

(pop *stack*)

*stack*
```

### What You Should See

```lisp
* (defparameter *stack* (list 3 2 1))
*STACK*

* (pop *stack*)
3

* *stack*
(2 1)

* (pop *stack*)
2

* (pop *stack*)
1

* *stack*
NIL

* (pop *stack*)
NIL

* *stack*
NIL
```

Each `pop` returns the first element of `*stack*` and leaves the rest of the list behind: first `3`, then `2`, then `1`, after which `*stack*` is empty.

Did you notice what happened when you popped the empty list?  There was no error; `pop` simply returned `NIL` and left `*stack*` as it was.  That is the same convenience you saw with `car` and `cdr` on `nil`, and it comes with the same catch: if your list could contain `nil` as an element, a `NIL` from `pop` doesn't tell you whether you got an element or ran out of them.  Check with `endp` first when that matters.

## Exercise 1.4.12

**More Push and Pop**

Together, `push` and `pop` turn any list into a *stack*: the last element you push is the first one you pop.  This makes them handy for keeping track of work to do, or for remembering where you've been.

The place you push onto doesn't have to be a variable.  Any form that `setf` can store a value into will do, such as the `car` of a cons-cell or one of the `c...r` functions from Exercise 1.4.9.  You'll learn much more about places and `setf` in a later chapter.

### In the REPL

```lisp
(defparameter *todo* nil)

(push "write the exercise" *todo*)

(push "check the output" *todo*)

(pop *todo*)

*todo*

(defparameter *pairs* (list (list 1 2) (list 3 4)))

(push 0 (car *pairs*))

(pop (cadr *pairs*))

*pairs*
```

### What You Should See

```lisp
* (defparameter *todo* nil)
*TODO*

* (push "write the exercise" *todo*)
("write the exercise")

* (push "check the output" *todo*)
("check the output" "write the exercise")

* (pop *todo*)
"check the output"

* *todo*
("write the exercise")

* (defparameter *pairs* (list (list 1 2) (list 3 4)))
*PAIRS*

* (push 0 (car *pairs*))
(0 1 2)

* (pop (cadr *pairs*))
3

* *pairs*
((0 1 2) (4))
```

The first part of the exercise uses `*todo*` as a simple stack of tasks.  The last task you pushed is the first one popped, and the other task is still waiting in the list.

In the second part, `(push 0 (car *pairs*))` pushes onto the list stored in the car of `*pairs*`---its first element---and `(pop (cadr *pairs*))` pops from its second element.  Checking `*pairs*` afterwards shows that both changes were stored back where they came from.

What you *can't* push onto is something that isn't a place.  `(push 1 (list 2 3))` makes no sense, because there is nowhere to store the result; your Lisp will complain, and SBCL even warns you about it before it tries to run the code.

## Exercise 1.4.13

**First, Rest, and Last**

`car` and `cdr` are named after the hardware they were first implemented on, which isn't much help when you're reading code.  When you are working with lists, Common Lisp gives you more descriptive names: `first` does exactly what `car` does, and `rest` does exactly what `cdr` does.  There are also `second`, `third`, and so on, up to `tenth`.

At the other end of the list, `last` returns the last *cons-cell* of a list, and `butlast` returns a copy of the list without its last element.  Both take an optional count.

### In the REPL

```lisp
(defparameter *letters* (list 'a 'b 'c 'd 'e))

(first *letters*)

(second *letters*)

(fifth *letters*)

(sixth *letters*)

(rest *letters*)

(last *letters*)

(car (last *letters*))

(last *letters* 2)

(butlast *letters*)

(butlast *letters* 2)

(first nil)
```

### What You Should See

```lisp
* (defparameter *letters* (list 'a 'b 'c 'd 'e))
*LETTERS*

* (first *letters*)
A

* (second *letters*)
B

* (fifth *letters*)
E

* (sixth *letters*)
NIL

* (rest *letters*)
(B C D E)

* (last *letters*)
(E)

* (car (last *letters*))
E

* (last *letters* 2)
(D E)

* (butlast *letters*)
(A B C D)

* (butlast *letters* 2)
(A B C)

* (first nil)
NIL
```

`first`, `second`, and `fifth` return the elements you would expect.  `sixth` returns `NIL`, because the list only has five elements; like `car` and `cdr`, these functions don't signal an error when you run off the end.  `rest` returns everything but the first element.

Did you notice that `last` returned `(E)`, and not `E`?  `last` returns the last cons-cell of the list, not the last element, so to get the element itself you need to take its `car`.  This is easy to forget, and it catches out experienced Lispers too.  Given a count, `last` returns that many cells from the end of the list, and `butlast` leaves that many off.

Unlike `last`, `butlast` returns a fresh copy; the original list in `*letters*` is unchanged.

## Exercise 1.4.14

**List Position**

To get at an element in the middle of a list, you can use `nth`, which takes an index---counting from zero---and the list.  `nthcdr` takes the same arguments but returns the rest of the list starting at that index, instead of a single element.

You can also go the other way.  `position` tells you the index of the first element that matches an item, and `member` tells you whether an item is in a list.

### In the REPL

```lisp
(defparameter *planets* (list 'mercury 'venus 'earth 'mars))

(nth 0 *planets*)

(nth 2 *planets*)

(nth 10 *planets*)

(nthcdr 2 *planets*)

(position 'earth *planets*)

(position 'pluto *planets*)

(member 'venus *planets*)

(member 'pluto *planets*)

(member "b" '("a" "b" "c"))

(member "b" '("a" "b" "c") :test #'equal)
```

### What You Should See

```lisp
* (defparameter *planets* (list 'mercury 'venus 'earth 'mars))
*PLANETS*

* (nth 0 *planets*)
MERCURY

* (nth 2 *planets*)
EARTH

* (nth 10 *planets*)
NIL

* (nthcdr 2 *planets*)
(EARTH MARS)

* (position 'earth *planets*)
2

* (position 'pluto *planets*)
NIL

* (member 'venus *planets*)
(VENUS EARTH MARS)

* (member 'pluto *planets*)
NIL

* (member "b" '("a" "b" "c"))
NIL

* (member "b" '("a" "b" "c") :test #'equal)
("b" "c")
```

`(nth 0 *planets*)` returns the first element, and `(nth 2 *planets*)` the third, because the index counts from zero.  Asking for an index past the end of the list returns `NIL`.  `nthcdr` returns the list from index 2 onwards, `(EARTH MARS)`.

`position` returns `2` for `earth`, and `NIL` for an item that isn't in the list.  `member` is a little different: instead of returning `T`, it returns the tail of the list that starts with the matching element.  Since every non-`nil` value counts as true, you can use it as a yes-or-no question, but you also get the rest of the list for free.

Now look at the last two forms.  `(member "b" '("a" "b" "c"))` returns `NIL`, even though `"b"` is clearly in the list!  By default, `member` and `position` compare items with `eql`, which treats two strings as the same only if they are the very same object---and two strings typed separately are not.  Passing `:test #'equal` tells `member` to compare the contents of the strings instead, and now it finds the match.

## Exercise 1.4.15

**Appending**

To join lists together end to end, use `append`.  It takes any number of lists and returns a new list containing all of their elements, in order.

### In the REPL

```lisp
(append '(1 2) '(3 4))

(append '(1) '(2) '(3 4) '())

(append)

(append nil '(1 2))

(append '(1 2) '((3 4)))

(append '(1 2) 3)

(append 1 '(2))
```

### What You Should See

```lisp
* (append '(1 2) '(3 4))
(1 2 3 4)

* (append '(1) '(2) '(3 4) '())
(1 2 3 4)

* (append)
NIL

* (append nil '(1 2))
(1 2)

* (append '(1 2) '((3 4)))
(1 2 (3 4))

* (append '(1 2) 3)
(1 2 . 3)

* (append 1 '(2))
;; Error (TYPE-ERROR): The value 1 is not of type LIST
```

`append` joins `(1 2)` and `(3 4)` into `(1 2 3 4)`, and it is happy to take more than two lists, or empty ones; with no arguments at all, it returns `NIL`.  Compare `(append '(1 2) '((3 4)))` with `(cons '(1 2) '(3 4))` from Exercise 1.4.2: `append` splices in the *elements* of each list, so here the single element `(3 4)` becomes the last element of the result.

The last two forms show what `append` expects of its arguments.  Every argument except the last must be a proper list; the Standard doesn't say what happens when one isn't, but SBCL signals a `TYPE-ERROR` for `(append 1 '(2))`.  The last argument, however, isn't copied at all---`append` just stores it in the cdr of the final new cell.  That is why `(append '(1 2) 3)` gives you the dotted list `(1 2 . 3)` instead of an error.

That detail matters: the result of `append` shares its tail with the last list you gave it.  You'll see why that can be important in the next exercise.

## Exercise 1.4.16

**More Appending**

`append` copies every list except the last one, so it never changes its arguments.  Copying takes time and memory, though, and sometimes you know you won't need the original lists any more.  `nconc` joins lists *destructively*: instead of copying, it changes the cdr of the last cell of each list to point to the next list.  As you might remember from Chapter 1.1, destructive functions in Common Lisp often have names beginning with `n`.

### In the REPL

```lisp
(defparameter *front* (list 1 2))

(defparameter *back* (list 3 4))

(append *front* *back*)

*front*

(nconc *front* *back*)

*front*

(eq (cddr *front*) *back*)

(defparameter *empty* nil)

(nconc *empty* (list 5))

*empty*
```

### What You Should See

```lisp
* (defparameter *front* (list 1 2))
*FRONT*

* (defparameter *back* (list 3 4))
*BACK*

* (append *front* *back*)
(1 2 3 4)

* *front*
(1 2)

* (nconc *front* *back*)
(1 2 3 4)

* *front*
(1 2 3 4)

* (eq (cddr *front*) *back*)
T

* (defparameter *empty* nil)
*EMPTY*

* (nconc *empty* (list 5))
(5)

* *empty*
NIL
```

After `append`, `*front*` is still `(1 2)`.  After `nconc`, `*front*` is `(1 2 3 4)`---its last cell now points to the first cell of `*back*`, and `eq` confirms that the tail of `*front*` *is* `*back*`, not a copy of it:

```mermaid
flowchart LR
    front(["*front*"]) --> a["1 | •"] --> b["2 | •"] --> c["3 | •"] --> d["4 | NIL"]
    back(["*back*"]) --> c
```

The last three forms show a trap.  `*empty*` holds `nil`, and `nil` has no last cell to change, so `nconc` simply returns the other list---and `*empty*` is still `NIL` afterwards.  With destructive functions, always use the return value, as in `(setf *empty* (nconc *empty* (list 5)))`, rather than counting on the variable being updated.

Never use `nconc` on a quoted literal list, either.  Just as you saw in Exercise 1.4.7, modifying a literal has undefined consequences, and the bugs it causes can be very hard to track down.

## Exercise 1.4.17

**Circular Lists**

Because you can change the cdr of a cons-cell, nothing stops you from pointing the last cell of a list back at its first cell.  The result is a *circular list*, which goes round and round forever.

Before you try it, there is one thing you have to do first.  By default, the Lisp printer has no idea a list might loop back on itself, so it would keep printing the same elements forever.  Setting the variable `*print-circle*` to true tells the printer to look out for shared and circular structure and to print it with labels instead.

### In the REPL

```lisp
(setf *print-circle* t)

(defparameter *cycle* (list 1 2 3))

(setf (cdr (last *cycle*)) *cycle*)

*cycle*

(nth 5 *cycle*)

(list-length *cycle*)

(list-length '(1 2 3))
```

### What You Should See

```lisp
* (setf *print-circle* t)
T

* (defparameter *cycle* (list 1 2 3))
*CYCLE*

* (setf (cdr (last *cycle*)) *cycle*)
#1=(1 2 3 . #1#)

* *cycle*
#1=(1 2 3 . #1#)

* (nth 5 *cycle*)
3

* (list-length *cycle*)
NIL

* (list-length '(1 2 3))
3
```

`(setf (cdr (last *cycle*)) *cycle*)` takes the last cell of `*cycle*` and stores the list itself in its cdr.  The printer shows the result as `#1=(1 2 3 . #1#)`: `#1=` labels the list, and `#1#` refers back to it, meaning "and then the whole thing again".  If you drew it, the arrow from the last cell would loop back to the first:

```mermaid
flowchart LR
    a["1 | •"] --> b["2 | •"] --> c["3 | •"] --> a
```

Since the list never ends, `(nth 5 *cycle*)` happily goes round again and returns `3`.  Functions that need to reach the end of the list are another matter.  `length` expects a proper list, and in SBCL it never returns when given a circular one, so don't try it; `list-length` is the safe alternative, and it returns `NIL` for a circular list instead of looping forever.

Circular lists are rare in everyday code, but they do turn up, sometimes by accident.  Knowing about `*print-circle*` will save you from a hung REPL when they do.

## Exercise 1.4.18

**Shared Structure**

Circular lists are an extreme case of something much more common: *shared structure*, where two lists contain the very same cons-cells.  You have already seen it happen with `push`, `append`, and `nconc`.  Sharing saves time and memory, but it means that changing one list can change another.

### In the REPL

```lisp
(defparameter *tail* (list 3 4))

(defparameter *x* (cons 1 *tail*))

(defparameter *y* (cons 2 *tail*))

(eq (cdr *x*) (cdr *y*))

(setf (car *tail*) 'three)

*x*

*y*

(defparameter *z* (cons 2 (copy-list *tail*)))

(setf (car *tail*) 3)

*z*

(setf *print-circle* t)

(list *x* *y*)
```

### What You Should See

```lisp
* (defparameter *tail* (list 3 4))
*TAIL*

* (defparameter *x* (cons 1 *tail*))
*X*

* (defparameter *y* (cons 2 *tail*))
*Y*

* (eq (cdr *x*) (cdr *y*))
T

* (setf (car *tail*) 'three)
THREE

* *x*
(1 THREE 4)

* *y*
(2 THREE 4)

* (defparameter *z* (cons 2 (copy-list *tail*)))
*Z*

* (setf (car *tail*) 3)
3

* *z*
(2 THREE 4)

* (setf *print-circle* t)
T

* (list *x* *y*)
((1 . #1=(3 4)) (2 . #1#))
```

`*x*` and `*y*` each start with their own new cell, but their tails are the same list, `*tail*`---`eq` confirms it.  So when you change the car of `*tail*`, the change shows up in *both* lists:

```mermaid
flowchart LR
    x(["*x*"]) --> x1["1 | •"] --> t1["3 | •"] --> t2["4 | NIL"]
    y(["*y*"]) --> y1["2 | •"] --> t1
    tail(["*tail*"]) --> t1
```

`*z*` was built from `(copy-list *tail*)` instead, which makes fresh cons-cells with the same elements.  When you change `*tail*` back, `*z*` doesn't change: it still holds `THREE`, the value that was in `*tail*` when the copy was made.

The last form uses `*print-circle*` again.  With it turned on, the printer labels any structure it sees more than once, not just circular structure, so `#1=(3 4)` and `#1#` show you exactly which part of the two lists is shared.

Shared structure isn't a bug---much of Lisp's efficiency depends on it.  But before you change a list destructively, ask yourself whether anything else might be sharing it, and copy it first if you aren't sure.

## Exercise 1.4.19

**Quoting**

As this chapter's introduction explained, Lisp code is made of lists, and the only difference between code and data is whether the list is evaluated.  `quote` is how you tell Lisp not to evaluate something: `(quote x)` returns `x` exactly as it was read.  The apostrophe you have been using all along is just a shorter way to write it, so `'x` means `(quote x)`.

### In the REPL

```lisp
(quote (1 2 3))

'(1 2 3)

'(a (b c) (d (e f)))

(+ 1 2)

'(+ 1 2)

(list '+ 1 2)

(eval (list '+ 1 2))

''a

(car ''a)
```

### What You Should See

```lisp
* (quote (1 2 3))
(1 2 3)

* '(1 2 3)
(1 2 3)

* '(a (b c) (d (e f)))
(A (B C) (D (E F)))

* (+ 1 2)
3

* '(+ 1 2)
(+ 1 2)

* (list '+ 1 2)
(+ 1 2)

* (eval (list '+ 1 2))
3

* ''a
'A

* (car ''a)
QUOTE
```

`(quote (1 2 3))` and `'(1 2 3)` are the same thing.  Quoting works at any depth, so a single quote at the front of `(a (b c) (d (e f)))` returns the whole nested structure unevaluated.

The next four forms show code and data side by side.  `(+ 1 2)` is evaluated as code and returns `3`.  Quoted, `'(+ 1 2)` is just a list of three elements: the symbol `+` and two numbers.  You can build the very same list with `list`, and when you hand it to `eval`, which you met in Exercise 1.3.2, it is evaluated as code after all.  This is homoiconicity in action.

The last two forms reveal what the apostrophe really is.  `''a` is `(quote (quote a))`: the outer quote stops evaluation, so you get back the list `(quote a)`, and its `car` is the symbol `QUOTE`.  SBCL prints that list as `'A`, but the Standard doesn't require this, and another Lisp could just as well print `(QUOTE A)`---the list is the same either way.

## Extra Credit Exercise 1.4.20

**More Quoting**

Sometimes you want a list that is *mostly* fixed, with a few parts filled in when the code runs.  The *backquote*, `` ` ``, works like an ordinary quote, except that anything inside it preceded by a comma, `,`, is evaluated and its value inserted in its place.  A comma followed by an at-sign, `,@`, evaluates an expression that returns a list and splices its *elements* in instead.

You will use backquote most often when you write macros, much later in this book, which is why this is an Extra Credit exercise.  But it is a list-building tool first and foremost, and you can use it anywhere.

### In the REPL

```lisp
`(1 2 3)

(defparameter *n* 5)

`(1 ,*n* 3)

`(1 *n* 3)

(defparameter *more* (list 6 7))

`(1 ,*more* 8)

`(1 ,@*more* 8)

`(the answer is ,(* 6 7))
```

### What You Should See

```lisp
* `(1 2 3)
(1 2 3)

* (defparameter *n* 5)
*N*

* `(1 ,*n* 3)
(1 5 3)

* `(1 *n* 3)
(1 *N* 3)

* (defparameter *more* (list 6 7))
*MORE*

* `(1 ,*more* 8)
(1 (6 7) 8)

* `(1 ,@*more* 8)
(1 6 7 8)

* `(the answer is ,(* 6 7))
(THE ANSWER IS 42)
```

With no commas, `` `(1 2 3) `` is the same as `'(1 2 3)`.  With a comma, `` `(1 ,*n* 3) `` evaluates `*n*` and puts its value, `5`, in the list.  Leave out the comma, and the symbol `*n*` goes into the list unevaluated, just as it would with an ordinary quote.

The next two forms show the difference between `,` and `,@`.  A plain comma inserts the value of `*more*` as a single element, giving you a nested list, much like `cons` did in Exercise 1.4.2; `,@` splices its elements into the surrounding list, much like `append`.

The last form shows that you can put any expression after a comma, not just a variable.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-16-handling-input/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-05-lookups-trees/">Next &raquo;</a><li>
</ul>
