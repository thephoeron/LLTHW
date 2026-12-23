<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Which End Comes First?</li>
</ol>

## Exercise 1.25.8

# Which End Comes First?

An octet only goes up to 255.  To store a bigger number, you have to split it over several octets, and then you have a choice to make.  Which one goes first?

In 1970, written the usual way, the thousands come first, and that's called *big-endian*.  You could as well begin with the smallest part, and that's *little-endian*.  The names come from *Gulliver's Travels*, where two nations go to war over which end of a boiled egg you should open.  Computer people have been nearly as silly about it.

### In the File

Add to the end of `octets.lisp`:

```lisp
(defun integer-to-octets (integer size &key (order :big))
  "Split INTEGER into SIZE octets.  ORDER says which end comes first.
Signal an error if it's negative, or if it won't fit."
  (unless (typep integer `(unsigned-byte ,(* 8 size)))
    (error "~D doesn't fit in ~D octet~:P." integer size))
  (let ((octets (make-octets size)))
    (dotimes (index size octets)
      (setf (aref octets (ecase order
                           (:big (- size index 1))
                           (:little index)))
            (ldb (byte 8 (* 8 index)) integer)))))

(defun octets-to-integer (octets &key (order :big))
  "Put OCTETS back together into an integer.
ORDER says which end comes first."
  (reduce (lambda (total octet) (+ (* 256 total) octet))
          (ecase order
            (:big octets)
            (:little (reverse octets)))
          :initial-value 0))
```

### In the REPL

```lisp
(load "octets.lisp")

(octets:integer-to-octets 1970 2)

(octets:integer-to-octets 1970 2 :order :little)

(octets:integer-to-octets 1970 4)

(octets:integer-to-octets 1970 4 :order :little)

(octets:octets-to-integer (octets:octets 7 178))

(octets:octets-to-integer (octets:octets 178 7) :order :little)

(octets:octets-to-integer (octets:octets 178 7))

(octets:integer-to-octets 70000 2)
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (octets:integer-to-octets 1970 2)
#(7 178)

* (octets:integer-to-octets 1970 2 :order :little)
#(178 7)

* (octets:integer-to-octets 1970 4)
#(0 0 7 178)

* (octets:integer-to-octets 1970 4 :order :little)
#(178 7 0 0)

* (octets:octets-to-integer (octets:octets 7 178))
1970

* (octets:octets-to-integer (octets:octets 178 7) :order :little)
1970

* (octets:octets-to-integer (octets:octets 178 7))
45575

* (octets:integer-to-octets 70000 2)
;; Error (SIMPLE-ERROR): 70000 doesn't fit in 2 octets.
```

1970 is 7 times 256, plus 178.  Big-endian puts the 7 first, and little-endian puts the 178 first.  With four octets, there are two zeros to spare, and those go at the big end, wherever that is.

The Internet's protocols are big-endian, and so are PNG images.  The processor in your computer is almost certainly little-endian, and so are most of the file formats that began on personal computers.  You'll have to deal with both.

Look at what happens when two programs disagree.  Dan writes 1970, and Miles reads 45,575.  There's no error, and no warning.  It's just wrong, and by the time that anybody notices, it may be a long way from where it happened.  So when you design a format, write down the order.  When you read one, look it up.

It's the *octets* that change places, and not the bits inside them.  Every octet still has its own big end on the left.

`integer-to-octets` checks that the number fits, before it does anything else.  You saw in Exercise 1.25.4 that `ldb` won't do that for you.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-07-octet-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-09-text/">Next &raquo;</a><li>
</ul>
