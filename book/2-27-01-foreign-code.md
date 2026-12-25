<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Foreign Code in Lisp</li>
</ol>

## Exercise 2.27.1

# Foreign Code in Lisp


A *foreign function* is a function written in another language, compiled into machine code that follows that language's conventions: where its arguments go, in which registers or on the stack, what types they are, and where its result comes back.  For almost every operating system, those conventions are C's, so "foreign" in Lisp usually means "callable as C", whether the library was written in C, C++, Rust, Fortran or anything else that can present a C interface.  A *foreign function interface* is the part of a Lisp implementation that calls such functions, converting Lisp's values to C's on the way in and C's to Lisp's on the way out.

Every implementation has its own: SBCL's is `sb-alien`, LispWorks' is `fli`, Allegro's is `ff`.  CFFI, the Common Foreign Function Interface, is a library that gives you one interface over all of them, so that a binding written with CFFI works in any implementation CFFI supports, which is most of them; nearly every library in Quicklisp that binds foreign code uses it.  The simplest thing CFFI does is `cffi:foreign-funcall`, which calls a foreign function by its name in C, with each argument preceded by its C type and the result's type at the end.

The C library itself, `libc`, is already loaded into every Lisp process, since the Lisp runtime is a C program, so its functions can be called without loading anything.

### In the REPL

```lisp
(ql:quickload "cffi" :silent t)

(cffi:foreign-funcall "strlen" :string "Margrethe" :size)

(cffi:foreign-funcall "abs" :int -42 :int)

(cffi:foreign-funcall "toupper" :int (char-code #\a) :int)

(code-char (cffi:foreign-funcall "toupper" :int (char-code #\a) :int))

(cffi:null-pointer-p (cffi:foreign-symbol-pointer "strlen"))

(cffi:foreign-symbol-pointer "no_such_function_anywhere")
```

### What You Should See

```lisp
* (ql:quickload "cffi" :silent t)
("cffi")

* (cffi:foreign-funcall "strlen" :string "Margrethe" :size)
9

* (cffi:foreign-funcall "abs" :int -42 :int)
42

* (cffi:foreign-funcall "toupper" :int (char-code #\a) :int)
65

* (code-char (cffi:foreign-funcall "toupper" :int (char-code #\a) :int))
#\A

* (cffi:null-pointer-p (cffi:foreign-symbol-pointer "strlen"))
NIL

* (cffi:foreign-symbol-pointer "no_such_function_anywhere")
NIL
```

`strlen` counted the characters of a Lisp string, which CFFI converted into a C string, an array of octets ending in a zero, for the length of the call, and freed afterwards.  `abs` and `toupper` took and returned C integers; `toupper` works on character codes, as C's characters are small integers, so the Lisp character went in as its code and came back as a code too.

`cffi:foreign-symbol-pointer` looks a name up among the functions and variables loaded into the process, and returns its address, a *foreign pointer*, or `nil` if there's no such name.  That lookup is what every foreign call starts with, and it's the reason the next exercise matters: a function in a library that isn't loaded has no address, and can't be called.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-00-foreign-libs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-02-loading/">Next &raquo;</a><li>
</ul>
