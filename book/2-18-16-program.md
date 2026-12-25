<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">A Program in Vel</li>
</ol>

## Exercise 2.18.16

# A Program in Vel


Minerva keeps records of the family, as lists of a name and an age, and the household wants them sorted by age, and searchable.  In a vector Lisp, the natural algorithms are the ones that index: *selection sort*, which finds the smallest remaining record and swaps it into place, working along the list by position; and *binary search*, which finds a value in a sorted list by looking at the middle element and discarding the half that can't hold it, which needs to reach the middle of a list in one step, exactly what a vector gives.

The program is one `vel` form in a Common Lisp file, so its definitions are checked and compiled together when the file is loaded, and refer to each other freely.  Vel has no `let`, so `swap!` binds its temporary by calling a `lambda`, which is what `let` means anyway.  The ages are this exercise's invention.

Create `minerva.lisp`:

```lisp
;;;; minerva.lisp --- sorting and searching Minerva's records, in Vel

(vel "(define records
        (list (list 'lazarus 2360) (list 'ira 212) (list 'hamadryad 31) (list 'galahad 104)
              (list 'ishtar 97) (list 'lapis 19) (list 'lorelei 19) (list 'minerva 2)))"

     "(define (age record) (nth 1 record))"

     "(define (swap! list i j)
        ((lambda (old) (begin (set-nth i list (nth j list)) (set-nth j list old) list))
         (nth i list)))"

     "(define (least-index list key i best)
        (if (= i (length list))
            best
            (least-index list key (+ i 1) (if (< (key (nth i list)) (key (nth best list))) i best))))"

     "(define (sort-from! list key i)
        (if (>= i (- (length list) 1))
            list
            (begin (swap! list i (least-index list key (+ i 1) i))
                   (sort-from! list key (+ i 1)))))"

     "(define (sort! list key) (sort-from! list key 0))"

     "(define (search list key target low high)
        (if (> low high)
            ()
            ((lambda (middle)
               (if (= (key (nth middle list)) target)
                   (nth middle list)
                   (if (< (key (nth middle list)) target)
                       (search list key target (+ middle 1) high)
                       (search list key target low (- middle 1)))))
             (floor (+ low high) 2))))"

     "(define (find-age list target) (search list age target 0 (- (length list) 1)))")
```

### In the REPL

```lisp
(load "vel.lisp")

(load "compile.lisp")

(reset-vel)

(load "minerva.lisp")

(run-vel "records")

(run-vel "(sort! records age)")

(run-vel "(find-age records 104)")

(run-vel "(find-age records 19)")

(run-vel "(find-age records 50)")

(vel "(map-names records 0)")
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (load "compile.lisp")
T

* (reset-vel)
24

* (load "minerva.lisp")
T

* (run-vel "records")
"((LAZARUS 2360) (IRA 212) (HAMADRYAD 31) (GALAHAD 104) (ISHTAR 97) (LAPIS 19) (LORELEI 19) (MINERVA 2))"

* (run-vel "(sort! records age)")
"((MINERVA 2) (LAPIS 19) (LORELEI 19) (HAMADRYAD 31) (ISHTAR 97) (GALAHAD 104) (IRA 212) (LAZARUS 2360))"

* (run-vel "(find-age records 104)")
"(GALAHAD 104)"

* (run-vel "(find-age records 19)")
"(LAPIS 19)"

* (run-vel "(find-age records 50)")
"()"

* (vel "(map-names records 0)")
;; Error (ERROR): The variable is neither bound nor defined: MAP-NAMES
```

`sort!` sorted the records in place, by age, from Minerva, two years old as a person, to Lazarus; it returned the list it sorted, the same vector as `records`, so the global variable now holds the sorted records.  `find-age` found Galahad at 104 in three looks or fewer, found one of the twins at 19, whichever the middle landed on first, and returned the empty list for 50, which no one is.  The last form used a function nobody defined, and was refused when it expanded, before anything ran.

Both algorithms depend on reaching any element in one step: selection sort compares and swaps by index, and binary search jumps to the middle.  On a list of conses, binary search loses its point, since finding the middle means walking half the list; on a vector, it takes about log₂ n looks, three for eight records, twenty for a million.  Selection sort is quadratic in any Lisp, and fine for eight records; for more, Common Lisp's `sort`, on a vector, does better, and a larger Vel would borrow it as a primitive.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-15-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-17-other/">Next &raquo;</a><li>
</ul>
