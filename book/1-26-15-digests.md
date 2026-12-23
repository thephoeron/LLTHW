<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Digests</li>
</ol>

## Exercise 1.26.15

# Digests

In *Life-Line*, Dr. Pinero writes down each of his predictions and seals it in an envelope, so that he can't be accused of changing it afterwards.  You can do the same for a file with a *cryptographic digest*.

Like the CRC-32 you calculated in Exercise 1.25.12, a digest is a number of a fixed size, calculated from any amount of data.  A CRC is only meant to detect accidental changes, however, while a cryptographic digest is designed so that it isn't feasible to find two pieces of data with the same digest, even on purpose.  One of the most widely used is *SHA-256*, which you can find in the `ironclad` library along with many others.

### In the REPL

```lisp
(ql:quickload '("babel" "bit-smasher" "ironclad") :silent t)

(defun digest (text)
  "Return the SHA-256 digest of TEXT, in hexadecimal."
  (ironclad:byte-array-to-hex-string
   (ironclad:digest-sequence :sha256 (babel:string-to-octets text))))

(digest "abc")

(digest "Mr. Baird will die in 1939.")

(digest "Mr. Baird will die in 1938.")

(defun bits-that-differ (digest-1 digest-2)
  "Count the bits that are different between two hexadecimal digests."
  (count 1 (bit-xor (bit-smasher:hex->bits digest-1)
                    (bit-smasher:hex->bits digest-2))))

(bits-that-differ (digest "Mr. Baird will die in 1939.")
                  (digest "Mr. Baird will die in 1938."))

(length (digest ""))

(length (digest (make-string 100000 :initial-element #\z)))

(with-open-file (out "prediction.txt" :direction :output
                                      :if-exists :supersede)
  (write-string "Mr. Baird will die in 1939." out))

(string= (digest "Mr. Baird will die in 1939.")
         (ironclad:byte-array-to-hex-string
          (ironclad:digest-file :sha256 "prediction.txt")))
```

### What You Should See

```lisp
* (ql:quickload '("babel" "bit-smasher" "ironclad") :silent t)
("babel" "bit-smasher" "ironclad")

* (defun digest (text)
    "Return the SHA-256 digest of TEXT, in hexadecimal."
    (ironclad:byte-array-to-hex-string
     (ironclad:digest-sequence :sha256 (babel:string-to-octets text))))
DIGEST

* (digest "abc")
"ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"

* (digest "Mr. Baird will die in 1939.")
"6b6800448a9b22082316e35ca539ee6c75eed3885de0a1774d588589c80c5a50"

* (digest "Mr. Baird will die in 1938.")
"c0e6001ba0237e8a353b52ca4548751d7e3be4e067c68c0625d0b9857d877306"

* (defun bits-that-differ (digest-1 digest-2)
    "Count the bits that are different between two hexadecimal digests."
    (count 1 (bit-xor (bit-smasher:hex->bits digest-1)
                      (bit-smasher:hex->bits digest-2))))
BITS-THAT-DIFFER

* (bits-that-differ (digest "Mr. Baird will die in 1939.")
                    (digest "Mr. Baird will die in 1938."))
117

* (length (digest ""))
64

* (length (digest (make-string 100000 :initial-element #\z)))
64

* (with-open-file (out "prediction.txt" :direction :output
                                        :if-exists :supersede)
    (write-string "Mr. Baird will die in 1939." out))
"Mr. Baird will die in 1939."

* (string= (digest "Mr. Baird will die in 1939.")
           (ironclad:byte-array-to-hex-string
            (ironclad:digest-file :sha256 "prediction.txt")))
T
```

The digest of `"abc"` is one of the published test values for SHA-256, so when you get the same result as above, you know that your copy of the library is working correctly.

No matter how much data you start with, the digest is always 256 bits long, or 64 hexadecimal digits.  When you change a single digit in the prediction, nearly half of those bits change with it, in no recognizable pattern, which leaves nothing in the two digests to suggest that the sentences were almost the same.

To seal a prediction of your own, you can write it in a file, and publish the digest without the file itself.  Once you reveal the file, anyone can calculate its digest again, and confirm that it's the same one you published.  The same technique is used to verify downloads, and we will be using it to detect changes to a folder full of files in Exercise 1.26.18.

A digest doesn't necessarily keep its data secret, however.  When there are only a few possibilities, such as the same sentence with a hundred different years in it, you can calculate the digest of each one, and see which of them matches.  This is also why a plain digest isn't enough to protect a password, as we will see in the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-14-bit-smasher/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-16-passwords/">Next &raquo;</a><li>
</ul>
