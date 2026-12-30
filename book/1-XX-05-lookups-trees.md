<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-05):</strong> Chapter 1.5 has been split into one file per exercise, starting at <code>1-05-00-lookups-trees.md</code>.  This single-file version is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: Look-up Lists and Trees</li>
</ol>

## Chapter 1.5 --- Extra Credit

# Look-up Lists and Trees

> "Take sides! Always take sides! You will sometimes be wrong&mdash;but the man who refuses to take sides must <em>always</em> be wrong."
> <footer>Robert A. Heinlein, <em>Double Star</em></footer>

In addition to the typical lists you saw throughout the exercises of the previous chapter, Lisp also has a couple special types of look-up lists that have more structure than just position.  They are called Association Lists and Property Lists, or `alists` and `plists` for short.  They are typically used for data and not code, because they both consist of key--value pairs; but this is Lisp, after all, so there are packages where these special data lists are repurposed as code, and later on you'll see how to do similar things yourself if you ever need or want to.

If you have never come across the concept of key--value pair data structures before, they are straightforward to use and understand---all they do is assign a value you specify to a keyword, so that you can add them to a list and get the value back later by name instead of having to remember where in the list you put the value.  They are the basis for all structured data, including types such as Hash Tables, Structs, Classes, Database Tables, and more, all of which we'll be covering in this book.

This chapter will contain exercises on:

* Examples of ALISTS and PLISTS
* Creating PLISTS
* Adding items to PLISTS
* Changing values in PLISTS
* Removing items from PLISTS
* Creating ALISTS
* Adding items to ALISTS
* Removing items from ALISTS
* Practical size-constraints for ALISTS and PLISTS, alternate data types to look out for.
* Trees
* Binary Trees
* Trees as Code
* Graphs
* Acyclic Graphs
* Tries

## Exercise 1.5.1

**Lookups: ALISTs and PLISTs**

Suppose you want to keep a few facts about someone: their name, their city, and their favourite language.  You could put them in an ordinary list and remember that the name comes first, the city second, and so on---but as soon as the list grows, or someone else reads your code, remembering positions becomes a burden.  It is much easier to give each value a *key*, and look it up by key.

Common Lisp gives you two simple ways to do this with lists.  An *association list*, or *alist*, keeps each key and its value together in one cons-cell, with the key in the car and the value in the cdr, and strings those cells together in a list.  A *property list*, or *plist*, simply alternates keys and values in one list.  Here is the same record written both ways.

### In the REPL

```lisp
(defparameter *alist* '((name . "Colin") (city . "Toronto") (language . "Lisp")))

(defparameter *plist* '(:name "Colin" :city "Toronto" :language "Lisp"))

(assoc 'city *alist*)

(cdr (assoc 'city *alist*))

(getf *plist* :city)

(fourth *plist*)

(assoc 'country *alist*)

(getf *plist* :country)
```

### What You Should See

```lisp
* (defparameter *alist* '((name . "Colin") (city . "Toronto") (language . "Lisp")))
*ALIST*

* (defparameter *plist* '(:name "Colin" :city "Toronto" :language "Lisp"))
*PLIST*

* (assoc 'city *alist*)
(CITY . "Toronto")

* (cdr (assoc 'city *alist*))
"Toronto"

* (getf *plist* :city)
"Toronto"

* (fourth *plist*)
"Toronto"

* (assoc 'country *alist*)
NIL

* (getf *plist* :country)
NIL
```

In `*alist*`, each element is a dotted pair, like `(city . "Toronto")`, which you met in Exercise 1.4.3.  `assoc` finds the pair whose car is the key you asked for, and the `cdr` of that pair is the value.  In `*plist*`, the keys are keywords and each one is followed by its value; `getf` finds the key and returns the value right after it.

`(fourth *plist*)` also returns `"Toronto"`, but only because you happen to know that the city is the fourth element.  Add another key to the front of the list and that code silently returns the wrong thing; `getf` would keep working.

When a key isn't there at all, both `assoc` and `getf` return `NIL`.  Over the next few exercises, you'll see how to tell a missing key apart from a key whose value really is `nil`, and how to add, change, and remove entries in both kinds of list.

## Exercise 1.5.2

**PLISTs**

Plists are the simpler of the two: keys and values, one after the other, with no nesting at all.  The keys are usually keywords, like `:name` and `:city`, since keywords always evaluate to themselves and are easy to read.  `getf` looks a key up in a plist and returns the value that follows it.

`getf` also takes an optional third argument: a default value, returned when the key isn't in the list.

### In the REPL

```lisp
(defparameter *colin* (list :name "Colin" :city "Toronto"))

(getf *colin* :name)

(getf *colin* :country)

(getf *colin* :country "Canada")

(defparameter *settings* (list :verbose nil :colour "teal"))

(getf *settings* :verbose)

(getf *settings* :verbose :missing)

(getf *settings* :debug :missing)

(getf (list :name "Colin" :city) :city)
```

### What You Should See

```lisp
* (defparameter *colin* (list :name "Colin" :city "Toronto"))
*COLIN*

* (getf *colin* :name)
"Colin"

* (getf *colin* :country)
NIL

* (getf *colin* :country "Canada")
"Canada"

* (defparameter *settings* (list :verbose nil :colour "teal"))
*SETTINGS*

* (getf *settings* :verbose)
NIL

* (getf *settings* :verbose :missing)
NIL

* (getf *settings* :debug :missing)
:MISSING

* (getf (list :name "Colin" :city) :city)
;; Error (SIMPLE-TYPE-ERROR): malformed property list: (:NAME "Colin" :CITY).
```

`getf` finds `:name` and returns `"Colin"`.  There is no `:country` in the list, so it returns `NIL`---or the default you supply, `"Canada"`.

The next three forms show why the default is more useful than it might look.  In `*settings*`, the value of `:verbose` really is `nil`, so `(getf *settings* :verbose)` returns `NIL`---but so would asking for a key that isn't there at all.  Passing a default that can't be a real value, like `:missing`, tells the two cases apart: `:verbose` is present with the value `NIL`, while `:debug` is absent.

The last form is a counterexample.  Every key in a plist needs a value after it, so the length of a plist is always even; `(:name "Colin" :city)` is *malformed*, and SBCL's `getf` signals an error when it reaches the key with nothing after it.  The Standard leaves the consequences of a malformed plist undefined, so never rely on that error to catch your mistakes.

## Exercise 1.5.3

**More PLISTs**

To change the value of a key in a plist, or to add a new key, use `setf` with `getf` as the place, just as you used `push` on places in Exercise 1.4.12.  If the key is already in the list, its value is replaced; if it isn't, the key and value are added.

`getf` compares keys with `eq`, which treats two objects as the same only if they are the very same object.  That works well for keywords and other symbols, but not for everything.

### In the REPL

```lisp
(defparameter *colin* (list :name "Colin" :city "Toronto"))

(setf (getf *colin* :language) "Common Lisp")

*colin*

(setf (getf *colin* :city) "Toronto, Ontario")

*colin*

(getf (list 'name "Colin") 'name)

(getf (list "name" "Colin") "name")
```

### What You Should See

```lisp
* (defparameter *colin* (list :name "Colin" :city "Toronto"))
*COLIN*

* (setf (getf *colin* :language) "Common Lisp")
"Common Lisp"

* *colin*
(:LANGUAGE "Common Lisp" :NAME "Colin" :CITY "Toronto")

* (setf (getf *colin* :city) "Toronto, Ontario")
"Toronto, Ontario"

* *colin*
(:LANGUAGE "Common Lisp" :NAME "Colin" :CITY "Toronto, Ontario")

* (getf (list 'name "Colin") 'name)
"Colin"

* (getf (list "name" "Colin") "name")
NIL
```

`(setf (getf *colin* :language) "Common Lisp")` adds a new key, and when you look at `*colin*` again, you can see that the new key and value went on the *front* of the list.  Setting `:city` changes its value in place, without moving it.  The order of keys in a plist doesn't matter to `getf`, so you shouldn't rely on it either.

Plain symbols work as keys too, as `(getf (list 'name "Colin") 'name)` shows.  But strings don't: two strings typed separately are different objects, so `eq` says they don't match and `getf` returns `NIL`.  Unlike `member` in Exercise 1.4.14, `getf` doesn't take a `:test` argument, so when your keys are strings, use an alist instead.

## Exercise 1.5.4

**Even More PLISTs**

To remove a key and its value from a plist, use `remf`, which returns true if it found the key and false if it didn't.

Plists are also where the name "property list" comes from.  Every symbol in Common Lisp has a property list of its own, which you can read with `get` and change with `setf` and `get`.  This is one of the oldest features in Lisp, from long before Common Lisp had hash tables or objects.

### In the REPL

```lisp
(defparameter *colin* (list :name "Colin" :city "Toronto" :language "Lisp"))

(remf *colin* :city)

*colin*

(remf *colin* :country)

(setf (get 'colin 'language) "Lisp")

(get 'colin 'language)

(get 'colin 'city)

(symbol-plist 'colin)

(remprop 'colin 'language)

(get 'colin 'language)
```

### What You Should See

```lisp
* (defparameter *colin* (list :name "Colin" :city "Toronto" :language "Lisp"))
*COLIN*

* (remf *colin* :city)
T

* *colin*
(:NAME "Colin" :LANGUAGE "Lisp")

* (remf *colin* :country)
NIL

* (setf (get 'colin 'language) "Lisp")
"Lisp"

* (get 'colin 'language)
"Lisp"

* (get 'colin 'city)
NIL

* (symbol-plist 'colin)
(LANGUAGE "Lisp")

* (remprop 'colin 'language)
(LANGUAGE "Lisp")

* (get 'colin 'language)
NIL
```

`remf` finds `:city` and removes it along with its value, and returns `T`.  There's no `:country` to remove, so the second `remf` returns `NIL` and leaves the list alone.  Like `setf` with `getf`, `remf` changes the list stored in the place you give it.

The rest of the exercise attaches a property to the symbol `colin` itself, rather than to a list in a variable.  `get` reads it back, and returns `NIL` for a property the symbol doesn't have.  `symbol-plist` shows you the symbol's whole property list---it's an ordinary plist, keyed by symbols.  `remprop` removes a property and returns true if the property was there.  The Standard only promises a true value; SBCL returns the part of the property list it removed.

Symbol property lists are rarely used in new code, because they are global: any part of a program can change them.  But you will still come across them in older Lisp code, and now you'll know what they are.

## Exercise 1.5.5

**ALISTs**

Each entry in an alist is a single cons-cell: its car holds a key and its cdr holds the value.  `assoc` searches an alist for a key and returns the whole cons-cell it finds---not just the value.

To add a new entry to the front of an alist, you can use `acons`, which takes a key, a value, and an alist.  To build an alist from a list of keys and a list of values, use `pairlis`.

### In the REPL

```lisp
(defparameter *capitals* (list (cons 'canada "Ottawa") (cons 'france "Paris")))

(assoc 'france *capitals*)

(cdr (assoc 'france *capitals*))

(assoc 'japan *capitals*)

(cdr (assoc 'japan *capitals*))

(acons 'japan "Tokyo" *capitals*)

*capitals*

(pairlis '(a b c) '(1 2 3))

(assoc 'canada '((canada "Ottawa" "Toronto" "Montreal")))
```

### What You Should See

```lisp
* (defparameter *capitals* (list (cons 'canada "Ottawa") (cons 'france "Paris")))
*CAPITALS*

* (assoc 'france *capitals*)
(FRANCE . "Paris")

* (cdr (assoc 'france *capitals*))
"Paris"

* (assoc 'japan *capitals*)
NIL

* (cdr (assoc 'japan *capitals*))
NIL

* (acons 'japan "Tokyo" *capitals*)
((JAPAN . "Tokyo") (CANADA . "Ottawa") (FRANCE . "Paris"))

* *capitals*
((CANADA . "Ottawa") (FRANCE . "Paris"))

* (pairlis '(a b c) '(1 2 3))
((C . 3) (B . 2) (A . 1))

* (assoc 'canada '((canada "Ottawa" "Toronto" "Montreal")))
(CANADA "Ottawa" "Toronto" "Montreal")
```

`(assoc 'france *capitals*)` returns the whole pair, `(FRANCE . "Paris")`, and its `cdr` is the value.  Returning the pair is more useful than it might seem: if `assoc` returns `NIL`, you know the key isn't there, whereas a pair whose cdr is `NIL` tells you the key is present with an empty value.  Taking the `cdr` of `NIL` just gives you `NIL` again, so `(cdr (assoc 'japan *capitals*))` doesn't fail; but it doesn't tell you whether Japan was missing, either.

`acons` returns a new alist with `(JAPAN . "Tokyo")` on the front, but `*capitals*` itself hasn't changed---just like `cons` in Exercise 1.4.10.

`pairlis` pairs up keys and values from two lists.  SBCL happened to put them in reverse order, but the Standard allows the new pairs to appear in either forward or backward order, so don't depend on either.

Finally, the value in an alist doesn't have to be an atom.  In the last form, the cdr of the entry for Canada is a whole list of cities, so the entry prints as a proper list instead of a dotted pair.

## Exercise 1.5.6

**More ALISTs**

`assoc` compares keys with `eql` by default, so, like `member` in Exercise 1.4.14, it won't find a string key unless you pass `:test #'equal`.  `rassoc` works the other way round, searching for a pair by its *value* instead of its key.

Because `assoc` returns the *first* matching pair, an alist has a useful property: pushing a new pair for an existing key onto the front of the list *shadows* the old one, without removing it.

### In the REPL

```lisp
(defparameter *phone-book* (list (cons "Colin" "555-0199") (cons "Ada" "555-0100")))

(assoc "Ada" *phone-book*)

(assoc "Ada" *phone-book* :test #'equal)

(rassoc "555-0199" *phone-book* :test #'equal)

(defparameter *config* (list (cons :colour "teal") (cons :size 12)))

(push (cons :colour "orange") *config*)

(cdr (assoc :colour *config*))

(cdr (assoc :colour (cdr *config*)))
```

### What You Should See

```lisp
* (defparameter *phone-book* (list (cons "Colin" "555-0199") (cons "Ada" "555-0100")))
*PHONE-BOOK*

* (assoc "Ada" *phone-book*)
NIL

* (assoc "Ada" *phone-book* :test #'equal)
("Ada" . "555-0100")

* (rassoc "555-0199" *phone-book* :test #'equal)
("Colin" . "555-0199")

* (defparameter *config* (list (cons :colour "teal") (cons :size 12)))
*CONFIG*

* (push (cons :colour "orange") *config*)
((:COLOUR . "orange") (:COLOUR . "teal") (:SIZE . 12))

* (cdr (assoc :colour *config*))
"orange"

* (cdr (assoc :colour (cdr *config*)))
"teal"
```

`assoc` doesn't find `"Ada"` with its default test, because two strings typed separately are different objects.  With `:test #'equal`, it compares their contents and finds the pair.  `rassoc` with the same test finds the pair whose value is `"555-0199"`.

Now look at `*config*`.  After pushing a new pair for `:colour`, the alist contains *two* entries for the same key.  `assoc` returns the first one it finds, so the value is now `"orange"`---but the old `"teal"` entry is still there, as the last form shows by searching past the first pair.  This makes it easy to change a setting temporarily and go back to the old value later, simply by taking the new pair off again; it's one reason alists are popular for keeping track of settings and environments.

## Exercise 1.5.7

**Even More ALISTs**

To remove an entry from an alist without changing the original, you can use `remove` with `:key #'car`, which tells `remove` to compare each pair's car against the key.  To change a value in place, use `setf` on the `cdr` of the pair that `assoc` returns.

Changing an alist in place brings back the shared-structure question from Exercise 1.4.18: who else can see the pairs you are changing?

### In the REPL

```lisp
(defparameter *config* (list (cons :colour "teal") (cons :size 12) (cons :font "mono")))

(remove :size *config* :key #'car)

*config*

(setf (cdr (assoc :colour *config*)) "orange")

*config*

(defparameter *backup* (copy-alist *config*))

(defparameter *shallow* (copy-list *config*))

(setf (cdr (assoc :size *config*)) 14)

*backup*

*shallow*

(setf (cdr (assoc :weight *config*)) "bold")
```

### What You Should See

```lisp
* (defparameter *config* (list (cons :colour "teal") (cons :size 12) (cons :font "mono")))
*CONFIG*

* (remove :size *config* :key #'car)
((:COLOUR . "teal") (:FONT . "mono"))

* *config*
((:COLOUR . "teal") (:SIZE . 12) (:FONT . "mono"))

* (setf (cdr (assoc :colour *config*)) "orange")
"orange"

* *config*
((:COLOUR . "orange") (:SIZE . 12) (:FONT . "mono"))

* (defparameter *backup* (copy-alist *config*))
*BACKUP*

* (defparameter *shallow* (copy-list *config*))
*SHALLOW*

* (setf (cdr (assoc :size *config*)) 14)
14

* *backup*
((:COLOUR . "orange") (:SIZE . 12) (:FONT . "mono"))

* *shallow*
((:COLOUR . "orange") (:SIZE . 14) (:FONT . "mono"))

* (setf (cdr (assoc :weight *config*)) "bold")
;; Error (TYPE-ERROR): The value NIL is not of type CONS
```

`remove` returns a copy of `*config*` without the `:size` entry, and `*config*` itself is unchanged.  `(setf (cdr (assoc :colour *config*)) "orange")` is different: it changes the cdr of the existing pair, so `*config*` really does change.

The next part shows why that matters.  `copy-alist` copies the list *and* every pair in it, while `copy-list` only copies the list's own cells, so its elements are the very same pairs as in `*config*`.  When you change the `:size` pair in `*config*`, `*backup*` keeps the old value, but `*shallow*` sees the change.  If you plan to change pairs in place, copy the alist with `copy-alist`.

The last form is a counterexample.  There is no `:weight` entry, so `assoc` returns `NIL`, and you can't set the `cdr` of `NIL`.  Before changing a value in place, make sure the pair exists---or add a new pair with `push` or `acons`, as you did in the last two exercises.

## Exercise 1.5.8

**Efficiency, and Alternatives to ALISTs and PLISTs**

Every time you call `assoc` or `getf`, Lisp starts at the front of the list and checks each entry in turn until it finds a match.  That makes alists and plists *linear-time* lookups: the time a lookup takes grows with the length of the list.

For a few dozen entries, that doesn't matter at all---walking a short list is very fast, and the simplicity of alists and plists often outweighs everything else.  For thousands of entries that you look up over and over again, it starts to add up.

### In the REPL

```lisp
(defparameter *colours* (list (cons :sky "blue") (cons :grass "green") (cons :sky "grey")))

(assoc :sky *colours*)

(count :sky *colours* :key #'car)

(position :grass *colours* :key #'car)

(position :sky *colours* :key #'car :from-end t)
```

### What You Should See

```lisp
* (defparameter *colours* (list (cons :sky "blue") (cons :grass "green") (cons :sky "grey")))
*COLOURS*

* (assoc :sky *colours*)
(:SKY . "blue")

* (count :sky *colours* :key #'car)
2

* (position :grass *colours* :key #'car)
1

* (position :sky *colours* :key #'car :from-end t)
2
```

`*colours*` contains two entries for `:sky`, and `assoc` returns the first, `"blue"`; the second entry is hidden, as you saw in Exercise 1.5.6.  `count` with `:key #'car` confirms that there are two of them.

`position` shows you how far into the list each key is, which is also how many entries `assoc` has to check before it finds it.  `:grass` is at position 1, and the hidden `:sky` entry is at position 2, which `position` only found because `:from-end t` told it to search from the back.  In a list of a thousand entries, a key near the end means checking a thousand pairs.

When your lookup tables get large, Common Lisp has better tools.  *Hash tables* find a key in roughly the same time no matter how many entries they hold; you will learn about them in Chapter 2.5.  For records with a fixed set of fields, like the one in Exercise 1.5.1, *structures* and *classes* give each field a name and a fast accessor function of its own; they are covered later in this book.  Until then, alists and plists will serve you well.

## Exercise 1.5.9

**Trees**

You first saw a tree in Exercise 1.4.4, when a cons-cell held another cons-cell in its car.  Any list that contains other lists is a tree: each element is either a *leaf*, an atom, or a *subtree*, another list.  The list below has a structure like this:

```mermaid
flowchart TD
    root(["*tree*"]) --> one["1"]
    root --> a(["(2 3)"])
    root --> b(["(4 (5 6))"])
    a --> two["2"]
    a --> three["3"]
    b --> four["4"]
    b --> c(["(5 6)"])
    c --> five["5"]
    c --> six["6"]
```

Most list functions only look at the top level of a tree.  Common Lisp also has functions that work on the whole tree, at every level.

### In the REPL

```lisp
(defparameter *tree* (list 1 (list 2 3) (list 4 (list 5 6))))

(second *tree*)

(second (third *tree*))

(defparameter *shallow* (copy-list *tree*))

(defparameter *deep* (copy-tree *tree*))

(setf (car (second *tree*)) 'two)

*shallow*

*deep*

(tree-equal *tree* *deep*)

(tree-equal *deep* '(1 (2 3) (4 (5 6))))
```

### What You Should See

```lisp
* (defparameter *tree* (list 1 (list 2 3) (list 4 (list 5 6))))
*TREE*

* (second *tree*)
(2 3)

* (second (third *tree*))
(5 6)

* (defparameter *shallow* (copy-list *tree*))
*SHALLOW*

* (defparameter *deep* (copy-tree *tree*))
*DEEP*

* (setf (car (second *tree*)) 'two)
TWO

* *shallow*
(1 (TWO 3) (4 (5 6)))

* *deep*
(1 (2 3) (4 (5 6)))

* (tree-equal *tree* *deep*)
NIL

* (tree-equal *deep* '(1 (2 3) (4 (5 6))))
T
```

`second` and `third` move along the top level, just as they do for any list, so `(second (third *tree*))` reaches into the third element to get the subtree `(5 6)`.

`copy-list` copies only the top-level cells of a list, so the subtrees in `*shallow*` are the very same lists as in `*tree*`.  `copy-tree` copies every cons-cell at every level.  When you change the first element of the subtree `(2 3)` in `*tree*`, `*shallow*` sees the change, because it shares that subtree, but `*deep*` doesn't.  This is the tree version of the shared-structure trap from Exercise 1.4.18, and `copy-tree` is the way out of it.

`tree-equal` compares two trees at every level, leaf by leaf.  `*tree*` and `*deep*` are no longer equal, but `*deep*` still matches the original structure exactly.

## Exercise 1.5.10

**More Trees**

`subst` replaces every occurrence of one item with another, anywhere in a tree, and returns a new tree, leaving the original unchanged---though the two may share any parts that didn't need changing.  `sublis` does the same thing for several replacements at once, taking them from an alist---which shows how naturally alists and trees work together.

To do your own processing on a tree, you can write a function that handles a leaf directly, and handles a subtree by calling itself on the car and the cdr.  Like `split-string` in Exercise 1.3.10, such a function is *recursive*.  You will learn much more about writing recursive functions in Chapter 1.11; for now, read `count-leaves` carefully, line by line.

### In the REPL

```lisp
(defparameter *sentence* '(the (quick brown) fox (jumps (over (the lazy dog)))))

(subst 'cat 'dog *sentence*)

(subst 'a 'the *sentence*)

(sublis '((quick . slow) (lazy . energetic)) *sentence*)

*sentence*

(length *sentence*)

(defun count-leaves (tree)
  (if (atom tree)
      (if (null tree) 0 1)
      (+ (count-leaves (car tree))
         (count-leaves (cdr tree)))))

(count-leaves *sentence*)

(count-leaves 'dog)

(count-leaves nil)
```

### What You Should See

```lisp
* (defparameter *sentence* '(the (quick brown) fox (jumps (over (the lazy dog)))))
*SENTENCE*

* (subst 'cat 'dog *sentence*)
(THE (QUICK BROWN) FOX (JUMPS (OVER (THE LAZY CAT))))

* (subst 'a 'the *sentence*)
(A (QUICK BROWN) FOX (JUMPS (OVER (A LAZY DOG))))

* (sublis '((quick . slow) (lazy . energetic)) *sentence*)
(THE (SLOW BROWN) FOX (JUMPS (OVER (THE ENERGETIC DOG))))

* *sentence*
(THE (QUICK BROWN) FOX (JUMPS (OVER (THE LAZY DOG))))

* (length *sentence*)
4

* (defun count-leaves (tree)
    (if (atom tree)
        (if (null tree) 0 1)
        (+ (count-leaves (car tree))
           (count-leaves (cdr tree)))))
COUNT-LEAVES

* (count-leaves *sentence*)
9

* (count-leaves 'dog)
1

* (count-leaves nil)
0
```

`subst` replaces `dog` with `cat` deep inside the sentence, and replaces *both* occurrences of `the`, at different levels.  `sublis` makes two replacements in one pass.  None of these change `*sentence*` itself.

`length` says `*sentence*` has 4 elements, because it only counts the top level.  `count-leaves` counts every atom in the whole tree.  It works like this: if the tree is an atom, it counts `0` for `nil`---the empty list at the end of every list---and `1` for anything else.  Otherwise, the tree is a cons-cell, so it adds up the leaves in its car and the leaves in its cdr.  Each call works on a smaller piece of the tree, until every piece is an atom.

Did you notice that `count-leaves` also works on a single atom, `dog`, and on `nil`?  Those are exactly the two cases that stop the recursion, and it's worth checking that a recursive function handles its simplest cases correctly before trusting it with anything bigger.

## Exercise 1.5.11

**Binary Trees**

A *binary search tree* keeps its elements in order as you add them, so you can find them again quickly.  Each node holds a value, a left subtree, and a right subtree.  Everything in the left subtree is smaller than the node's value, and everything in the right subtree is greater or equal.  To find a value, you start at the top and go left or right at each node, so you only ever look at one path through the tree.

In this exercise, a node is a list of three elements, `(value left right)`, and an empty tree is `nil`.  `tree-insert` returns a new tree with a value added, and `tree-member` checks whether a value is in a tree.  Both are recursive; Chapter 1.11 covers recursion in detail.

### In the REPL

```lisp
(defun tree-insert (value tree)
  (if (null tree)
      (list value nil nil)
      (let ((root (first tree)))
        (if (< value root)
            (list root (tree-insert value (second tree)) (third tree))
            (list root (second tree) (tree-insert value (third tree)))))))

(defun tree-member (value tree)
  (if (null tree)
      nil
      (let ((root (first tree)))
        (if (= value root)
            t
            (if (< value root)
                (tree-member value (second tree))
                (tree-member value (third tree)))))))

(defparameter *numbers* nil)

(setf *numbers* (tree-insert 5 *numbers*))

(setf *numbers* (tree-insert 3 *numbers*))

(setf *numbers* (tree-insert 8 *numbers*))

(setf *numbers* (tree-insert 1 *numbers*))

(setf *numbers* (tree-insert 4 *numbers*))

(tree-member 4 *numbers*)

(tree-member 7 *numbers*)
```

### What You Should See

```lisp
* (defun tree-insert (value tree)
    (if (null tree)
        (list value nil nil)
        (let ((root (first tree)))
          (if (< value root)
              (list root (tree-insert value (second tree)) (third tree))
              (list root (second tree) (tree-insert value (third tree)))))))
TREE-INSERT

* (defun tree-member (value tree)
    (if (null tree)
        nil
        (let ((root (first tree)))
          (if (= value root)
              t
              (if (< value root)
                  (tree-member value (second tree))
                  (tree-member value (third tree)))))))
TREE-MEMBER

* (defparameter *numbers* nil)
*NUMBERS*

* (setf *numbers* (tree-insert 5 *numbers*))
(5 NIL NIL)

* (setf *numbers* (tree-insert 3 *numbers*))
(5 (3 NIL NIL) NIL)

* (setf *numbers* (tree-insert 8 *numbers*))
(5 (3 NIL NIL) (8 NIL NIL))

* (setf *numbers* (tree-insert 1 *numbers*))
(5 (3 (1 NIL NIL) NIL) (8 NIL NIL))

* (setf *numbers* (tree-insert 4 *numbers*))
(5 (3 (1 NIL NIL) (4 NIL NIL)) (8 NIL NIL))

* (tree-member 4 *numbers*)
T

* (tree-member 7 *numbers*)
NIL
```

The first value, `5`, becomes the *root* of the tree, with two empty subtrees.  `3` is smaller than `5`, so it goes to the left; `8` is greater, so it goes to the right.  `1` is smaller than `5` and smaller than `3`, so it ends up to the left of `3`, and `4` ends up to its right.  After the five insertions, the tree looks like this:

```mermaid
flowchart TD
    five["5"] --> three["3"]
    five --> eight["8"]
    three --> one["1"]
    three --> four["4"]
```

`tree-member` follows the same path.  To find `4`, it goes left at `5` and right at `3`, and there it is.  To look for `7`, it goes right at `5`, then left at `8`, and finds an empty tree, so `7` isn't there---without ever looking at the left half of the tree.

Notice that `tree-insert` doesn't change the old tree.  It builds new nodes along the path to the new value and shares everything else with the old tree, which is why you store the result back in `*numbers*` with `setf` each time.

## Exercise 1.5.12

**More Binary Trees**

Because a binary search tree keeps its values in order, you can get them all back out in sorted order: first everything in the left subtree, then the node's own value, then everything in the right subtree.  This is called an *in-order traversal*.

How fast a binary tree is depends on its *depth*---the length of the longest path from the root to a leaf---because that's how many nodes a lookup might have to visit.  This exercise uses `tree-insert` from the previous exercise, so if you're starting a fresh session, define it again first.

### In the REPL

```lisp
(defun list-to-tree (numbers tree)
  (if (null numbers)
      tree
      (list-to-tree (rest numbers) (tree-insert (first numbers) tree))))

(defun tree-to-list (tree)
  (if (null tree)
      nil
      (append (tree-to-list (second tree))
              (list (first tree))
              (tree-to-list (third tree)))))

(defun tree-depth (tree)
  (if (null tree)
      0
      (+ 1 (max (tree-depth (second tree))
                (tree-depth (third tree))))))

(list-to-tree '(5 3 8 1 4 9 2) nil)

(tree-to-list (list-to-tree '(5 3 8 1 4 9 2) nil))

(tree-depth (list-to-tree '(5 3 8 1 4 9 2) nil))

(list-to-tree '(1 2 3 4 5) nil)

(tree-depth (list-to-tree '(1 2 3 4 5) nil))
```

### What You Should See

```lisp
* (defun list-to-tree (numbers tree)
    (if (null numbers)
        tree
        (list-to-tree (rest numbers) (tree-insert (first numbers) tree))))
LIST-TO-TREE

* (defun tree-to-list (tree)
    (if (null tree)
        nil
        (append (tree-to-list (second tree))
                (list (first tree))
                (tree-to-list (third tree)))))
TREE-TO-LIST

* (defun tree-depth (tree)
    (if (null tree)
        0
        (+ 1 (max (tree-depth (second tree))
                  (tree-depth (third tree))))))
TREE-DEPTH

* (list-to-tree '(5 3 8 1 4 9 2) nil)
(5 (3 (1 NIL (2 NIL NIL)) (4 NIL NIL)) (8 NIL (9 NIL NIL)))

* (tree-to-list (list-to-tree '(5 3 8 1 4 9 2) nil))
(1 2 3 4 5 8 9)

* (tree-depth (list-to-tree '(5 3 8 1 4 9 2) nil))
4

* (list-to-tree '(1 2 3 4 5) nil)
(1 NIL (2 NIL (3 NIL (4 NIL (5 NIL NIL)))))

* (tree-depth (list-to-tree '(1 2 3 4 5) nil))
5
```

`list-to-tree` inserts each number from a list in turn, and `tree-to-list` performs an in-order traversal with `append`, which you met in Exercise 1.4.15.  The numbers went in as `5 3 8 1 4 9 2` and came out as `(1 2 3 4 5 8 9)`: building a binary tree and walking it in order is a way of sorting.  That tree has seven values but a depth of only 4.

Now look at the last two forms.  When the numbers go in already sorted, every new value is greater than everything before it, so each one goes to the right of the last, and the tree grows into a single long branch:

```mermaid
flowchart TD
    one["1"] --> two["2"] --> three["3"] --> four["4"] --> five["5"]
```

Its depth is 5, the same as its length---a lookup in this tree is no faster than walking a list.  The order you insert values in matters, and real programs use *balanced* trees that rearrange themselves to stay shallow.  Those are beyond the scope of this chapter, but now you know why they exist.

## Exercise 1.5.13

**Trees as Code**

You learned in Chapter 1.4 that Lisp code is made of lists---and since code is full of nested lists, every piece of Lisp code is a tree.  That means everything you have learned about trees in this chapter works on code too.  You can build a piece of code as data, rewrite it with `subst` or `sublis`, and then run it with `eval`, which you met in Exercise 1.3.2.

Here is the formula used in this exercise, drawn as a tree:

```mermaid
flowchart TD
    plus["+"] --> times1["*"]
    plus --> times2["*"]
    plus --> one["1"]
    times1 --> x1["x"]
    times1 --> x2["x"]
    times2 --> two["2"]
    times2 --> x3["x"]
```

### In the REPL

```lisp
(defparameter *formula* '(+ (* x x) (* 2 x) 1))

(subst 3 'x *formula*)

(eval (subst 3 'x *formula*))

(eval (subst 10 'x *formula*))

(sublis '((x . 2) (+ . *)) *formula*)

(eval (sublis '((x . 2) (+ . *)) *formula*))

(eval *formula*)
```

### What You Should See

```lisp
* (defparameter *formula* '(+ (* x x) (* 2 x) 1))
*FORMULA*

* (subst 3 'x *formula*)
(+ (* 3 3) (* 2 3) 1)

* (eval (subst 3 'x *formula*))
16

* (eval (subst 10 'x *formula*))
121

* (sublis '((x . 2) (+ . *)) *formula*)
(* (* 2 2) (* 2 2) 1)

* (eval (sublis '((x . 2) (+ . *)) *formula*))
16

* (eval *formula*)
;; Error (UNBOUND-VARIABLE): The variable X is unbound.
```

`*formula*` is quoted, so it's just data: a tree of symbols and numbers that happens to look like code.  `subst` replaces every `x` in the tree with `3`, producing `(+ (* 3 3) (* 2 3) 1)`, and `eval` runs it as code, giving `16`.  Substituting `10` instead gives `121`.

`sublis` rewrites more than just values.  Replacing the symbol `+` with `*` changes the *operation*, turning a sum into a product, and `eval` happily runs the result.

The last form is a counterexample.  Evaluating `*formula*` without substituting anything means evaluating the symbol `x`, which has no value, so you get an `UNBOUND-VARIABLE` error.  The formula only makes sense as code once every `x` has been replaced.

Writing code that writes code is one of the things Lisp does best, and you will do much more of it when you learn about macros later in the book.  But remember the warning from Exercise 1.3.2: never `eval` code built from input you don't trust.

## Exercise 1.5.14

**Graphs**

A tree only lets each node be reached from one parent.  A *graph* is more general: any node can be connected to any other.  A common way to represent a graph in Lisp is as an alist, where each entry's key is a node and the rest of the entry is the list of nodes it connects to, called its *neighbours*.  In a *directed* graph, each connection only goes one way, like flights from one city to another.

This exercise uses a small graph of flights:

```mermaid
flowchart LR
    toronto["Toronto"] --> montreal["Montreal"]
    toronto --> vancouver["Vancouver"]
    montreal --> halifax["Halifax"]
    vancouver --> calgary["Calgary"]
```

The graph is built with `copy-tree`, so that it can be changed safely in the next exercise.

### In the REPL

```lisp
(defparameter *flights*
  (copy-tree '((toronto montreal vancouver)
               (montreal halifax)
               (vancouver calgary)
               (calgary)
               (halifax))))

(defun neighbours (node graph)
  (cdr (assoc node graph)))

(neighbours 'toronto *flights*)

(neighbours 'halifax *flights*)

(neighbours 'winnipeg *flights*)

(assoc 'halifax *flights*)

(assoc 'winnipeg *flights*)

(member 'vancouver (neighbours 'toronto *flights*))

(member 'toronto (neighbours 'vancouver *flights*))
```

### What You Should See

```lisp
* (defparameter *flights*
    (copy-tree '((toronto montreal vancouver)
                 (montreal halifax)
                 (vancouver calgary)
                 (calgary)
                 (halifax))))
*FLIGHTS*

* (defun neighbours (node graph)
    (cdr (assoc node graph)))
NEIGHBOURS

* (neighbours 'toronto *flights*)
(MONTREAL VANCOUVER)

* (neighbours 'halifax *flights*)
NIL

* (neighbours 'winnipeg *flights*)
NIL

* (assoc 'halifax *flights*)
(HALIFAX)

* (assoc 'winnipeg *flights*)
NIL

* (member 'vancouver (neighbours 'toronto *flights*))
(VANCOUVER)

* (member 'toronto (neighbours 'vancouver *flights*))
NIL
```

Each entry in `*flights*` is a proper list like `(TORONTO MONTREAL VANCOUVER)`, so `neighbours` takes the `cdr` of the entry `assoc` finds: everywhere you can fly from Toronto directly.

`neighbours` returns `NIL` for both Halifax and Winnipeg, but for different reasons: Halifax is in the graph and has no flights out, while Winnipeg isn't in the graph at all.  As you saw in Exercise 1.5.5, `assoc` tells them apart, returning the entry `(HALIFAX)` for one and `NIL` for the other.

`member` checks for a direct flight.  There's one from Toronto to Vancouver, but not the other way: in a directed graph, a connection from A to B says nothing about a connection from B to A.

## Exercise 1.5.15

**Paths Through Graphs**

To find out whether you can get from one node to another, possibly with stops along the way, you need to search the graph.  A *depth-first search* tries the first neighbour, and everything reachable from it, before trying the next neighbour.

`find-path` below returns a list of the nodes on a path from one node to another, or `NIL` if there isn't one.  It uses a helper function, `find-path-via`, to try each neighbour in turn, and the two functions call each other.  Chapter 1.11 has much more to say about functions that call each other like this.  This exercise uses `*flights*` and `neighbours` from the last exercise, so if you're starting a fresh session, define them again first.

### In the REPL

```lisp
(defun find-path (from to graph)
  (if (eq from to)
      (list to)
      (find-path-via (neighbours from graph) from to graph)))

(defun find-path-via (options from to graph)
  (if (null options)
      nil
      (let ((rest-of-path (find-path (first options) to graph)))
        (if rest-of-path
            (cons from rest-of-path)
            (find-path-via (rest options) from to graph)))))

(find-path 'toronto 'halifax *flights*)

(find-path 'toronto 'calgary *flights*)

(find-path 'halifax 'toronto *flights*)

(push 'toronto (cdr (assoc 'calgary *flights*)))

(find-path 'vancouver 'halifax *flights*)
```

### What You Should See

```lisp
* (defun find-path (from to graph)
    (if (eq from to)
        (list to)
        (find-path-via (neighbours from graph) from to graph)))
; in: DEFUN FIND-PATH
;     (FIND-PATH-VIA (NEIGHBOURS FROM GRAPH) FROM TO GRAPH)
; 
; caught STYLE-WARNING:
;   undefined function: COMMON-LISP-USER::FIND-PATH-VIA
; 
; compilation unit finished
;   Undefined function:
;     FIND-PATH-VIA
;   caught 1 STYLE-WARNING condition
FIND-PATH

* (defun find-path-via (options from to graph)
    (if (null options)
        nil
        (let ((rest-of-path (find-path (first options) to graph)))
          (if rest-of-path
              (cons from rest-of-path)
              (find-path-via (rest options) from to graph)))))
FIND-PATH-VIA

* (find-path 'toronto 'halifax *flights*)
(TORONTO MONTREAL HALIFAX)

* (find-path 'toronto 'calgary *flights*)
(TORONTO VANCOUVER CALGARY)

* (find-path 'halifax 'toronto *flights*)
NIL

* (push 'toronto (cdr (assoc 'calgary *flights*)))
(TORONTO)

* (find-path 'vancouver 'halifax *flights*)
(VANCOUVER CALGARY TORONTO MONTREAL HALIFAX)
```

To get from Toronto to Halifax, `find-path` tries Toronto's first neighbour, Montreal, and finds Halifax from there.  To get to Calgary, the Montreal branch leads nowhere, so it backs up and tries Vancouver instead.  There's no way to get from Halifax to Toronto, because Halifax has no flights out, so the result is `NIL`.

Next, the `push` adds a flight from Calgary back to Toronto, which creates a *cycle*: Toronto, Vancouver, Calgary, and back to Toronto.  `find-path` still finds a path from Vancouver to Halifax, by going all the way round through Toronto and Montreal.

But now try `(find-path 'vancouver 'winnipeg *flights*)` yourself.  Winnipeg isn't reachable, so `find-path` keeps searching---round the cycle, and round again, forever.  Each time round, it calls itself more deeply, until your Lisp runs out of room to keep track of all the calls; SBCL reports that its *control stack* is exhausted, and drops you into the debugger.  The transcript of that would fill pages, so it isn't shown here.  Choose `ABORT` to recover, and read on: the next exercise shows how to guard against cycles.

## Exercise 1.5.16

**Acyclic Graphs**

A *directed acyclic graph*, or DAG, is a directed graph with no cycles.  DAGs turn up whenever things depend on other things: the steps of a recipe, the order you should take courses in, or the order a program's files need to be loaded in---which is exactly what ASDF does with Lisp systems, as you'll see in Chapter 1.12.

In this exercise, each step of a recipe lists the steps that must be done before it.  `task-order` returns all the steps needed for a task, prerequisites first.  `visit` keeps two lists as it goes: `done`, the steps already put in order, so that no step is repeated; and `path`, the steps it is in the middle of visiting, so that it can detect a cycle and signal an error instead of searching forever.

```mermaid
flowchart BT
    gather["gather"] --> measure["measure"] --> mix["mix"] --> bake["bake"] --> serve["serve"]
    gather --> preheat["preheat"] --> bake
```

### In the REPL

```lisp
(defparameter *recipe*
  (copy-tree '((serve bake)
               (bake mix preheat)
               (mix measure)
               (measure gather)
               (preheat gather)
               (gather))))

(defun visit (task graph done path)
  (if (member task path)
      (error "~A depends on itself." task)
      (if (member task done)
          done
          (cons task (visit-all (neighbours task graph) graph done (cons task path))))))

(defun visit-all (tasks graph done path)
  (if (null tasks)
      done
      (visit-all (rest tasks) graph (visit (first tasks) graph done path) path)))

(defun task-order (task graph)
  (reverse (visit task graph nil nil)))

(task-order 'serve *recipe*)

(task-order 'preheat *recipe*)

(push 'serve (cdr (assoc 'gather *recipe*)))

(task-order 'serve *recipe*)
```

### What You Should See

```lisp
* (defparameter *recipe*
    (copy-tree '((serve bake)
                 (bake mix preheat)
                 (mix measure)
                 (measure gather)
                 (preheat gather)
                 (gather))))
*RECIPE*

* (defun visit (task graph done path)
    (if (member task path)
        (error "~A depends on itself." task)
        (if (member task done)
            done
            (cons task (visit-all (neighbours task graph) graph done (cons task path))))))
; in: DEFUN VISIT
;     (VISIT-ALL (NEIGHBOURS TASK GRAPH) GRAPH DONE (CONS TASK PATH))
; 
; caught STYLE-WARNING:
;   undefined function: COMMON-LISP-USER::VISIT-ALL
; 
; compilation unit finished
;   Undefined function:
;     VISIT-ALL
;   caught 1 STYLE-WARNING condition
VISIT

* (defun visit-all (tasks graph done path)
    (if (null tasks)
        done
        (visit-all (rest tasks) graph (visit (first tasks) graph done path) path)))
VISIT-ALL

* (defun task-order (task graph)
    (reverse (visit task graph nil nil)))
TASK-ORDER

* (task-order 'serve *recipe*)
(GATHER MEASURE MIX PREHEAT BAKE SERVE)

* (task-order 'preheat *recipe*)
(GATHER PREHEAT)

* (push 'serve (cdr (assoc 'gather *recipe*)))
(SERVE)

* (task-order 'serve *recipe*)
;; Error (SIMPLE-ERROR): SERVE depends on itself.
```

To serve, you need to bake; to bake, you need to mix and to preheat; and both of those depend on gathering your ingredients.  `task-order` returns `(GATHER MEASURE MIX PREHEAT BAKE SERVE)`: every step after the steps it depends on, and `gather` only once, even though two different steps need it.  That's the `done` list at work.  Asking for just `preheat` returns only the steps it needs.

Then the `push` makes `gather` depend on `serve`, which creates a cycle---you can't serve before you've gathered your ingredients.  This time, `visit` finds `serve` in its `path`, the list of steps it's in the middle of visiting, and signals an error that explains the problem, instead of exhausting the stack like `find-path` did in the last exercise.  Detecting the mistake and saying so clearly is far kinder to whoever has to fix it.

## Extra Credit Exercise 1.5.17

**Tries**

A *trie*, or *prefix tree*, stores a set of words by sharing their common beginnings.  Each level of the trie is an alist keyed by characters, so the words "car", "cart", and "cat" all share the branch for `#\c` and then `#\a`.  A special key, `:end`, marks the places where a whole word ends.

Tries are very good at a question that's hard to answer with an ordinary list: is there any word that *starts with* these letters?  That's exactly what you need to offer completions as a user types, which ties together the input handling of Chapter 1.3 with the lookup lists and trees of this chapter.

This exercise is longer than the others, and its functions are all recursive.  Type them in carefully; Chapter 1.11 will explain the techniques behind them in detail.  `coerce` turns a string into a list of characters, as you saw in Exercise 1.2.4.

### In the REPL

```lisp
(defun trie-add (chars trie)
  (if (null chars)
      (if (assoc :end trie) trie (acons :end t trie))
      (let ((branch (assoc (first chars) trie)))
        (acons (first chars)
               (trie-add (rest chars) (cdr branch))
               (remove (first chars) trie :key #'car)))))

(defun trie-insert (word trie)
  (trie-add (coerce word 'list) trie))

(defun trie-find (chars trie)
  (if (null chars)
      trie
      (let ((branch (assoc (first chars) trie)))
        (if branch
            (trie-find (rest chars) (cdr branch))
            nil))))

(defun word-p (word trie)
  (if (assoc :end (trie-find (coerce word 'list) trie)) t nil))

(defun prefix-p (prefix trie)
  (if (trie-find (coerce prefix 'list) trie) t nil))

(defparameter *words* nil)

(setf *words* (trie-insert "car" *words*))

(setf *words* (trie-insert "cat" *words*))

(setf *words* (trie-insert "cart" *words*))

(word-p "car" *words*)

(word-p "cart" *words*)

(word-p "ca" *words*)

(prefix-p "ca" *words*)

(prefix-p "dog" *words*)
```

### What You Should See

```lisp
* (defun trie-add (chars trie)
    (if (null chars)
        (if (assoc :end trie) trie (acons :end t trie))
        (let ((branch (assoc (first chars) trie)))
          (acons (first chars)
                 (trie-add (rest chars) (cdr branch))
                 (remove (first chars) trie :key #'car)))))
TRIE-ADD

* (defun trie-insert (word trie)
    (trie-add (coerce word 'list) trie))
TRIE-INSERT

* (defun trie-find (chars trie)
    (if (null chars)
        trie
        (let ((branch (assoc (first chars) trie)))
          (if branch
              (trie-find (rest chars) (cdr branch))
              nil))))
TRIE-FIND

* (defun word-p (word trie)
    (if (assoc :end (trie-find (coerce word 'list) trie)) t nil))
WORD-P

* (defun prefix-p (prefix trie)
    (if (trie-find (coerce prefix 'list) trie) t nil))
PREFIX-P

* (defparameter *words* nil)
*WORDS*

* (setf *words* (trie-insert "car" *words*))
((#\c (#\a (#\r (:END . T)))))

* (setf *words* (trie-insert "cat" *words*))
((#\c (#\a (#\t (:END . T)) (#\r (:END . T)))))

* (setf *words* (trie-insert "cart" *words*))
((#\c (#\a (#\r (#\t (:END . T)) (:END . T)) (#\t (:END . T)))))

* (word-p "car" *words*)
T

* (word-p "cart" *words*)
T

* (word-p "ca" *words*)
NIL

* (prefix-p "ca" *words*)
T

* (prefix-p "dog" *words*)
NIL
```

After inserting "car", the trie is a chain of nested alists, one level per character, ending in `(:END . T)`.  Inserting "cat" shares the `#\c` and `#\a` levels and adds a new branch for `#\t`.  Inserting "cart" extends the `#\r` branch, which now holds both an `:end` marker, because "car" is a word, and a branch for `#\t`.  Drawn as a tree, with `•` marking the end of a word, it looks like this:

```mermaid
flowchart TD
    root(["*words*"]) --> c["c"] --> a["a"]
    a --> r["r •"] --> t1["t •"]
    a --> t2["t •"]
```

`word-p` follows the characters of a word down the trie and checks for an `:end` marker where they run out.  "car" and "cart" are words, but "ca" isn't, because there's no marker after the `#\a`.  `prefix-p` only checks that the path exists, so "ca" is a prefix even though it isn't a word, while "dog" isn't in the trie at all.

As an extra challenge, try writing a function that returns every word in the trie that starts with a given prefix---the heart of an autocompletion feature.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-20-more-quoting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-06-math/">Next &raquo;</a><li>
</ul>
