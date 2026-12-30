<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Paradigms, Concepts and Languages</li>
</ol>

## Exercise 2.1.1

# Paradigms, Concepts and Languages


Peter Van Roy, who wrote one of the best books on the subject with Seif Haridi, *Concepts, Techniques, and Models of Computer Programming*, defines a programming paradigm as an approach to programming based on a coherent set of principles.  What makes his definition useful is the next step: each paradigm is defined by the *concepts* it's built from, and a language realizes one or more paradigms by providing their concepts.  He counts almost thirty paradigms in actual use, built from a much smaller number of concepts, the way a few dozen elements make every chemical compound.

Four of his concepts come up again and again: *records*, which group values together; *lexically scoped closures*, which you met in Chapter 1.10; *independence*, which is what lets parts of a program run concurrently; and *named state*, a name whose value can change over time.  Adding or removing one concept moves you from one paradigm to its neighbour.

The best way to see what a concept adds is to take it away.  Here is a counter written twice: first without named state, where the count is a value you pass along, and then with it, where the count lives in a closure and changes.  Then the same comparison on a bigger program: counting how many times a recursive function calls itself.

### In the REPL

```lisp
(defun next-count (count)
  "Return the count after COUNT."
  (1+ count))

(next-count (next-count (next-count 0)))

(defun make-counter ()
  "Return a function that counts how many times it's been called."
  (let ((count 0))
    (lambda () (incf count))))

(defparameter *counter* (make-counter))

(list (funcall *counter*) (funcall *counter*) (funcall *counter*))

(defun fibonacci-counting (n calls)
  "Return the Nth Fibonacci number, and CALLS plus the calls it took."
  (if (< n 2)
      (values n (1+ calls))
      (multiple-value-bind (a calls) (fibonacci-counting (- n 1) (1+ calls))
        (multiple-value-bind (b calls) (fibonacci-counting (- n 2) calls)
          (values (+ a b) calls)))))

(fibonacci-counting 10 0)

(defun fibonacci-with (counter n)
  "Return the Nth Fibonacci number, calling COUNTER once for each call."
  (funcall counter)
  (if (< n 2)
      n
      (+ (fibonacci-with counter (- n 1))
         (fibonacci-with counter (- n 2)))))

(let ((counter (make-counter)))
  (list (fibonacci-with counter 10) (funcall counter)))
```

### What You Should See

```lisp
* (defun next-count (count)
    "Return the count after COUNT."
    (1+ count))
NEXT-COUNT

* (next-count (next-count (next-count 0)))
3

* (defun make-counter ()
    "Return a function that counts how many times it's been called."
    (let ((count 0))
      (lambda () (incf count))))
MAKE-COUNTER

* (defparameter *counter* (make-counter))
*COUNTER*

* (list (funcall *counter*) (funcall *counter*) (funcall *counter*))
(1 2 3)

* (defun fibonacci-counting (n calls)
    "Return the Nth Fibonacci number, and CALLS plus the calls it took."
    (if (< n 2)
        (values n (1+ calls))
        (multiple-value-bind (a calls) (fibonacci-counting (- n 1) (1+ calls))
          (multiple-value-bind (b calls) (fibonacci-counting (- n 2) calls)
            (values (+ a b) calls)))))
FIBONACCI-COUNTING

* (fibonacci-counting 10 0)
55
177

* (defun fibonacci-with (counter n)
    "Return the Nth Fibonacci number, calling COUNTER once for each call."
    (funcall counter)
    (if (< n 2)
        n
        (+ (fibonacci-with counter (- n 1))
           (fibonacci-with counter (- n 2)))))
FIBONACCI-WITH

* (let ((counter (make-counter)))
    (list (fibonacci-with counter 10) (funcall counter)))
(55 178)
```

Without named state, the counter is just `1+`, and every count is a new value that you have to keep and pass back in.  That's simple, and you can always tell where a count came from, by reading the code.  With named state, `make-counter` hides the count in a closure, and each call changes it, so the same call gives a different answer each time.  That's exactly the thing a functional frame forbids, and exactly the thing a counter needs.

The Fibonacci example shows why the concept matters.  Without state, `fibonacci-counting` has to take the count in and give it back out, with a second value, and every call has to thread it through to the next one.  The counting has nothing to do with Fibonacci numbers, but it's spread across every line of the function.  With a counter, `fibonacci-with` makes one call to it, and the rest of the function is the Fibonacci numbers and nothing else.  The last value, 178, is the number of calls plus the one you made to read it: 177 calls, in both versions.

Van Roy calls this the *creative extension principle*, which he credits to Matthias Felleisen: when a program gets complicated for reasons that have nothing to do with the problem it solves, the language is missing a concept, and adding that one concept makes the complication disappear.  You'll use this principle at the end of the chapter, as a way to decide when to change paradigms.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-00-programming-paradigms/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-02-features/">Next &raquo;</a><li>
</ul>
