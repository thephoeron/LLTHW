<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Lazy Streams</li>
</ol>

## Exercise 2.4.13

# Lazy Streams


A list holds all its elements at once.  A *stream*, in the pure frame's sense, holds its first element and a promise of the rest, so the rest is only computed when somebody asks for it.  That lets a stream be infinite: the natural numbers, every Fibonacci number, every prime, each made on demand, a few at a time.  Streams were made famous by *Structure and Interpretation of Computer Programs*, and they're built from nothing more than a cons and the `delay` from the last exercise.

`stream-cons` has to be a macro, so that its second argument is delayed instead of evaluated.  The rest are ordinary functions.

### In the REPL

```lisp
(defmacro delay (expression)
  "Return a promise to evaluate EXPRESSION when it's first forced."
  (let ((done (gensym "DONE")) (value (gensym "VALUE")))
    `(let ((,done nil) (,value nil))
       (lambda ()
         (unless ,done (setf ,value ,expression ,done t))
         ,value))))

(defmacro stream-cons (first rest)
  "Return a stream of FIRST followed by the stream that REST will make."
  `(cons ,first (delay ,rest)))

(defun stream-first (stream)
  "Return the first element of STREAM."
  (car stream))

(defun stream-rest (stream)
  "Return the rest of STREAM, computing it the first time."
  (funcall (cdr stream)))

(defun stream-take (n stream)
  "Return a list of the first N elements of STREAM."
  (if (or (zerop n) (null stream))
      '()
      (cons (stream-first stream) (stream-take (1- n) (stream-rest stream)))))

(defun integers-from (n)
  "Return the stream of integers from N upwards."
  (stream-cons n (integers-from (1+ n))))

(defun stream-filter (test stream)
  "Return the stream of the elements of STREAM that pass TEST."
  (cond ((null stream) nil)
        ((funcall test (stream-first stream))
         (stream-cons (stream-first stream) (stream-filter test (stream-rest stream))))
        (t (stream-filter test (stream-rest stream)))))

(defun stream-map (function stream)
  "Return the stream of the results of FUNCTION on each element of STREAM."
  (when stream
    (stream-cons (funcall function (stream-first stream))
                 (stream-map function (stream-rest stream)))))

(stream-take 5 (integers-from 1))

(stream-take 5 (stream-map (lambda (n) (* n n)) (integers-from 1)))

(defun fibonacci-from (a b)
  "Return the stream of Fibonacci numbers starting with A and B."
  (stream-cons a (fibonacci-from b (+ a b))))

(stream-take 12 (fibonacci-from 0 1))

(defun sieve (stream)
  "Return the stream of primes from STREAM, by the sieve of Eratosthenes."
  (let ((prime (stream-first stream)))
    (stream-cons prime
                 (sieve (stream-filter (lambda (n) (plusp (mod n prime)))
                                       (stream-rest stream))))))

(stream-take 10 (sieve (integers-from 2)))
```

### What You Should See

```lisp
* (defmacro delay (expression)
    "Return a promise to evaluate EXPRESSION when it's first forced."
    (let ((done (gensym "DONE")) (value (gensym "VALUE")))
      `(let ((,done nil) (,value nil))
         (lambda ()
           (unless ,done (setf ,value ,expression ,done t))
           ,value))))
DELAY

* (defmacro stream-cons (first rest)
    "Return a stream of FIRST followed by the stream that REST will make."
    `(cons ,first (delay ,rest)))
STREAM-CONS

* (defun stream-first (stream)
    "Return the first element of STREAM."
    (car stream))
STREAM-FIRST

* (defun stream-rest (stream)
    "Return the rest of STREAM, computing it the first time."
    (funcall (cdr stream)))
STREAM-REST

* (defun stream-take (n stream)
    "Return a list of the first N elements of STREAM."
    (if (or (zerop n) (null stream))
        '()
        (cons (stream-first stream) (stream-take (1- n) (stream-rest stream)))))
STREAM-TAKE

* (defun integers-from (n)
    "Return the stream of integers from N upwards."
    (stream-cons n (integers-from (1+ n))))
INTEGERS-FROM

* (defun stream-filter (test stream)
    "Return the stream of the elements of STREAM that pass TEST."
    (cond ((null stream) nil)
          ((funcall test (stream-first stream))
           (stream-cons (stream-first stream) (stream-filter test (stream-rest stream))))
          (t (stream-filter test (stream-rest stream)))))
STREAM-FILTER

* (defun stream-map (function stream)
    "Return the stream of the results of FUNCTION on each element of STREAM."
    (when stream
      (stream-cons (funcall function (stream-first stream))
                   (stream-map function (stream-rest stream)))))
STREAM-MAP

* (stream-take 5 (integers-from 1))
(1 2 3 4 5)

* (stream-take 5 (stream-map (lambda (n) (* n n)) (integers-from 1)))
(1 4 9 16 25)

* (defun fibonacci-from (a b)
    "Return the stream of Fibonacci numbers starting with A and B."
    (stream-cons a (fibonacci-from b (+ a b))))
FIBONACCI-FROM

* (stream-take 12 (fibonacci-from 0 1))
(0 1 1 2 3 5 8 13 21 34 55 89)

* (defun sieve (stream)
    "Return the stream of primes from STREAM, by the sieve of Eratosthenes."
    (let ((prime (stream-first stream)))
      (stream-cons prime
                   (sieve (stream-filter (lambda (n) (plusp (mod n prime)))
                                         (stream-rest stream))))))
SIEVE

* (stream-take 10 (sieve (integers-from 2)))
(2 3 5 7 11 13 17 19 23 29)
```

`(integers-from 1)` looks like an infinite recursion, since `integers-from` calls itself with no test, but the call is inside `stream-cons`, so it's delayed, and `stream-take` only forces five of them.  `stream-map` and `stream-filter` make new streams from old ones the same way, lazily, so mapping over an infinite stream is fine: only the squares you take are computed.

The Fibonacci stream carries two numbers forward instead of one, and the sieve is the most elegant program in this chapter.  The primes are the first number of the stream, followed by the primes among the numbers that the first one doesn't divide.  Each prime adds a filter to the stream behind it, so the tenth prime, 29, has passed through nine filters, one for each prime before it.  That makes it slow for large primes, much slower than the sieve over a vector in Chapter 1.28, but it's a definition that reads like the mathematics, and it never needs to know in advance how many primes you'll ask for.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-12-laziness/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-14-edges/">Next &raquo;</a><li>
</ul>
