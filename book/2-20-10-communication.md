<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Communication</li>
</ol>

## Exercise 2.20.10

# Communication


Grid communication moves every value the same distance in the same direction.  *Router communication* is general: every processor can send to, or fetch from, any processor at all, by address, all at once, through the machine's *router*, a network connecting every processor to every other.  `pref!!` fetches: each active processor gets the value of a pvar from the processor whose address is in its own value of another pvar.  `*pset` sends: each active processor sends its value of one pvar into another pvar, at the address it names.

Fetching never collides, since any number of processors can read the same value.  Sending can: two processors can send to the same address, and something has to decide what arrives.  *Lisp's `*pset` takes a *combiner* as its first argument for that: `:no-collisions` promises there won't be any, `:overwrite` keeps one of the values, and `:add` or `:max` combine them, so that sending ones to a shared address counts the senders.  The simulator checks the promise of `:no-collisions`, and signals an error if it's broken.

Add to the end of `para.lisp`:

```lisp
(defun pref!! (pvar addresses)
  "Return a pvar in which each active processor holds PVAR's value in the processor whose address is its value of ADDRESSES."
  (incf *steps*)
  (let ((result (make-pvar)))
    (dotimes (i *processors* result)
      (when (active-p i)
        (setf (svref (pvar-values result) i)
              (svref (pvar-values pvar) (svref (pvar-values addresses) i)))))))

(defun *pset (combiner source destination addresses)
  "Send each active processor's value of SOURCE into DESTINATION, at the address that is its value of
ADDRESSES; values sent to the same address are combined by COMBINER: :NO-COLLISIONS (an error if
any collide), :OVERWRITE, :ADD or :MAX.  Return NIL."
  (incf *steps*)
  (let ((arrived (make-hash-table)))
    (dotimes (i *processors*)
      (when (active-p i)
        (let ((to (svref (pvar-values addresses) i))
              (value (svref (pvar-values source) i)))
          (setf (svref (pvar-values destination) to)
                (if (gethash to arrived)
                    (ecase combiner
                      (:no-collisions (error "Two processors sent to processor ~D under :NO-COLLISIONS." to))
                      (:overwrite value)
                      (:add (+ (svref (pvar-values destination) to) value))
                      (:max (max (svref (pvar-values destination) to) value)))
                    value)
                (gethash to arrived) t)))))
  nil)
```

### In the REPL

```lisp
(load "para.lisp")

(boot 8)

(defparameter *address* (self-address!!))

(ppp (pref!! (*!! *address* 10) (-!! 7 *address*)))

(defparameter *flipped* (make-pvar 0))

(*pset :no-collisions *address* *flipped* (-!! 7 *address*))

(ppp *flipped*)

(defparameter *tally* (make-pvar 0))

(*pset :add (!! 1) *tally* (mod!! *address* 3))

(ppp *tally*)

(*pset :no-collisions (!! 1) *tally* (mod!! *address* 3))

(defparameter *loaded* (evenp!! (mod!! (*!! *address* 5) 3)))

(defparameter *packed* (make-pvar '-))

(let ((positions (scan!! (if!! *loaded* 1 0) '+!! :include-self nil)))
  (*when *loaded*
    (*pset :no-collisions *address* *packed* positions)))

(ppp *packed*)
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 8)
8

* (defparameter *address* (self-address!!))
*ADDRESS*

* (ppp (pref!! (*!! *address* 10) (-!! 7 *address*)))
70 60 50 40 30 20 10 0

* (defparameter *flipped* (make-pvar 0))
*FLIPPED*

* (*pset :no-collisions *address* *flipped* (-!! 7 *address*))
NIL

* (ppp *flipped*)
7 6 5 4 3 2 1 0

* (defparameter *tally* (make-pvar 0))
*TALLY*

* (*pset :add (!! 1) *tally* (mod!! *address* 3))
NIL

* (ppp *tally*)
3 3 2 0 0 0 0 0

* (*pset :no-collisions (!! 1) *tally* (mod!! *address* 3))
;; Error (SIMPLE-ERROR): Two processors sent to processor 0 under :NO-COLLISIONS.

* (defparameter *loaded* (evenp!! (mod!! (*!! *address* 5) 3)))
*LOADED*

* (defparameter *packed* (make-pvar '-))
*PACKED*

* (let ((positions (scan!! (if!! *loaded* 1 0) '+!! :include-self nil)))
    (*when *loaded*
      (*pset :no-collisions *address* *packed* positions)))
NIL

* (ppp *packed*)
0 1 3 4 6 7 - -
```

Fetching from the mirror-image address reversed the pvar, and so did sending to it, as in *Lisp's guide.  Sending a one from every processor to its address modulo 3, with `:add`, counted how many processors have each remainder: three, three and two, arriving at processors 0, 1 and 2, with the others untouched.  The same send with `:no-collisions` broke its promise, and the simulator said so.

The last example finishes the packing of Exercise 2.20.8.  The scan gave each loaded processor its position in the packed result, and each loaded processor sent its address there, with no collisions, since the positions are distinct: the loaded processors' addresses, packed into the first places, in one scan and one send.  The scan ran before `*when` narrowed the context, with every processor active, since `if!!` inside the narrower context would have left the unloaded processors' values `nil`, which `+` can't add; the send ran inside it, so only loaded processors sent.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-09-neighbours/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-11-life/">Next &raquo;</a><li>
</ul>
