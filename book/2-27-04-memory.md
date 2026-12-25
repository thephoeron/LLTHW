<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Foreign Memory</li>
</ol>

## Exercise 2.27.4

# Foreign Memory


Lisp's garbage collector manages Lisp's heap, and knows nothing about memory C allocates, or about memory Lisp allocates for C.  So foreign memory follows C's rule: whoever allocates it frees it, exactly once, and nobody uses it after it's freed.  CFFI gives you two ways to keep that rule.  `cffi:with-foreign-object` allocates memory for the length of its body, on the stack where it can, and frees it when the body exits, however it exits, which is the way to use for memory a call needs only while it runs; and `cffi:foreign-alloc` allocates memory that lasts until `cffi:foreign-free` frees it, for memory that has to outlive the call that made it.

`cffi:mem-aref` reads and writes the elements of foreign memory, as `aref` does an array's, given the memory's pointer, the element's foreign type and an index.  `cffi:foreign-string-alloc` copies a Lisp string into foreign memory, which then has to be freed, and `cffi:foreign-string-to-lisp` copies a C string back.  The C library's `memset` and `strncpy` work on such memory directly, which shows it's really C's.

### In the REPL

```lisp
(ql:quickload "cffi" :silent t)

(cffi:with-foreign-object (loads :int 5)
  (dotimes (index 5)
    (setf (cffi:mem-aref loads :int index) (* index 100)))
  (loop for index below 5 collect (cffi:mem-aref loads :int index)))

(cffi:with-foreign-object (buffer :char 8)
  (cffi:foreign-funcall "memset" :pointer buffer :int (char-code #\x) :size 7 :pointer)
  (setf (cffi:mem-aref buffer :char 7) 0)
  (cffi:foreign-string-to-lisp buffer))

(defparameter *name* (cffi:foreign-string-alloc "Alec"))

(cffi:foreign-funcall "strlen" :pointer *name* :size)

(cffi:with-foreign-object (copy :char 16)
  (cffi:foreign-funcall "strncpy" :pointer copy :pointer *name* :size 16 :pointer)
  (cffi:foreign-string-to-lisp copy))

(cffi:foreign-free *name*)

(setf *name* nil)
```

### What You Should See

```lisp
* (ql:quickload "cffi" :silent t)
("cffi")

* (cffi:with-foreign-object (loads :int 5)
    (dotimes (index 5)
      (setf (cffi:mem-aref loads :int index) (* index 100)))
    (loop for index below 5 collect (cffi:mem-aref loads :int index)))
(0 100 200 300 400)

* (cffi:with-foreign-object (buffer :char 8)
    (cffi:foreign-funcall "memset" :pointer buffer :int (char-code #\x) :size 7 :pointer)
    (setf (cffi:mem-aref buffer :char 7) 0)
    (cffi:foreign-string-to-lisp buffer))
"xxxxxxx"
7

* (defparameter *name* (cffi:foreign-string-alloc "Alec"))
*NAME*

* (cffi:foreign-funcall "strlen" :pointer *name* :size)
4

* (cffi:with-foreign-object (copy :char 16)
    (cffi:foreign-funcall "strncpy" :pointer copy :pointer *name* :size 16 :pointer)
    (cffi:foreign-string-to-lisp copy))
"Alec"
4

* (cffi:foreign-free *name*)
NIL

* (setf *name* nil)
NIL
```

The five integers were written into foreign memory and read back, and the memory was freed when `with-foreign-object` finished.  `memset` filled seven octets with `x`, the zero added by hand ended the string, and CFFI copied it back into a Lisp string, which is a new Lisp object, not the foreign memory.

`*name*` held a C string in memory that would last until freed, so C functions could be given the pointer, as `strlen` and `strncpy` were; then it was freed, and the variable set to `nil`, so that nothing could use the pointer again.  Using a pointer after freeing its memory, or freeing it twice, has no defined consequences in C, which in practice means anything from no visible effect to a crash of the whole Lisp image, as Exercise 2.25.4 found; setting the variable to `nil` is a habit worth keeping.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-03-types/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-05-callbacks/">Next &raquo;</a><li>
</ul>
