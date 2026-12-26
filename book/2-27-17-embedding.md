<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Embedding Python</li>
</ol>

## Extra Credit Exercise 2.27.17

# Embedding Python


`burgled-batteries` embedded Python: it loaded Python's own library, `libpython`, into the Lisp process, and called Python's C interface to run code and convert objects, all inside one process, with no copying through text.  It was fast, and it was fragile: it was written for Python 2, Python's C interface changes between versions, and two runtimes in one process have to agree about threads, signals and memory, which neither was written to do.  It hasn't been updated since 2016, and the bridges that replaced it, like `py4cl2`, run Python separately.

Calling `libpython` directly through CFFI shows what embedding means.  `Py_InitializeEx` starts an interpreter inside the Lisp process, given 0 so that Python doesn't install its own signal handlers over the ones SBCL depends on, `PyRun_SimpleString` runs a string of Python code in it, and `Py_FinalizeEx` stops it.  Python's output goes to the process's C-level standard output, not to Lisp's, so the code writes its answer to a file instead, which Lisp reads, named by its full path, since Python, like SQLite, resolves a relative name against the process's working directory.  The library's name depends on your Python's version and platform: here it's `libpython3.12.so`, and yours may be another version, a `.dylib` on macOS, or a `.dll` on Windows.

### In the REPL

```lisp
(ql:quickload "cffi" :silent t)

(cffi:load-foreign-library "libpython3.12.so")

(cffi:foreign-funcall "Py_InitializeEx" :int 0 :void)

(cffi:foreign-funcall "Py_IsInitialized" :int)

(cffi:foreign-funcall "PyRun_SimpleString"
                      :string (format nil "import math; open('~A', 'w').write(str(math.factorial(20)))"
                                      (namestring (merge-pathnames "answer.txt")))
                      :int)

(with-open-file (in "answer.txt") (read in))

(cffi:foreign-funcall "PyRun_SimpleString" :string "this is not python" :int)

(cffi:foreign-funcall "Py_FinalizeEx" :int)
```

### What You Should See

```lisp
* (ql:quickload "cffi" :silent t)
("cffi")

* (cffi:load-foreign-library "libpython3.12.so")
#<CFFI:FOREIGN-LIBRARY LIBPYTHON3.12.SO-857 "libpython3.12.so">

* (cffi:foreign-funcall "Py_InitializeEx" :int 0 :void)

* (cffi:foreign-funcall "Py_IsInitialized" :int)
1

* (cffi:foreign-funcall "PyRun_SimpleString"
                        :string (format nil "import math; open('~A', 'w').write(str(math.factorial(20)))"
                                        (namestring (merge-pathnames "answer.txt")))
                        :int)
0

* (with-open-file (in "answer.txt") (read in))
2432902008176640000

* (cffi:foreign-funcall "PyRun_SimpleString" :string "this is not python" :int)
-1

* (cffi:foreign-funcall "Py_FinalizeEx" :int)
0
```

Python started inside the Lisp process, ran a line of code that computed twenty factorial and wrote it to a file, and Lisp read the number back, the same number Lisp's own arithmetic would give.  A line naming something Python has never heard of returned -1, Python's sign of failure, and Python printed its own error to the process's standard error, where Lisp's REPL never saw it.  Then Python was finalized, and freed its interpreter.

Everything else an embedding needs, converting Python objects to Lisp and back, holding Python's references correctly so its garbage collector frees them at the right time, handling Python's exceptions as Lisp conditions, and doing all of it for every version of Python, is the work `burgled-batteries` did, and the reason it was hard to keep alive.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-16-shipping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-18-elsewhere/">Next &raquo;</a><li>
</ul>
