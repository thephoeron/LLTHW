<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Python Libraries from Lisp</li>
</ol>

## Exercise 2.27.13

# Python Libraries from Lisp


Python's standard library is large, and Python's other libraries larger, and some of them have no Lisp equivalent, or none as complete.  `py4cl2:pycall` calls a Python function, named as Python names it, with Lisp arguments converted to Python values: numbers to numbers, strings to strings, lists and vectors to Python lists, and hash tables to dictionaries.  `py4cl2:pyexec` with an `import` statement makes a module available first, as it would be at Python's own prompt.

The conversion works both ways, by value: what comes back is a Lisp copy of Python's result, not a reference into Python's memory, which is what makes a process bridge safe, and what makes it slow for large data, since everything is written as text and read again.  A Python object that can't be converted, such as an open file, can't come back at all, and has to be kept on the Python side, in a variable, and used there.

### In the REPL

```lisp
(ql:quickload "py4cl2" :silent t)

(py4cl2:pyexec "import statistics, json, math")

(py4cl2:pycall "statistics.mean" (list 12 12 3 1 0))

(py4cl2:pycall "statistics.median" (vector 12 12 3 1 0))

(py4cl2:pycall "math.comb" 12 3)

(py4cl2:pycall "json.dumps" (list 1 "two" 3.5d0))

(let ((table (make-hash-table :test 'equal)))
  (setf (gethash "Alec" table) 12
        (gethash "Margrethe" table) 12)
  (py4cl2:pycall "len" table))

(py4cl2:pyexec "worlds = sorted({'Kansas': 3, 'Denmark': 2, 'Hell': 1}.items(), key=lambda item: item[1])")

(py4cl2:pyeval "worlds")

(py4cl2:pystop)
```

### What You Should See

```lisp
* (ql:quickload "py4cl2" :silent t)
("py4cl2")

* (py4cl2:pyexec "import statistics, json, math")

* (py4cl2:pycall "statistics.mean" (list 12 12 3 1 0))
5.6d0

* (py4cl2:pycall "statistics.median" (vector 12 12 3 1 0))
3

* (py4cl2:pycall "math.comb" 12 3)
220

* (py4cl2:pycall "json.dumps" (list 1 "two" 3.5d0))
"[1, \"two\", 3.5]"

* (let ((table (make-hash-table :test 'equal)))
    (setf (gethash "Alec" table) 12
          (gethash "Margrethe" table) 12)
    (py4cl2:pycall "len" table))
2

* (py4cl2:pyexec "worlds = sorted({'Kansas': 3, 'Denmark': 2, 'Hell': 1}.items(), key=lambda item: item[1])")

* (py4cl2:pyeval "worlds")
#(("Hell" 1) ("Denmark" 2) ("Kansas" 3))

* (py4cl2:pystop)
0
```

The mean and median came from Python's `statistics` module, given a Lisp list and a Lisp vector, and came back as Lisp numbers; `math.comb` counted the ways to choose 3 of 12; and `json.dumps` wrote a Lisp list as JSON, by way of Python.  A hash table went across as a dictionary, which Python could count.  The sorted list of pairs was built in Python, from a dictionary and a `lambda` that never left Python, and came back as a vector of lists, Python's list a Lisp vector and its tuples Lisp lists.

That's the shape of most good uses of a bridge: do as much as possible on one side, and cross with small, simple values.  A computation that called across for every element of a large array would spend nearly all its time crossing.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-12-python/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-14-language/">Next &raquo;</a><li>
</ul>
