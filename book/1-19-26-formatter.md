<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Compiling Control Strings</li>
</ol>

## Exercise 1.19.26

# Compiling Control Strings

Every time `format` gets a control string, it has to read the string to find the directives in it, before it can do any formatting.  The `formatter` macro does that work once, ahead of time: it takes a control string, which isn't evaluated, and returns a function that does what `format` would do with that string.

The function it returns takes a stream, then the arguments for the control string, and prints to the stream.  What it returns is the tail of the argument list that it didn't use, or `nil` if it used them all.  And anywhere `format` accepts a control string, it also accepts a function like this one: the Standard calls either kind a *format control*.

### In the REPL

```lisp
(defparameter *greeting* (formatter "Hello, ~A and ~A!"))

(format nil *greeting* "Tom" "Pat")

(funcall *greeting* *standard-output* "Tom" "Pat" "Lewis and Clark")

(functionp *greeting*)

(format t *greeting* "Tom" "Pat")
```

### What You Should See

```lisp
* (defparameter *greeting* (formatter "Hello, ~A and ~A!"))
*GREETING*

* (format nil *greeting* "Tom" "Pat")
"Hello, Tom and Pat!"

* (funcall *greeting* *standard-output* "Tom" "Pat" "Lewis and Clark")
Hello, Tom and Pat!
("Lewis and Clark")

* (functionp *greeting*)
T

* (format t *greeting* "Tom" "Pat")
Hello, Tom and Pat!
NIL
```

The first form makes the function, and the second passes it to `format` in place of a control string, with the same result the string would give.  The third calls the function directly, with `funcall`: it prints to the stream you give it, and returns the argument it didn't use.  A function made by `formatter` is an ordinary function object, as the fourth form shows, and you can call it, store it, and pass it around like any other funcallable object from Chapter 1.9.

The last form is the most important.  When `format` is given a format control that's a function, it calls the function with the stream and the arguments, and then returns as it always does: `NIL` for a destination of `t`.  The unused arguments that the function returns are only for callers that call it directly.

`formatter` checks the control string when it's expanded, and the Standard allows it to signal an error then, at compile time, if the string isn't a valid control string, rather than when the code runs.  That alone can be a good reason to use it: SBCL, for example, will warn you about a malformed control string as soon as you compile your code.  But whether you get that warning, and how much faster the compiled function runs than the string would, depend on your implementation.  Some implementations already compile constant control strings for you when they compile a call to `format`.

Use `formatter` when you call the same control string in many places, or many times; give the function a name, and your code says what it's printing, not just how.  You'll see that idea again in Exercise 1.19.27.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-25-pretty-printing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-27-format-style/">Next &raquo;</a><li>
</ul>
