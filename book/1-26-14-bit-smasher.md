<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Bits, Octets and Hexadecimal</li>
</ol>

## Exercise 1.26.14

# Bits, Octets and Hexadecimal

In Chapter 1.25, you wrote functions to convert between integers, octet-vectors, and bit-vectors.  When you include hexadecimal strings, there are four common ways to represent the same number, and twelve possible conversions between them.  The `bit-smasher` library has a function for every one, along with some basic arithmetic on bit-vectors.

The author of this book is also the author of `bit-smasher`, which is included here because it covers all of these conversions in one place.

### In the REPL

```lisp
(ql:quickload "bit-smasher" :silent t)

(bit-smasher:int->bits 1939)

(bit-smasher:int->octets 1939)

(bit-smasher:int->hex 1939)

(bit-smasher:hex->octets "0793")

(bit-smasher:octets->bits (bit-smasher:hex->octets "0793"))

(bit-smasher:bits->int #*0000011110010011)

(mapcar #'bit-smasher:octets<- (list 1939 "0793" #*0000011110010011))

(bit-smasher:bit-sum #*1010 #*0011)

(bit-smasher:lshift #*00001010 2)

(bit-smasher:hex->int "Pinero")
```

### What You Should See

```lisp
* (ql:quickload "bit-smasher" :silent t)
("bit-smasher")

* (bit-smasher:int->bits 1939)
#*0000011110010011

* (bit-smasher:int->octets 1939)
#(7 147)

* (bit-smasher:int->hex 1939)
"0793"

* (bit-smasher:hex->octets "0793")
#(7 147)

* (bit-smasher:octets->bits (bit-smasher:hex->octets "0793"))
#*0000011110010011

* (bit-smasher:bits->int #*0000011110010011)
1939
16

* (mapcar #'bit-smasher:octets<- (list 1939 "0793" #*0000011110010011))
(#(7 147) #(7 147) #(7 147))

* (bit-smasher:bit-sum #*1010 #*0011)
#*00001101

* (bit-smasher:lshift #*00001010 2)
#*00101000

* (bit-smasher:hex->int "Pinero")
;; Error (TYPE-ERROR): The value #\P is not of type (SB-KERNEL:CHARACTER-SET ((48 . 57) (65 . 70) (97 . 102)))
```

Each conversion function is named after the representation you have and the one you want, such as `int->octets` or `hex->bits`.  The ones with the arrow at the end, such as `octets<-`, accept all four representations, so you can use them when you don't know in advance which one you will be given.  `bits->int` also returns a second value, the number of bits in the bit-vector.

The bit-vectors you get back are padded to a whole number of octets, so 1939 is sixteen bits long, even though eleven would be enough.  This matters when you compare them with bit-vectors of your own, because `equal` only considers two bit-vectors to be the same if they also have the same length.

With `bit-sum`, you can add two bit-vectors together as though they were integers, the same operation that you can build out of logic gates in Extra Credit Exercise 1.25.19.  `lshift` moves the bits to the left, as `ash` does for an integer.

The last example signals an error, because `Pinero` isn't a hexadecimal number.  The library is also limited to integers that aren't negative, which you can find out from its README before running into it yourself---a clear description of what a library doesn't do is as useful as a list of what it does.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-13-flexi-streams/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-15-digests/">Next &raquo;</a><li>
</ul>
