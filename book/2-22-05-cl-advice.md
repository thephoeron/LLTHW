<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Advising Ordinary Functions</li>
</ol>

## Exercise 2.22.5

# Advising Ordinary Functions


Methods are advice only for generic functions.  Ordinary functions, made with `defun`, have nowhere to put a `:before` method, and most of a program's functions are ordinary.  The cl-advice library, in Quicklisp, fills the gap: `defun-advisable` defines a function that can take advice, `make-advisable` converts an existing one, and `add-advice` and `remove-advice` add and remove before, after and around advice, as functions.  Around advice takes the next function to call as its first argument, as a method's `call-next-method` would be.

cl-advice converts a function by wrapping it in a funcallable object, from Exercise 2.21.20, which holds the original function and its advice, and installing the wrapper as the symbol's function.  It refuses to convert functions in locked packages, such as Common Lisp's own, and advice works best given as the names of functions, rather than anonymous ones, since a name can be removed by name.

### In the REPL

```lisp
(ql:quickload "cl-advice" :silent t)

(cl-advice:defun-advisable salute (crewman officer)
  "Return CREWMAN's salute to OFFICER."
  (format nil "~A salutes ~A." crewman officer))

(defun note-salute (crewman officer)
  "Before advice: print a note of the salute."
  (format t "~&(noted: ~A to ~A)~%" crewman officer))

(defun loud (next crewman officer)
  "Around advice: return NEXT's result in capitals."
  (string-upcase (funcall next crewman officer)))

(cl-advice:add-advice :before 'salute 'note-salute)

(salute "Tom" "Steve")

(cl-advice:add-advice :around 'salute 'loud)

(salute "Tom" "Steve")

(cl-advice:list-advice 'salute)

(cl-advice:remove-advice :around 'salute 'loud)

(salute "Babcock" "Urquhart")

(cl-advice:advisable-function-p #'salute)
```

### What You Should See

```lisp
* (ql:quickload "cl-advice" :silent t)
("cl-advice")

* (cl-advice:defun-advisable salute (crewman officer)
    "Return CREWMAN's salute to OFFICER."
    (format nil "~A salutes ~A." crewman officer))
NIL

* (defun note-salute (crewman officer)
    "Before advice: print a note of the salute."
    (format t "~&(noted: ~A to ~A)~%" crewman officer))
NOTE-SALUTE

* (defun loud (next crewman officer)
    "Around advice: return NEXT's result in capitals."
    (string-upcase (funcall next crewman officer)))
LOUD

* (cl-advice:add-advice :before 'salute 'note-salute)
NOTE-SALUTE

* (salute "Tom" "Steve")
(noted: Tom to Steve)
"Tom salutes Steve."

* (cl-advice:add-advice :around 'salute 'loud)
LOUD

* (salute "Tom" "Steve")
(noted: Tom to Steve)
"TOM SALUTES STEVE."

* (cl-advice:list-advice 'salute)
(NOTE-SALUTE)
(LOUD)
NIL

* (cl-advice:remove-advice :around 'salute 'loud)
NIL

* (salute "Babcock" "Urquhart")
(noted: Babcock to Urquhart)
"Babcock salutes Urquhart."

* (cl-advice:advisable-function-p #'salute)
T
```

The before advice printed its note, then the function returned its salute; with the around advice too, the salute came back in capitals.  `list-advice` shows what's installed, and after the around advice was removed by name, Babcock's salute was ordinary again, still noted.  The function object is now an advisable function, the library's funcallable instance.

The library and CLOS's methods are two ways of doing the same thing, for the two kinds of function: advice on generic functions as methods, which CLOS combines for you, and advice on ordinary functions as a wrapper, which cl-advice dispatches itself.  The rest of the chapter works with generic functions, because the MOP lets a program find them and their methods, which is what pointcuts need.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-04-own-file/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-06-pointcuts/">Next &raquo;</a><li>
</ul>
