<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Simulating Hardware</li>
</ol>

## Extra Credit Exercise 1.25.19

# Simulating Hardware

You've built a computer out of Lisp functions, but you cheated a little.  Your `ADD` instruction used Lisp's own `+`.  What does the hardware use?  There's no `+` in there.  There are only *gates*, tiny circuits that take one or two bits, and give one back.

It's enough to have one kind of gate, called NAND, for "not and".  Everything else can be built from it.

### In the REPL

```lisp
(defun nand (a b)
  "The only gate that does any work itself."
  (if (and (= a 1) (= b 1)) 0 1))

(defun invert (a)
  (nand a a))

(defun and-gate (a b)
  (invert (nand a b)))

(defun or-gate (a b)
  (nand (invert a) (invert b)))

(defun xor-gate (a b)
  (and-gate (or-gate a b) (nand a b)))

(defun half-adder (a b)
  "Add two bits.  Return the sum, and the carry."
  (values (xor-gate a b) (and-gate a b)))

(defun full-adder (a b carry)
  "Add two bits and a carry.  Return the sum, and the new carry."
  (multiple-value-bind (sum carry-1) (half-adder a b)
    (multiple-value-bind (sum carry-2) (half-adder sum carry)
      (values sum (or-gate carry-1 carry-2)))))

(defun add-bits (x y)
  "Add two bit-vectors of the same length.  Return the sum, and the carry."
  (let ((result (copy-seq x))
        (carry 0))
    (loop for index from (1- (length x)) downto 0
          do (multiple-value-bind (sum new-carry)
                 (full-adder (bit x index) (bit y index) carry)
               (setf (bit result index) sum
                     carry new-carry)))
    (values result carry)))

(half-adder 1 1)

(full-adder 1 1 1)

(add-bits #*00101010 #*00001101)

(add-bits #*11001000 #*01100100)

(add-bits #*11111011 #*00000011)

(defun to-integer (bits)
  (reduce (lambda (total bit) (+ (* 2 total) bit)) bits))

(defun to-bits (integer)
  (let ((bits (make-array 8 :element-type 'bit)))
    (dotimes (index 8 bits)
      (setf (bit bits index) (ldb (byte 1 (- 7 index)) integer)))))

(loop for x from 0 to 255
      always (loop for y from 0 to 255
                   always (= (to-integer (add-bits (to-bits x) (to-bits y)))
                             (mod (+ x y) 256))))
```

### What You Should See

```lisp
* (defun nand (a b)
    "The only gate that does any work itself."
    (if (and (= a 1) (= b 1)) 0 1))
NAND

* (defun invert (a)
    (nand a a))
INVERT

* (defun and-gate (a b)
    (invert (nand a b)))
AND-GATE

* (defun or-gate (a b)
    (nand (invert a) (invert b)))
OR-GATE

* (defun xor-gate (a b)
    (and-gate (or-gate a b) (nand a b)))
XOR-GATE

* (defun half-adder (a b)
    "Add two bits.  Return the sum, and the carry."
    (values (xor-gate a b) (and-gate a b)))
HALF-ADDER

* (defun full-adder (a b carry)
    "Add two bits and a carry.  Return the sum, and the new carry."
    (multiple-value-bind (sum carry-1) (half-adder a b)
      (multiple-value-bind (sum carry-2) (half-adder sum carry)
        (values sum (or-gate carry-1 carry-2)))))
FULL-ADDER

* (defun add-bits (x y)
    "Add two bit-vectors of the same length.  Return the sum, and the carry."
    (let ((result (copy-seq x))
          (carry 0))
      (loop for index from (1- (length x)) downto 0
            do (multiple-value-bind (sum new-carry)
                   (full-adder (bit x index) (bit y index) carry)
                 (setf (bit result index) sum
                       carry new-carry)))
      (values result carry)))
ADD-BITS

* (half-adder 1 1)
0
1

* (full-adder 1 1 1)
1
1

* (add-bits #*00101010 #*00001101)
#*00110111
0

* (add-bits #*11001000 #*01100100)
#*00101100
1

* (add-bits #*11111011 #*00000011)
#*11111110
0

* (defun to-integer (bits)
    (reduce (lambda (total bit) (+ (* 2 total) bit)) bits))
TO-INTEGER

* (defun to-bits (integer)
    (let ((bits (make-array 8 :element-type 'bit)))
      (dotimes (index 8 bits)
        (setf (bit bits index) (ldb (byte 1 (- 7 index)) integer)))))
TO-BITS

* (loop for x from 0 to 255
        always (loop for y from 0 to 255
                     always (= (to-integer (add-bits (to-bits x) (to-bits y)))
                               (mod (+ x y) 256))))
T
```

One and one are two, which is `10` in binary: a sum of 0, and carry the 1.  That's what a *half adder* does, and it only takes two gates.  A *full adder* takes a carry from the column on its right as well, just as you do on paper.  Put eight of them in a row, each one passing its carry to the next, and you can add two octets.

The first sum is 42 and 13, and it's 55.  The second is 200 and 100, the same sum that wrapped around in Exercise 1.25.16.  There's a carry left over at the end, with nowhere to put it.  The third is -5 and 3, in two's complement, and the circuit gets it right without knowing that there was a negative number in it.

The last form tries all 65,536 pairs of octets, and checks each one against Lisp's own arithmetic.  For something this small, you don't have to pick examples.  Test everything.

If you'd like to go on, try to subtract.  You don't need a new circuit.  Flip every bit of the second number, and start with a carry of 1 in place of 0.  Exercise 1.25.5 will tell you why that works.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-18-assembler/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-20-chaosnet/">Next &raquo;</a><li>
</ul>
