<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Writing Your Own Clauses</li>
</ol>

## Exercise 1.17.21

# Writing Your Own Clauses

This is the exercise that `loop` can't match.  Because Iterate walks through its whole body expanding macros, a clause is just a macro, and you can write your own with the tools you learned in Chapter 1.11.  The simplest way is an ordinary `defmacro` whose expansion contains Iterate clauses.  For a clause with Iterate's own keyword syntax, like `into` at the end, use `defmacro-clause`.  And to give an existing clause another name, use `defsynonym`.

### In the REPL

```lisp
(defmacro collect-long (name)
  `(when (> (length (string ,name)) 4)
     (collect ,name)))

(iter (for name in '(oscar star rufo jocko))
      (collect-long name))

(defmacro-clause (joining expr &optional by separator into var)
  "Join strings into one string, separated by a comma or SEPARATOR"
  `(accumulate ,expr
               by (lambda (next so-far)
                    (if so-far
                        (concatenate 'string so-far ,(or separator ", ") next)
                        next))
               into ,var))

(iter (for name in '("Oscar" "Star" "Rufo"))
      (joining name))

(iter (for name in '("Oscar" "Star" "Rufo"))
      (joining name by " and "))

(iter (for name in '("Oscar" "Star"))
      (joining name into names)
      (finally (return (string-upcase names))))

(display-iterate-clauses 'joining)

(defsynonym gathering collect)

(iter (for name in '(oscar star))
      (gathering name))
```

### What You Should See

```lisp
* (defmacro collect-long (name)
    `(when (> (length (string ,name)) 4)
       (collect ,name)))
COLLECT-LONG

* (iter (for name in '(oscar star rufo jocko))
        (collect-long name))
(OSCAR JOCKO)

* (defmacro-clause (joining expr &optional by separator into var)
    "Join strings into one string, separated by a comma or SEPARATOR"
    `(accumulate ,expr
                 by (lambda (next so-far)
                      (if so-far
                          (concatenate 'string so-far ,(or separator ", ") next)
                          next))
                 into ,var))
(JOINING EXPR &OPTIONAL BY SEPARATOR INTO VAR)

* (iter (for name in '("Oscar" "Star" "Rufo"))
        (joining name))
"Oscar, Star, Rufo"

* (iter (for name in '("Oscar" "Star" "Rufo"))
        (joining name by " and "))
"Oscar and Star and Rufo"

* (iter (for name in '("Oscar" "Star"))
        (joining name into names)
        (finally (return (string-upcase names))))
"OSCAR, STAR"

* (display-iterate-clauses 'joining)
JOINING &OPTIONAL BY INTO     Join strings into one string, separated by a comma or SEPARATOR
T

* (defsynonym gathering collect)
COLLECT

* (iter (for name in '(oscar star))
        (gathering name))
(OSCAR STAR)
```

`collect-long` is an ordinary macro, and it works inside `iter` because Iterate expands every macro it finds in its body before it looks for clauses.  Its expansion is a `when` with a `collect` inside, which you could have written by hand; now you don't have to.

`defmacro-clause` looks like `defmacro`, but its argument list describes a clause, as words and parameters taking turns.  The first word, `joining`, is the clause's name, and `expr` gets the form the user writes after it.  The words after `&optional` may be left out: `by separator` means "if the user writes `by` and a value, put the value in `separator`," and `into var` works the same way.  A parameter that wasn't supplied is `NIL`, so the body uses `(or separator ", ")` for the default.  The body returns Iterate clauses, here an `accumulate` from Exercise 1.17.11, with a function that joins each new string onto the result so far.  Because the expansion uses `accumulate ... into`, `joining` gets `into` for free, as the fourth form shows; Iterate's manual says that `into nil` means the same as leaving `into` out, so you don't have to treat that case specially.

A string at the start of the body is the clause's documentation, and `display-iterate-clauses` from Exercise 1.17.1 shows it, along with the clause's words.

Two pieces of advice from Iterate's manual go with writing clauses.  First, the code your clause returns may be joined destructively with other code, so always return freshly made lists, never a quoted constant---the same rule you learned for `mapcan` in Exercise 1.16.10.  Backquote, as in these examples, builds the parts with commas in them fresh each time.  Second, Iterate recognizes a clause by the identity of its first word, as you saw in Exercise 1.17.1, so `joining` belongs to the package you defined it in, `companions`; another package that wants to use it has to import it, or write `companions::joining`.

`defsynonym` is the smallest extension of all.  It makes a new first word for an existing clause; here, `gathering` means `collect`.  Only first words can have synonyms.

You can't do any of this portably with `loop`: the Standard gives you no way to add a clause to it.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-20-types-declarations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-22-own-drivers/">Next &raquo;</a><li>
</ul>
