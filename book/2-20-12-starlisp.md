<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">\*Lisp and STARSIM</li>
</ol>

## Exercise 2.20.12

# \*Lisp and STARSIM


*Lisp was conceived at Thinking Machines in 1985, by Cliff Lasser and Steve Omohundro, as a practical language for the Connection Machine while a more ambitious one, Connection Machine Lisp, was still being designed.  It was Common Lisp with pvars, and its operations were the ones this chapter has built: `!!`, `self-address!!`, the `!!` functions, `*when`, `*set`, the reductions, `scan!!`, `news!!`, `pref!!` and `*pset`, along with many more, for parallel arrays and structures, sorting and ranking, and segmented scans.  A front-end computer, a Symbolics Lisp machine or a Sun workstation, ran the Lisp, and sent the parallel operations to the Connection Machine.

J. P. Massar wrote the *Lisp simulator, STARSIM, at the same time, so that *Lisp programs could be written and debugged on ordinary computers.  Its version F19 is in the CMU AI Repository, under `lang/lisp/impl/starlisp/`, with ports for the Lisps of the time, and version F20, which runs on ANSI Common Lisp, is preserved at the Computer History Museum's Software Preservation Group, and on GitHub, in LdBeth's `star-lisp` repository, adapted to load with ASDF on Clozure CL.  Its Getting Started guide, included with it, is the best introduction to *Lisp, and the source of the examples this chapter checked its simulator against.

This chapter's simulator differs from STARSIM in ways worth knowing before reading *Lisp code.  *Lisp programs boot with `*cold-boot` and define global pvars with `*defvar`; they write constants with `!!` and parallel functions by name, and only some ordinary functions have parallel versions, where `map!!` here lifts any function.  STARSIM lays its grid out by columns, and this simulator by rows.  And STARSIM implements far more: virtual processors, many grid shapes, parallel arrays and structures, and the type declarations the real compiler used to generate fast code.

### In the REPL

```lisp
(load "para.lisp")

(boot 32)

(ppp (scan!! (!! 2) '+!!) :end 20)

(ppp (scan!! (!! 2) '+!! :include-self nil) :end 20)

(defparameter *data* (make-pvar 0))

(*pset :no-collisions (self-address!!) *data* (-!! *processors* (self-address!!) 1))

(ppp *data* :end 10)

(*when (evenp!! (self-address!!))
  (*sum (self-address!!)))
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 32)
32

* (ppp (scan!! (!! 2) '+!!) :end 20)
2 4 6 8 10 12 14 16 18 20 22 24 26 28 30 32 34 36 38 40

* (ppp (scan!! (!! 2) '+!! :include-self nil) :end 20)
0 2 4 6 8 10 12 14 16 18 20 22 24 26 28 30 32 34 36 38

* (defparameter *data* (make-pvar 0))
*DATA*

* (*pset :no-collisions (self-address!!) *data* (-!! *processors* (self-address!!) 1))
NIL

* (ppp *data* :end 10)
31 30 29 28 27 26 25 24 23 22

* (*when (evenp!! (self-address!!))
    (*sum (self-address!!)))
240
```

These are examples from *Lisp's Getting Started guide, written with this simulator's names.  The scans match the guide's, value for value.  The guide's `*pset` example reverses the addresses of an 8,192-processor machine, starting from 8191, and notes that the simulator's will start lower, from one less than its number of processors; here, with 32, it starts from 31.

What the simulator can't show is speed.  The Connection Machine CM-2 had up to 65,536 one-bit processors, grouped with floating-point units, and an application that ran at more than two gigaflops in 1987, which was remarkable for its time; a simulated step is a Lisp loop over every processor, and a modern computer runs it at whatever speed its one core allows.  The ideas carry over to what replaced the Connection Machine: a modern graphics processor runs thousands of threads in lockstep, with masks for the inactive ones, scans and reductions in logarithmic rounds, and the same trouble with branches, so *Lisp is still a good way to learn to think about them.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-11-life/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-13-xappings/">Next &raquo;</a><li>
</ul>
