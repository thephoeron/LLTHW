<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Binary Streams, Revisited</li>
</ol>

## Exercise 1.25.10

# Binary Streams, Revisited

In Exercise 1.2.17, you wrote five octets to a file, one at a time, with `write-byte`.  A stream works in characters, unless you say otherwise.  If you give `open` or `with-open-file` an `:element-type` of `(unsigned-byte 8)`, it works in octets instead, and reads and writes exactly what you tell it to, with no encoding in between.

### In the File

Add to the end of `octets.lisp`:

```lisp
(defun save-octets (octets file)
  "Write OCTETS to FILE, replacing it, and return how many there were."
  (with-open-file (out file :direction :output
                            :if-exists :supersede
                            :element-type 'octet)
    (write-sequence octets out))
  (length octets))

(defun load-octets (file)
  "Return everything in FILE, as a vector of octets."
  (with-open-file (in file :element-type 'octet)
    (let ((octets (make-octets (file-length in))))
      (read-sequence octets in)
      octets)))
```

### In the REPL

```lisp
(load "octets.lisp")

(octets:save-octets (octets:string-to-octets "Pete wants the café.") "pete.bin")

(octets:load-octets "pete.bin")

(with-open-file (in "pete.bin" :element-type 'octets:octet)
  (list (file-length in)
        (read-byte in)
        (read-byte in)
        (file-position in)))

(with-open-file (in "pete.bin" :element-type 'octets:octet)
  (file-position in 11)
  (let ((buffer (octets:make-octets 16)))
    (list (read-sequence buffer in) buffer)))

(with-open-file (in "pete.bin" :element-type 'octets:octet)
  (loop for octet = (read-byte in nil)
        while octet
        count (= octet 101)))

(with-open-file (in "pete.bin" :element-type 'octets:octet)
  (loop (read-byte in)))
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (octets:save-octets (octets:string-to-octets "Pete wants the café.") "pete.bin")
21

* (octets:load-octets "pete.bin")
#(80 101 116 101 32 119 97 110 116 115 32 116 104 101 32 99 97 102 195 169 46)

* (with-open-file (in "pete.bin" :element-type 'octets:octet)
    (list (file-length in)
          (read-byte in)
          (read-byte in)
          (file-position in)))
(21 80 101 2)

* (with-open-file (in "pete.bin" :element-type 'octets:octet)
    (file-position in 11)
    (let ((buffer (octets:make-octets 16)))
      (list (read-sequence buffer in) buffer)))
(10 #(116 104 101 32 99 97 102 195 169 46 0 0 0 0 0 0))

* (with-open-file (in "pete.bin" :element-type 'octets:octet)
    (loop for octet = (read-byte in nil)
          while octet
          count (= octet 101)))
3

* (with-open-file (in "pete.bin" :element-type 'octets:octet)
    (loop (read-byte in)))
;; Error (END-OF-FILE): end of file on #<SB-SYS:FD-STREAM for "file /home/you/binary/pete.bin" {1201781A23}>
```

`read-byte` and `write-byte` move one octet.  `read-sequence` and `write-sequence` move as many as you like at once, and they're much faster, so use them when you can.

`file-length` counts in the stream's own elements.  For a binary stream, that's octets, and it's exactly right, which is why `load-octets` can make a vector of the right size before it starts.  It's one more than the number of characters that you wrote, because of the `é`.

`file-position` tells you where you are, and with a second argument, it takes you somewhere else.  You don't have to read a file from beginning to end.  With a binary file, if you know that what you want is at octet 11, go straight there.

`read-sequence` doesn't promise to fill the vector.  It returns the position of the first element that it *didn't* change.  Here, there were only 10 octets left in the file, and the last six places in the buffer are still zero.  If you forget to look at that number, you'll think that those zeros were in the file.

At the end of the file, `read-byte` signals an `END-OF-FILE` error, just like `read-line`.  Pass it `nil`, as the fifth form does, and you'll get `NIL` instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-09-text/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-11-hex-dump/">Next &raquo;</a><li>
</ul>
