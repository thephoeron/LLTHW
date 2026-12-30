<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Generic Functions, Not Messages</li>
</ol>

## Exercise 2.5.1

# Generic Functions, Not Messages


In Smalltalk, Java and Python, a method belongs to a class.  You write `alec.greet(margrethe)`, the program looks at the class of `alec`, and it runs that class's `greet`.  The object comes first, and only its class decides.

CLOS starts somewhere else.  A *generic function* is a function, named by a symbol like any other, and you call it like any other: `(greet alec margrethe)`.  What makes it generic is that it holds a set of *methods*, each one specialized on the classes of the arguments it applies to.  When you call it, it looks at the classes of all its required arguments, finds the methods that fit, and runs the most specific.  The methods belong to the generic function, not to any class, and the classes don't need to know about them.

That means you can write a generic function for classes you didn't write, including the built-in ones.  Here's one for numbers, strings and lists, before there's a class of your own in sight.

### In the REPL

```lisp
(defgeneric size-of (thing)
  (:documentation "Return a word for how big THING is."))

(defmethod size-of ((thing integer))
  (if (< (abs thing) 10) "a small number" "a big number"))

(defmethod size-of ((thing string))
  (format nil "~D characters" (length thing)))

(defmethod size-of ((thing list))
  (format nil "~D items" (length thing)))

(mapcar #'size-of (list 7 1000 "Alec" '(a b c)))

(size-of 2.5)

(class-of 7)

(class-of "Alec")
```

### What You Should See

```lisp
* (defgeneric size-of (thing)
    (:documentation "Return a word for how big THING is."))
#<STANDARD-GENERIC-FUNCTION SIZE-OF (0)>

* (defmethod size-of ((thing integer))
    (if (< (abs thing) 10) "a small number" "a big number"))
#<STANDARD-METHOD SIZE-OF (INTEGER) {120C0C1733}>

* (defmethod size-of ((thing string))
    (format nil "~D characters" (length thing)))
#<STANDARD-METHOD SIZE-OF (STRING) {120C123C33}>

* (defmethod size-of ((thing list))
    (format nil "~D items" (length thing)))
#<STANDARD-METHOD SIZE-OF (LIST) {120C17CE23}>

* (mapcar #'size-of (list 7 1000 "Alec" '(a b c)))
("a small number" "a big number" "4 characters" "3 items")

* (size-of 2.5)
;; Error (ERROR): There is no applicable method for the generic function #<STANDARD-GENERIC-FUNCTION COMMON-LISP-USER::SIZE-OF (3)> when called with arguments (2.5). See also: The ANSI Standard, Section 7.6.6

* (class-of 7)
#<BUILT-IN-CLASS COMMON-LISP:FIXNUM>

* (class-of "Alec")
#<BUILT-IN-CLASS SB-KERNEL:SIMPLE-CHARACTER-STRING>
```

`defgeneric` and `defmethod` return the objects they define, and the REPL prints each method with a number in braces that identifies it in memory, and will be different on your computer.  `size-of` dispatches on the class of its argument: `7` and `1000` are integers, so the integer method runs for both, and the string and the list get their own methods.  `2.5` is a `single-float`, and no method is specialized on it or on any class it belongs to, so the call signals an error saying so; Exercise 2.5.9 looks at that error.  `class-of` shows the classes dispatch looked at, which are more specific than the classes the methods named: `7` is a `fixnum`, which is a kind of `integer`, so the `integer` method applies to it, and SBCL's strings belong to an internal class of its own, which is a kind of `string`.

Nothing about `integer` or `string` changed.  You added behaviour to them from outside, in your own code, which a language where methods live in classes only allows with special features, like extension methods or monkey-patching.  In CLOS, it's the normal way to work: classes hold data, generic functions hold behaviour, and the two are tied together by methods, which you can add wherever you need them.  The rest of the chapter builds both halves, starting with the simplest kind of class, a structure.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-00-clos/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-02-structures/">Next &raquo;</a><li>
</ul>
