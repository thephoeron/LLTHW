<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">A Program in Vel</li>
</ol>

## Exercise 2.19.16

# A Program in Vel


Hazel Stone keeps records of the family, as lists of a name and an age, flat cat included, and the family wants them sorted by age, and searchable.  In a vector Lisp, the natural algorithms are the ones that index: *selection sort*, which finds the smallest remaining record and swaps it into place, working along the list by position; and *binary search*, which finds a value in a sorted list by looking at the middle element and discarding the half that can't hold it, which needs to reach the middle of a list in one step, exactly what a vector gives.

The program is one `vel` form in a Common Lisp file, so its definitions are checked and compiled together when the file is loaded, and refer to each other freely.  Vel has no `let`, so `swap!` binds its temporary by calling a `lambda`, which is what `let` means anyway.  The ages are this exercise's invention.

Create `stones.lisp`:

```lisp
;;;; stones.lisp --- sorting and searching Hazel's records, in Vel

(vel "(define records
        (list (list 'hazel 92) (list 'roger 46) (list 'meade 18) (list 'edith 44)
              (list 'flat-cat 3) (list 'castor 15) (list 'pollux 15) (list 'lowell 6)))"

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

(load "stones.lisp")

(run-vel "records")

(run-vel "(sort! records age)")

(run-vel "(find-age records 44)")

(run-vel "(find-age records 15)")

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

* (load "stones.lisp")
T

* (run-vel "records")
"((HAZEL 92) (ROGER 46) (MEADE 18) (EDITH 44) (FLAT-CAT 3) (CASTOR 15) (POLLUX 15) (LOWELL 6))"

* (run-vel "(sort! records age)")
"((FLAT-CAT 3) (LOWELL 6) (CASTOR 15) (POLLUX 15) (MEADE 18) (EDITH 44) (ROGER 46) (HAZEL 92))"

* (run-vel "(find-age records 44)")
"(EDITH 44)"

* (run-vel "(find-age records 15)")
"(POLLUX 15)"

* (run-vel "(find-age records 50)")
"()"

* (vel "(map-names records 0)")
;; Error (ERROR): The variable is neither bound nor defined: MAP-NAMES
```

`sort!` sorted the records in place, by age, from the flat cat, three years old, to Hazel; it returned the list it sorted, the same vector as `records`, so the global variable now holds the sorted records.  `find-age` found Edith at 44 in three looks or fewer, found one of the twins at 15, whichever the middle landed on first, and returned the empty list for 50, which no one is.  The last form used a function nobody defined, and was refused when it expanded, before anything ran.

Both algorithms depend on reaching any element in one step: selection sort compares and swaps by index, and binary search jumps to the middle.  On a list of conses, binary search loses its point, since finding the middle means walking half the list; on a vector, it takes about log₂ n looks, three for eight records, twenty for a million.  Selection sort is quadratic in any Lisp, and fine for eight records; for more, Common Lisp's `sort`, on a vector, does better, and a larger Vel would borrow it as a primitive.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-15-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-17-other/">Next &raquo;</a><li>
</ul>
