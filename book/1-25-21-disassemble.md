<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">What Your Computer Runs</li>
</ol>

## Extra Credit Exercise 1.25.21

# What Your Computer Runs

Everything in this chapter has been leading here.  Your own functions are octets, too.  When SBCL compiles a function, it writes instructions for your processor, and `disassemble` will show them to you.

This is the one exercise in the chapter where your results may look nothing like mine.  They depend on your Lisp, on its version, and on the kind of processor that you have.

### In the REPL

```lisp
(defun low-bits (number)
  (logand number 15))

(disassemble 'low-bits)

(defun fast-low-bits (octet)
  (declare (type (unsigned-byte 8) octet)
           (optimize (speed 3) (safety 0)))
  (logand octet 15))

(disassemble 'fast-low-bits)

(low-bits 200)

(fast-low-bits 200)
```

### What You Should See

```lisp
* (defun low-bits (number)
    (logand number 15))
LOW-BITS

* (disassemble 'low-bits)
; disassembly for LOW-BITS
; Size: 47 bytes. Origin: #xB800DCAE0F                        ; LOW-BITS
; 0F:       498B4510         MOV RAX, [R13+16]                ; thread.binding-stack-pointer
; 13:       488945F8         MOV [RBP-8], RAX
; 17:       488BFA           MOV RDI, RDX
; 1A:       48D1FF           SAR RDI, 1
; 1D:       7311             JAE L0
; 1F:       488D42F1         LEA RAX, [RDX-15]
; 23:       A80F             TEST AL, 15
; 25:       7514             JNE L1
; 27:       803811           CMP BYTE PTR [RAX], 17
; 2A:       750F             JNE L1
; 2C:       488B7AF9         MOV RDI, [RDX-7]
; 30: L0:   4883E70F         AND RDI, 15
; 34:       D1E7             SHL EDI, 1
; 36:       C9               LEAVE
; 37:       F8               CLC
; 38:       C3               RET
; 39:       CC0F             INT3 15                          ; Invalid argument count trap
; 3B: L1:   CC6A             INT3 106                         ; OBJECT-NOT-INTEGER-ERROR
; 3D:       08               BYTE #X08                        ; RDX(d)
NIL

* (defun fast-low-bits (octet)
    (declare (type (unsigned-byte 8) octet)
             (optimize (speed 3) (safety 0)))
    (logand octet 15))
FAST-LOW-BITS

* (disassemble 'fast-low-bits)
; disassembly for FAST-LOW-BITS
; Size: 6 bytes. Origin: #xB800DA1A06                         ; FAST-LOW-BITS
; 6:       83E71E           AND EDI, 30
; 9:       C9               LEAVE
; A:       F8               CLC
; B:       C3               RET
NIL

* (low-bits 200)
8

* (fast-low-bits 200)
8
```

On the left are the octets, in hexadecimal, and beside them are the instructions that they stand for.  It's the same kind of table that you wrote by hand in Exercise 1.25.17.

`low-bits` doesn't know what it's going to be given, so most of its 47 octets are there to find out.  Is it a small integer?  Is it one of the big ones, which are stored differently?  If it's neither, it has to signal an error.  The work itself is one instruction, `AND`.

In `fast-low-bits`, you promised that the argument would be an octet, and told the compiler not to check.  Now there are 6 octets, and the `AND` is nearly all that's left.  `83 E7 1E` is the whole instruction, and the last octet is the number.  But that's 30, and you wrote 15!  SBCL stores a small integer shifted to the left by one place, so that it can use the lowest bit to say "this is an integer", and 15 shifted by one is 30.  You wouldn't have known that before this chapter.

Don't write all of your functions like the second one.  With `(safety 0)`, a promise that isn't kept won't give you an error.  It'll give you a wrong answer, or something worse.  Nearly always, 47 octets are a small price for knowing.  Chapter 2.24 is all about when to pay it, and when not to.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-20-chaosnet/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-00-essential-libraries/">Next &raquo;</a><li>
</ul>
