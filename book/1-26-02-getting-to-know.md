<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Getting to Know a Library</li>
</ol>

## Exercise 1.26.2

# Getting to Know a Library

Once you have found a library that looks promising, a few minutes of exploring it at the REPL can tell you things that its README leaves out.  The tools for looking inside a running Lisp that you learned in Chapter 1.24 work just as well on another Lisper's code as they do on your own.

In this exercise, we will be exploring a small library called `split-sequence`, which does exactly what its name suggests.

### In the REPL

```lisp
(ql:quickload "split-sequence" :silent t)

(asdf:system-description (asdf:find-system "split-sequence"))

(describe (find-package :split-sequence))

(describe 'split-sequence:split-sequence)

(split-sequence:split-sequence #\, "Pinero,Hugo,,Doctor")

(split-sequence:split-sequence #\, "Pinero,Hugo,,Doctor"
                               :remove-empty-subseqs t)

(split-sequence:split-sequence 0 #(1 9 0 3 9 0 5))

(split-sequence:split-sequence #\, "")

(asdf:system-source-directory "split-sequence")

(mapcar #'file-namestring
        (directory (merge-pathnames "*.lisp"
                                    (asdf:system-source-directory
                                     "split-sequence"))))
```

### What You Should See

```lisp
* (ql:quickload "split-sequence" :silent t)
("split-sequence")

* (asdf:system-description (asdf:find-system "split-sequence"))
"Splits a sequence into a list of subsequences
  delimited by objects satisfying a test."

* (describe (find-package :split-sequence))
#<PACKAGE "SPLIT-SEQUENCE">
  [package]


Use-list: COMMON-LISP
Exports: SPLIT-SEQUENCE, SPLIT-SEQUENCE-IF, SPLIT-SEQUENCE-IF-NOT
56 internal symbols.

* (describe 'split-sequence:split-sequence)
SPLIT-SEQUENCE:SPLIT-SEQUENCE
  [symbol]

SPLIT-SEQUENCE names a compiled function:
  Lambda-list: (DELIMITER SEQUENCE &KEY (START 0) (END NIL) (FROM-END NIL)
                (COUNT NIL) (REMOVE-EMPTY-SUBSEQS NIL)
                (TEST (FUNCTION EQL) TEST-P) (TEST-NOT NIL TEST-NOT-P)
                (KEY (FUNCTION IDENTITY)))
  Declared type: (FUNCTION * (VALUES LIST UNSIGNED-BYTE &REST T))
  Derived type: (FUNCTION
                 (T T &KEY (:START T) (:END T) (:FROM-END T) (:COUNT T)
                  (:REMOVE-EMPTY-SUBSEQS T) (:TEST T) (:TEST-NOT T) (:KEY T))
                 (VALUES LIST UNSIGNED-BYTE &OPTIONAL))
  Documentation:
    Return a list of subsequences in seq delimited by delimiter.
    If :remove-empty-subseqs is NIL, empty subsequences will be included
    in the result; otherwise they will be discarded.  All other keywords
    work analogously to those for CL:SUBSTITUTE.  In particular, the
    behaviour of :from-end is possibly different from other versions of
    this function; :from-end values of NIL and T are equivalent unless
    :count is supplied. :count limits the number of subseqs in the main
    resulting list. The second return value is an index suitable as an
    argument to CL:SUBSEQ into the sequence indicating where processing
    stopped.
  Source file: /home/you/quicklisp/dists/quicklisp/software/split-sequence-v2.0.1/api.lisp

* (split-sequence:split-sequence #\, "Pinero,Hugo,,Doctor")
("Pinero" "Hugo" "" "Doctor")
19

* (split-sequence:split-sequence #\, "Pinero,Hugo,,Doctor"
                                 :remove-empty-subseqs t)
("Pinero" "Hugo" "Doctor")
19

* (split-sequence:split-sequence 0 #(1 9 0 3 9 0 5))
(#(1 9) #(3 9) #(5))
7

* (split-sequence:split-sequence #\, "")
("")
0

* (asdf:system-source-directory "split-sequence")
#P"/home/you/quicklisp/dists/quicklisp/software/split-sequence-v2.0.1/"

* (mapcar #'file-namestring
          (directory (merge-pathnames "*.lisp"
                                      (asdf:system-source-directory
                                       "split-sequence"))))
("api.lisp" "documentation.lisp" "extended-sequence.lisp" "list.lisp"
 "package.lisp" "tests.lisp" "vector.lisp")
```

When you `describe` the package, you can see that it only exports three functions, few enough to learn the whole library in one sitting.  For a package with hundreds of exports, it's more practical to start from the one function you need, and work outward from there.

When you `describe` the function itself, you get its lambda list and its docstring, which together answer most questions about how to call it.  Trying it on a few edge cases will answer the rest: two delimiters in a row give you an empty string, unless you ask for it to be removed; an empty string gives you a list with one empty string in it; and a vector of numbers works just as well as a string, because the library accepts any kind of sequence.

With `asdf:system-source-directory`, you can find out where Quicklisp has put the source code, which will be in a different folder on your computer.  The files are ordinary Lisp code, and you can open them in your editor and read them like any others.  The one that contains the tests is often the most useful place to begin, since it's a collection of examples that are known to work, including some that you won't find in the documentation.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-01-choosing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-03-alexandria/">Next &raquo;</a><li>
</ul>
