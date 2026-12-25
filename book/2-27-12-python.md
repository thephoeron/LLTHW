<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">A Python Bridge</li>
</ol>

## Exercise 2.27.12

# A Python Bridge


Python's libraries are written in Python, or in C with Python's own interface around them, so they can't be called from Lisp through an FFI the way SQLite can: they need a Python interpreter to run in.  There are two ways to give them one.  A Lisp program can *embed* Python, loading the Python interpreter as a foreign library into the Lisp process and calling its C interface, which is what the `burgled-batteries` library did, and Extra Credit 2.27.17 tries; or it can run Python as a separate process, and talk to it, sending it code and data and reading back results, which is what `py4cl2` does.

A separate process is slower for each call, since everything crosses between the processes as text, but it can't crash the Lisp image, it needs no agreement between the two runtimes about threads, signals or memory, and it works with whatever Python is installed.  `py4cl2` starts Python the first time it's needed, `py4cl2:pyeval` evaluates a Python expression and returns its value, converted to Lisp, `py4cl2:pyexec` runs a Python statement, and `py4cl2:pystop` stops the Python process.  It needs Python 3 on your `PATH`, as `python3`.

### In the REPL

```lisp
(ql:quickload "py4cl2" :silent t)

(py4cl2:pyeval "1 + 2")

(py4cl2:pyeval "'Margrethe'.upper()")

(py4cl2:pyeval "[n * n for n in range(5)]")

(py4cl2:pyexec "travellers = {'Alec': 12, 'Margrethe': 12}")

(py4cl2:pyeval "sum(travellers.values())")

(handler-case (py4cl2:pyeval "1 / 0")
  (error (condition) (type-of condition)))

(py4cl2:pystop)
```

### What You Should See

```lisp
* (ql:quickload "py4cl2" :silent t)
("py4cl2")

* (py4cl2:pyeval "1 + 2")
3

* (py4cl2:pyeval "'Margrethe'.upper()")
"MARGRETHE"

* (py4cl2:pyeval "[n * n for n in range(5)]")
#(0 1 4 9 16)

* (py4cl2:pyexec "travellers = {'Alec': 12, 'Margrethe': 12}")

* (py4cl2:pyeval "sum(travellers.values())")
24

* (handler-case (py4cl2:pyeval "1 / 0")
    (error (condition) (type-of condition)))
PY4CL2:PYERROR

* (py4cl2:pystop)
0
```

Each expression was sent to Python, evaluated there, and its value converted back: an integer, a string, a list, which `py4cl2` returns as a Lisp vector, and a sum computed from a dictionary defined by an earlier statement, since the Python process keeps its state between calls.  Python's division by zero came back as a Lisp condition of `py4cl2`'s own type, carrying Python's error, rather than as a crash.

`pystop` ended the Python process, and its variables with it; the next call would start a fresh one.  The process boundary is a cost you pay on every call, and the next exercise measures what it buys.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-11-traps/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-13-python-libraries/">Next &raquo;</a><li>
</ul>
