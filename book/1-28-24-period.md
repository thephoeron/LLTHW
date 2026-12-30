<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Counting to a Period</li>
</ol>

## Exercise 1.28.24

# Counting to a Period

<!-- To be revisited by the author (2026-12-24): this exercise runs on OPEN-BLACKFIRE 0.6.0, and stops at 15.  Revisit it when OPEN-BLACKFIRE reaches 1.0.0, to show what it can do then. -->

In 1994, Peter Shor showed that factorizing comes down to finding the order of a number, which you met in Exercise 1.28.12, and that a quantum computer can find orders efficiently.  Everything else in his algorithm runs on an ordinary computer, and is built out of the pieces that are already in your library.

Pick a random `a` with no factor in common with `n`, and find its order `r`.  If `r` is even, and `a` to the power of `r`/2 isn't -1 modulo `n`, then it's one of the unexpected square roots of 1 from Exercise 1.28.16, and `gcd` with `n` gives you a factor.  For a number with two distinct prime factors, at least half of the possible values of `a` work.

The order is the only hard part, since an ordinary computer can only count.  A quantum computer puts a register of counting qubits into a superposition of every exponent, multiplies a second register by the powers of `a` modulo `n` under their control, and applies the inverse quantum Fourier transform to the counting qubits.  Measuring them gives you a number `y`, which divided by 2 to the power of the number of counting qubits is very close to `j`/`r`, for some random `j`.  With twice as many counting qubits as `n` has bits, plus one, `j`/`r` is always one of its convergents from Exercise 1.28.9.

In this exercise, you will run that circuit for 15 on OPEN-BLACKFIRE, a quantum computer simulator for Common Lisp, from the Ultralisp dist of Exercise 1.12.17.  Every order modulo 15 divides 4, so two counting qubits measure it exactly, alongside four qubits that hold the numbers below 16.

### In the REPL

```lisp
(ql:quickload '("number-theory" "open-blackfire") :silent t)

(defpackage :shor
  (:use :cl :number-theory :blackfire/register))

(in-package :shor)

(defun order-by-counting (a n)
  "Return the order of A modulo N, by counting."
  (loop for r from 1
        for x = (mod a n) then (mod (* x a) n)
        when (= x 1)
          return r))

(defun split-with-order (a r n)
  "Return a factor of N from the order R of A, or NIL if R is no help."
  (when (evenp r)
    (let ((half (power-mod a (/ r 2) n)))
      (unless (= half (1- n))
        (let ((g (gcd (1- half) n)))
          (when (< 1 g n)
            g))))))

(defun shor (n order)
  "Return a factor of N, using the function ORDER to find orders."
  (loop for a = (+ 2 (random (- n 3)))
        for g = (gcd a n)
        do (if (> g 1)
               (return g)
               (let ((factor (split-with-order a (funcall order a n) n)))
                 (when factor
                   (return factor))))))

(order-by-counting 7 15)

(power-mod 7 2 15)

(split-with-order 7 4 15)

(shor 3233 #'order-by-counting)

(time (order-by-counting 2 (* 10007 10009)))

(defun multiplier (a n)
  "Return the gate that multiplies a number below N by A, modulo N."
  (let* ((size (expt 2 (integer-length n)))
         (matrix (make-array (list size size) :initial-element 0)))
    (dotimes (y size (make-gate matrix))
      (setf (aref matrix (if (< y n) (mod (* a y) n) y) y) 1))))

(defun order-circuit (a n)
  "Return the circuit that measures the order of A modulo N on two counting qubits."
  (let ((work (loop for q from 2 below (+ 2 (integer-length n))
                    collect q)))
    `((:x ,(car (last work)))
      (:h 0) (:h 1)
      (:controlled (0) (,(multiplier (power-mod a 2 n) n) ,@work))
      (:controlled (1) (,(multiplier a n) ,@work))
      (:swap 0 1) (:h 1) (:controlled (1) (:sdg 0)) (:h 0))))

(sample-runs (make-register 6 :seed 1) (order-circuit 7 15) '(0 1) 100)

(sample-runs (make-register 6 :seed 1) (order-circuit 11 15) '(0 1) 100)

(defun order-from-measurement (y bits n)
  "Return the largest denominator below N among the convergents of Y/2^BITS."
  (loop for convergent in (convergents (continued-fraction (/ y (expt 2 bits))))
        when (< (denominator convergent) n)
          maximize (denominator convergent)))

(mapcar (lambda (y) (order-from-measurement y 2 15)) '(0 1 2 3))

(defun order-on-register (a n)
  "Return the order of A modulo N, from three runs of its circuit."
  (reduce #'lcm (loop for (bits) in (sample-runs (make-register (+ 2 (integer-length n)))
                                                 (order-circuit a n) '(0 1) 3)
                      collect (order-from-measurement (+ (* 2 (bit bits 0)) (bit bits 1)) 2 n))))

(order-on-register 7 15)

(shor 15 #'order-on-register)
```

### What You Should See

```lisp
* (ql:quickload '("number-theory" "open-blackfire") :silent t)
("number-theory" "open-blackfire")

* (defpackage :shor
    (:use :cl :number-theory :blackfire/register))
#<PACKAGE "SHOR">

* (in-package :shor)
#<PACKAGE "SHOR">

* (defun order-by-counting (a n)
    "Return the order of A modulo N, by counting."
    (loop for r from 1
          for x = (mod a n) then (mod (* x a) n)
          when (= x 1)
            return r))
ORDER-BY-COUNTING

* (defun split-with-order (a r n)
    "Return a factor of N from the order R of A, or NIL if R is no help."
    (when (evenp r)
      (let ((half (power-mod a (/ r 2) n)))
        (unless (= half (1- n))
          (let ((g (gcd (1- half) n)))
            (when (< 1 g n)
              g))))))
SPLIT-WITH-ORDER

* (defun shor (n order)
    "Return a factor of N, using the function ORDER to find orders."
    (loop for a = (+ 2 (random (- n 3)))
          for g = (gcd a n)
          do (if (> g 1)
                 (return g)
                 (let ((factor (split-with-order a (funcall order a n) n)))
                   (when factor
                     (return factor))))))
SHOR

* (order-by-counting 7 15)
4

* (power-mod 7 2 15)
4

* (split-with-order 7 4 15)
3

* (shor 3233 #'order-by-counting)
61

* (time (order-by-counting 2 (* 10007 10009)))
Evaluation took:
  0.068 seconds of real time
  0.068534 seconds of total run time (0.068530 user, 0.000004 system)
  101.47% CPU
  143,964,512 processor cycles
  0 bytes consed

8345004

* (defun multiplier (a n)
    "Return the gate that multiplies a number below N by A, modulo N."
    (let* ((size (expt 2 (integer-length n)))
           (matrix (make-array (list size size) :initial-element 0)))
      (dotimes (y size (make-gate matrix))
        (setf (aref matrix (if (< y n) (mod (* a y) n) y) y) 1))))
MULTIPLIER

* (defun order-circuit (a n)
    "Return the circuit that measures the order of A modulo N on two counting qubits."
    (let ((work (loop for q from 2 below (+ 2 (integer-length n))
                      collect q)))
      `((:x ,(car (last work)))
        (:h 0) (:h 1)
        (:controlled (0) (,(multiplier (power-mod a 2 n) n) ,@work))
        (:controlled (1) (,(multiplier a n) ,@work))
        (:swap 0 1) (:h 1) (:controlled (1) (:sdg 0)) (:h 0))))
ORDER-CIRCUIT

* (sample-runs (make-register 6 :seed 1) (order-circuit 7 15) '(0 1) 100)
((#*00 . 23) (#*01 . 25) (#*10 . 22) (#*11 . 30))

* (sample-runs (make-register 6 :seed 1) (order-circuit 11 15) '(0 1) 100)
((#*00 . 48) (#*10 . 52))

* (defun order-from-measurement (y bits n)
    "Return the largest denominator below N among the convergents of Y/2^BITS."
    (loop for convergent in (convergents (continued-fraction (/ y (expt 2 bits))))
          when (< (denominator convergent) n)
            maximize (denominator convergent)))
ORDER-FROM-MEASUREMENT

* (mapcar (lambda (y) (order-from-measurement y 2 15)) '(0 1 2 3))
(1 4 2 4)

* (defun order-on-register (a n)
    "Return the order of A modulo N, from three runs of its circuit."
    (reduce #'lcm (loop for (bits) in (sample-runs (make-register (+ 2 (integer-length n)))
                                                   (order-circuit a n) '(0 1) 3)
                        collect (order-from-measurement (+ (* 2 (bit bits 0)) (bit bits 1)) 2 n))))
ORDER-ON-REGISTER

* (order-on-register 7 15)
4

* (shor 15 #'order-on-register)
3
```

The powers of 7 modulo 15 go round in a cycle of length 4, and 7 squared leaves 4, a square root of 1 that isn't 1 or 14, so `gcd` finds 3.  Factorizing 15 this way, with seven qubits in an NMR quantum computer at IBM, was the first demonstration of Shor's algorithm, in 2001.  Counting factorizes 3233, the RSA key from Exercise 1.28.14, because its orders are small, but for the product of two primes of five digits, a single order takes millions of steps.

`multiplier` makes multiplication by `a` into a gate, whose matrix takes each number below 15 to its product with `a`.  `order-circuit` is the circuit described above, with the inverse quantum Fourier transform written out for two qubits.  For 7, whose order is 4, the runs land on all four outcomes about equally.  For 11, whose order is 2, they land only on 00 and 10, which are 0 and 2.  Measuring 1 or 3 gives you the order 4, while 2 gives only its divisor 2, so `order-on-register` takes the least common multiple of three runs, as you would with a real quantum computer.  `shor` then factorizes 15 with no counting at all, and simply tries again when all three runs fall short.

A general state of `q` qubits takes 2 to the power of `q` complex amplitudes, and a simulator that stores every one, at 16 bytes each, needs 512 KiB for 15 qubits and 16 GiB for 30, so each qubit you add doubles both the memory and the time.  For 3233, you would need 25 counting qubits and 12 work qubits, 37 in all, or 2 TiB.  A simulator that stores the structure of a state instead, as OPEN-BLACKFIRE does with hyperlattices, goes much further for many circuits, but here the two registers end up entangled in as many terms as the order has, and an order modulo an RSA key can be nearly as large as the key.  That is the hard limit of simulation, and why breaking RSA with Shor's algorithm needs a real quantum computer.

Rigetti's Quantum Virtual Machine, [`qvm`](https://github.com/quil-lang/qvm), and its compiler, [`quilc`](https://github.com/quil-lang/quilc), are another option, also written in Common Lisp.  They run programs in the Quil language, and need LAPACK and a C compiler on your system.  Chapter 3.14 goes through the quantum half of the algorithm qubit by qubit.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-23-choosing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-25-polynomials/">Next &raquo;</a><li>
</ul>
