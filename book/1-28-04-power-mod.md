<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Modular Exponentiation</li>
</ol>

## Exercise 1.28.4

# Modular Exponentiation

Almost every method in the rest of this chapter raises a number to a large power in a modulus, and the version of `power-mod` from Exercise 1.27.8 multiplies once for every step of the exponent.  An exponent of a million takes a million multiplications, and an exponent of a hundred digits would take longer than the age of the universe.

You can do far better by squaring.  Multiplying a number by itself gives you its second power, squaring that gives you the fourth, then the eighth, and so on, so that after thirty squarings, you have the power of about a billion.  Any exponent can be written as a sum of powers of 2, which are the bits of its binary representation, so all that remains is to multiply together the squares that correspond to the bits that are set.  Since you take `mod` after every step, the numbers never grow larger than the square of the modulus, however large the exponent is.

### In the File

Replace `power-mod` in `modular.lisp` with:

```lisp
(defun power-mod (base exponent modulus)
  "Return BASE raised to the power of EXPONENT, modulo MODULUS."
  (loop with result = (mod 1 modulus)
        with square = (mod base modulus)
        while (plusp exponent)
        do (when (oddp exponent)
             (setf result (mod (* result square) modulus)))
           (setf square (mod (* square square) modulus)
                 exponent (ash exponent -1))
        finally (return result)))
```

Replace `power-mod-agrees` in `tests.lisp` with:

```lisp
(5am:test power-mod-agrees
  "POWER-MOD agrees with EXPT and MOD"
  (5am:for-all ((base (5am:gen-integer :min 0 :max (expt 10 20)))
                (exponent (5am:gen-integer :min 0 :max 2000))
                (modulus (5am:gen-integer :min 1 :max (expt 10 20))))
    (5am:is (= (mod (expt base exponent) modulus)
               (power-mod base exponent modulus)))))
```

### In the REPL

```lisp
(ql:quickload "number-theory/tests" :silent t)

(asdf:test-system "number-theory")

(in-package :number-theory)

(power-mod 3 13 100)

(write-to-string 13 :base 2)

(mod (* 3 (expt 3 4) (expt 3 8)) 100)

(integer-length (expt 10 100))

(time (power-mod 3 (expt 10 100) 1000000007))

(power-mod 2 1000000006 1000000007)
```

### What You Should See

```lisp
* (ql:quickload "number-theory/tests" :silent t)
("number-theory/tests")

* (asdf:test-system "number-theory")

Running test suite ALL
 Running test PRIMEP-AGREES .....................................................................................................
 Running test PRIMES-BELOW-AGREES .....................................................................................................
 Running test FACTORS-MULTIPLY-BACK .............................................................................................................................................................................................................................................................................................................
 Running test EUCLID-AGREES .....................................................................................................
 Running test POWER-MOD-AGREES .....................................................................................................
 Running test TABLE-AGREES .....................................................................................................
 Running test SMALL-FACTORS-MULTIPLY-BACK .........................................................................................................................................................................................................
 Did 7 checks.
    Pass: 7 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (power-mod 3 13 100)
23

* (write-to-string 13 :base 2)
"1101"

* (mod (* 3 (expt 3 4) (expt 3 8)) 100)
23

* (integer-length (expt 10 100))
333

* (time (power-mod 3 (expt 10 100) 1000000007))
Evaluation took:
  0.000 seconds of real time
  0.000013 seconds of total run time (0.000011 user, 0.000002 system)
  100.00% CPU
  26,138 processor cycles
  32,768 bytes consed

9102203

* (power-mod 2 1000000006 1000000007)
1
```

The exponent is 13, which is 1101 in binary, so the loop goes through the bits from right to left.  The first bit is set, so the result is multiplied by 3, the next is not, so the square of 3 is skipped, and the last two bits pick up the fourth and eighth powers, for a total of 1 + 4 + 8.  At each step, `ash` with -1 shifts the exponent one bit to the right, dropping the bit that was just used, and the loop ends when no bits are left.

An exponent of 10^100 has 333 bits, so it takes 333 squarings, along with one multiplication for each bit that is set, and the whole calculation is finished in a fraction of a millisecond.  This is known as *exponentiation by squaring*, and it's how every cryptography library raises numbers to large powers.

The new test uses much larger numbers than before, since the old version would have been far too slow for them, while `expt` and `mod` are still simple enough to trust as the reference.

The last result is no coincidence, because 1000000007 is prime, and 2 raised to the power of one less than a prime always leaves a remainder of 1.  The next exercise shows you why, and what you can do with it.
<ul class="pager">
  <li class="previous"><a href="/book/1-28-03-lookup-tables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-05-fermat/">Next &raquo;</a><li>
</ul>
