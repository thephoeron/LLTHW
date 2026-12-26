<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">What Commercial Lisps Do</li>
</ol>

## Extra Credit Exercise 2.26.14

# What Commercial Lisps Do


LispWorks' `deliver`, from Chapter 1.23's last exercise, is the best-known tree-shaker for Common Lisp, and it works on the whole image, LispWorks itself included, which this chapter's shaker doesn't dare.  It takes a *delivery level*, an integer from 0 to 5: level 0 removes little and is the safest, and each level above it removes more, at more risk of removing something the application needs, so LispWorks' own advice is to start at 0 and raise the level once delivery works.  The tree-shaker proper only runs from level 2 upward, unless you ask for it with the keyword `:shake-shake-shake`.

What makes it interesting is that it doesn't walk any code.  Delivery records the links that keep things in an image by default, from packages to their symbols, and from the object system to its classes and methods, and then breaks them all, and collects the garbage.  Whatever the application really uses is still held by the application itself, so it survives, and Delivery puts back the links to the survivors.  The garbage collector has already had to solve the problem of what can be reached from what, so LispWorks lets it answer the question that this chapter answers with `reachable-functions`.  It follows data as easily as code: a function whose name is only found in a quoted list would be missed by our walk, but not by the collector, which keeps the list, and the symbol in it, and the function that the symbol names.  The next exercise tries it out in SBCL.

Like this chapter's shaker, it can't see a function whose name is put together at run time, and it has keyword arguments to say what to keep, which its *Delivery User Guide* lists in full, along with a chapter on troubleshooting the problems shaking causes.

Allegro CL's `generate-application` makes a similar trade, with its own options for what to include.  The open-source implementations leave it to tools like this chapter's, or to the programmer, and their users mostly accept large executables in exchange for a full Lisp in every program, as the chapter's introduction described.

The comparison below is a Lisp list, so it can be searched.

### In the REPL

```lisp
(defparameter *shakers*
  '((this-chapter "the libraries an application loads" "a walk over compiled code from the roots"
     "packages named in :keep")
    (lispworks-deliver "the whole image, LispWorks included" "delivery levels from 0 to 5"
     "keyword arguments listed in its Delivery User Guide"))
  "Two tree-shakers: what each shakes, how far, and how it's told what to keep.")

(defun shaker-feature (shaker feature)
  "Return FEATURE, one of :SHAKES, :HOW or :KEEPS, of the tree-shaker named SHAKER."
  (nth (position feature '(:shakes :how :keeps)) (rest (assoc shaker *shakers*))))

(shaker-feature 'lispworks-deliver :how)

(shaker-feature 'this-chapter :keeps)

(mapcar (lambda (shaker) (shaker-feature (first shaker) :shakes)) *shakers*)
```

### What You Should See

```lisp
* (defparameter *shakers*
    '((this-chapter "the libraries an application loads" "a walk over compiled code from the roots"
       "packages named in :keep")
      (lispworks-deliver "the whole image, LispWorks included" "delivery levels from 0 to 5"
       "keyword arguments listed in its Delivery User Guide"))
    "Two tree-shakers: what each shakes, how far, and how it's told what to keep.")
*SHAKERS*

* (defun shaker-feature (shaker feature)
    "Return FEATURE, one of :SHAKES, :HOW or :KEEPS, of the tree-shaker named SHAKER."
    (nth (position feature '(:shakes :how :keeps)) (rest (assoc shaker *shakers*))))
SHAKER-FEATURE

* (shaker-feature 'lispworks-deliver :how)
"delivery levels from 0 to 5"

* (shaker-feature 'this-chapter :keeps)
"packages named in :keep"

* (mapcar (lambda (shaker) (shaker-feature (first shaker) :shakes)) *shakers*)
("the libraries an application loads" "the whole image, LispWorks included")
```

The two shakers differ most in what they're allowed to touch.  LispWorks can shake its own implementation because its developers know which parts of it an application can need, and can build that knowledge into the delivery levels; a tool written outside an implementation, like this chapter's, can only be sure of the code it can see, and has to leave the rest alone.

If you have LispWorks, try delivering tally at level 0 and at level 5, and compare the sizes with this chapter's executable; the Professional and Enterprise editions can deliver commercially, and the HobbyistDV edition for non-commercial use, as Chapter 1.23 explained.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-13-engine/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-15-collector/">Next &raquo;</a><li>
</ul>
