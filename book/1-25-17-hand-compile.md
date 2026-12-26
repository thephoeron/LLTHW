<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Hand Compilation</li>
</ol>

## Exercise 1.25.17

# Hand Compilation

The first programmers didn't have compilers.  They wrote their programs on paper, looked up the number for each instruction in a table, and put the numbers in by hand.  Do it once.  It'll take you ten minutes, and you'll be grateful to compilers for the rest of your life.

Here's a program that counts down from 5.  On the left are the addresses, and on the right is what you'd write if you had to do it by hand:

| Address | Instruction | Octets |
|---|---|---|
| 0 | `SET` register 0 to 5 | `1 0 5` |
| 3 | `SET` register 1 to 1 | `1 1 1` |
| 6 | `PRINT` register 0 | `9 0 0` |
| 9 | `SUB` register 1 from register 0 | `4 0 1` |
| 12 | `JUMPZ`: if register 0 is zero, go to 18 | `8 0 18` |
| 15 | `JUMP` to 6 | `7 0 6` |
| 18 | `HALT` | `0 0 0` |

### In the REPL

```lisp
(load "octets.lisp")

(load "computer.lisp")

(defparameter *countdown*
  (octets:octets 1 0 5  1 1 1  9 0 0  4 0 1  8 0 18  7 0 6  0 0 0))

(computer:run *countdown*)

(octets:save-octets *countdown* "countdown.prg")

(computer:run (octets:load-octets "countdown.prg"))

(defparameter *meow*
  (octets:join
   (list (octets:octets 1 0 24  1 1 1  5 2 0  8 2 21
                        10 2 0  3 0 1  7 0 6  0 0 0)
         (octets:string-to-octets "Meow!"))))

(computer:run *meow*)

(octets:hex-dump *meow*)

(computer:run (octets:join (list (octets:octets 2 2 2) *countdown*)) :limit 30)
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (load "computer.lisp")
T

* (defparameter *countdown*
    (octets:octets 1 0 5  1 1 1  9 0 0  4 0 1  8 0 18  7 0 6  0 0 0))
*COUNTDOWN*

* (computer:run *countdown*)
5
4
3
2
1
21

* (octets:save-octets *countdown* "countdown.prg")
21

* (computer:run (octets:load-octets "countdown.prg"))
5
4
3
2
1
21

* (defparameter *meow*
    (octets:join
     (list (octets:octets 1 0 24  1 1 1  5 2 0  8 2 21
                          10 2 0  3 0 1  7 0 6  0 0 0)
           (octets:string-to-octets "Meow!"))))
*MEOW*

* (computer:run *meow*)
Meow!
29

* (octets:hex-dump *meow*)
000000  01 00 18 01 01 01 05 02 00 08 02 15 0A 02 00 03  ................
000010  00 01 07 00 06 00 00 00 4D 65 6F 77 21           ........Meow!
NIL

* (computer:run (octets:join (list (octets:octets 2 2 2) *countdown*)) :limit 30)
5
4
3
2
1
0
;; Error (SIMPLE-ERROR): Still running after 30 steps.
```

`countdown.prg` is a program, in a file, that you can run.  It's 21 octets long.

Work through `*meow*` on paper before you read on.  Register 0 starts at address 24, which is where the text begins, just after the `HALT`.  Each time around, the program loads the octet at that address into register 2, writes it as a character, and adds 1 to the address.  When it finds a zero, it stops.  Where does the zero come from?  There's nothing after the text but empty memory.

The last form is the counterexample, and it's the reason that nobody works like this any more.  It adds one instruction at the beginning, one that doesn't do anything at all: it copies register 2 to itself.  But now everything else has moved up by three octets, and all of the jumps still go to the old addresses.  The jump back to 6 does no harm, by pure luck.  The jump to 18 does.  That used to be the `HALT`, and now it's the instruction before it.  So the program looks as if it's working, right down to 1, and then it sails past zero, and never stops.  Without the limit, the next number would have been 255.

To fix it, you'd have to find every address in the program, and add 3 to it.  Then you'd have to do it again, the next time that you had an idea.  That's a job for a computer, and in the next exercise, you can give it to one.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-16-computer/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-18-assembler/">Next &raquo;</a><li>
</ul>
