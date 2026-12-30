<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Docstrings That Help</li>
</ol>

## Exercise 1.24.2

# Docstrings That Help

A comment is for somebody who's reading your code.  A *docstring*, which you met in Exercise 1.11.1, is for somebody who isn't.  They only want to call your function, and they'd rather not read it first.  So a docstring has a different job: it has to say everything that a caller needs, and nothing else.

### In the REPL

```lisp
(defun split-fare (fare people)
  "Splits the fare."
  (ceiling fare people))

(defun split-fare (fare people)
  "Return what each of PEOPLE pays for FARE, rounded up to a whole credit.
The second value is FARE minus what they pay together: zero, or negative
if they pay too much.  Signal a TYPE-ERROR unless PEOPLE is a positive
integer."
  (check-type people (integer 1))
  (ceiling fare people))

(split-fare 1000 3)

(split-fare 1000 0)

(write-line (documentation 'split-fare 'function))
```

### What You Should See

```lisp
* (defun split-fare (fare people)
    "Splits the fare."
    (ceiling fare people))
SPLIT-FARE

* (defun split-fare (fare people)
    "Return what each of PEOPLE pays for FARE, rounded up to a whole credit.
The second value is FARE minus what they pay together: zero, or negative
if they pay too much.  Signal a TYPE-ERROR unless PEOPLE is a positive
integer."
    (check-type people (integer 1))
    (ceiling fare people))
SPLIT-FARE

* (split-fare 1000 3)
334
-2

* (split-fare 1000 0)
;; Error (TYPE-ERROR): The value of PEOPLE is 0, which is not of type (INTEGER 1).

* (write-line (documentation 'split-fare 'function))
Return what each of PEOPLE pays for FARE, rounded up to a whole credit.
The second value is FARE minus what they pay together: zero, or negative
if they pay too much.  Signal a TYPE-ERROR unless PEOPLE is a positive
integer.
"Return what each of PEOPLE pays for FARE, rounded up to a whole credit.
The second value is FARE minus what they pay together: zero, or negative
if they pay too much.  Signal a TYPE-ERROR unless PEOPLE is a positive
integer."
```

"Splits the fare" is what you could have guessed from the name.  It leaves out everything that you'd have to ask about.  Is it rounded up, down, or not at all?  What's that second value?  What happens if nobody's going?

The second docstring answers all of those.  When you write one, go through this list:

* What does it return?  Don't forget the second value, if there is one.
* What does each argument mean, and what kind of thing may it be?
* What does it change?  If it prints something, or alters its arguments, say so.
* Which conditions might it signal, and when?

How it works isn't on the list.  If you say that it uses `ceiling`, then you've made a promise, and you can't change your mind later.

There are a few conventions, and Lispers will expect them.  Begin with a verb, as if you were giving an order: "Return", not "Returns" or "This function returns".  Write the names of arguments, and of anything else in Lisp, in capitals.  Make the first line a whole sentence, if it'll fit, because many tools show only that line in their lists.  And start the other lines at the left margin.  It spoils the look of your indentation, but every space that you put in the string is part of the string.

Notice that writing the docstring changed the code.  Once you'd promised an error, you had to add the `check-type`, from Exercise 1.19.4, to keep your word.  This happens all the time.  If it's hard to write down what a function does, there's often something wrong with the function.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-01-comments/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-03-everything-else/">Next &raquo;</a><li>
</ul>
