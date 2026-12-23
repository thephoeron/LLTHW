<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Looking inside a File</li>
</ol>

## Exercise 1.25.11

# Looking inside a File

When a binary file isn't what you expected, you need to see what's in it, octet by octet.  The tool for that is called a *hex dump*, and programmers have been squinting at them for as long as there have been files.

Why hexadecimal?  Because one hexadecimal digit is exactly four bits, so every octet is exactly two digits, from `00` to `FF`.

### In the File

Add to the end of `octets.lisp`:

```lisp
(defun printable (octet)
  "Return the ASCII character for OCTET, or a dot if it hasn't got one."
  (if (<= 32 octet 126)
      (code-char octet)
      #\.))

(defun hex-dump (octets &optional (stream *standard-output*))
  "Print OCTETS to STREAM, sixteen to a line, in hexadecimal and as text."
  (loop for start from 0 below (length octets) by 16
        for end = (min (length octets) (+ start 16))
        for line = (subseq octets start end)
        do (format stream "~6,'0x  ~47a  ~a~%"
                   start
                   (format nil "~{~2,'0x~^ ~}" (coerce line 'list))
                   (map 'string #'printable line))))
```

### In the REPL

```lisp
(load "octets.lisp")

(octets:hex-dump (octets:string-to-octets "Pete wants the café."))

(octets:hex-dump (octets:join (list (octets:integer-to-octets 1970 4)
                                    (octets:integer-to-octets 1970 4
                                                              :order :little)
                                    (octets:string-to-octets "Hired Girl"))))

(compile-file "octets.lisp" :verbose nil)

(octets:hex-dump (subseq (octets:load-octets "octets.fasl") 0 112))
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (octets:hex-dump (octets:string-to-octets "Pete wants the café."))
000000  50 65 74 65 20 77 61 6E 74 73 20 74 68 65 20 63  Pete wants the c
000010  61 66 C3 A9 2E                                   af...
NIL

* (octets:hex-dump (octets:join (list (octets:integer-to-octets 1970 4)
                                      (octets:integer-to-octets 1970 4
                                                                :order :little)
                                      (octets:string-to-octets "Hired Girl"))))
000000  00 00 07 B2 B2 07 00 00 48 69 72 65 64 20 47 69  ........Hired Gi
000010  72 6C                                            rl
NIL

* (compile-file "octets.lisp" :verbose nil)
#P"/home/you/binary/octets.fasl"
NIL
NIL

* (octets:hex-dump (subseq (octets:load-octets "octets.fasl") 0 112))
000000  23 21 2F 75 73 72 2F 6C 6F 63 61 6C 2F 62 69 6E  #!/usr/local/bin
000010  2F 73 62 63 6C 20 2D 2D 73 63 72 69 70 74 0A 23  /sbcl --script.#
000020  20 46 41 53 4C 0A 20 20 63 6F 6D 70 69 6C 65 64   FASL.  compiled
000030  20 66 72 6F 6D 20 22 6F 63 74 65 74 73 2E 6C 69   from "octets.li
000040  73 70 22 0A 20 20 75 73 69 6E 67 20 53 42 43 4C  sp".  using SBCL
000050  20 76 65 72 73 69 6F 6E 20 32 2E 36 2E 31 31 0A   version 2.6.11.
000060  FF 06 00 00 00 58 38 36 2D 36 34 4E 00 00 00 00  .....X86-64N....
NIL
```

Each line has three parts.  On the left is the position of its first octet, in hexadecimal, so the second line starts at `10`, which is 16.  In the middle are the octets, and on the right is the same thing as text, with a dot for anything that isn't a printable ASCII character.

Practise reading them.  In the first one, find the `é`: it's `C3 A9`, and it shows up as two dots.  In the second, you can see 1970 twice, as `07 B2` with the zeros in front, and as `B2 07` with the zeros behind.

The third is a file that you didn't write.  SBCL made `octets.fasl` when it compiled your code.  Another Lisp's file will look completely different, and have another name, but in this one, you can see right away that somebody has been thoughtful.  The first line lets Unix run the file as a program.  Then come a few words that say what it is, `# FASL`, and which version of SBCL it belongs to.  Many formats start with a few octets like that, so that a program can tell at a glance if it's been handed the wrong kind of file.  It's called a *signature*, or a *magic number*, and you'll put one in your own format in Exercise 1.25.13.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-10-streams/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-12-checksum/">Next &raquo;</a><li>
</ul>
