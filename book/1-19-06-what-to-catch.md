<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">What to Catch, and What to Let Go</li>
</ol>

## Exercise 1.19.6

# What to Catch, and What to Let Go

It's tempting to catch everything.  A program that handles every error never stops, and it looks very reliable, right up until you find out that it's been giving wrong answers for weeks.

The first two versions of the function below have a mistake in them.  Type them in exactly as they are.

### In the REPL

```lisp
(defun water-each (litres people)
  (handler-case (/ litres (lenght people))
    (error () 0)))

(water-each 6 '(rod jack jimmy))

(defun water-each (litres people)
  (handler-case (/ litres (lenght people))
    (division-by-zero () 0)))

(water-each 6 '(rod jack jimmy))

(defun water-each (litres people)
  (handler-case (/ litres (length people))
    (division-by-zero () 0)))

(water-each 6 '(rod jack jimmy))

(water-each 6 '())

(ignore-errors (/ 6 (length '(rod jack))))

(ignore-errors (error "The spring is dry."))
```

### What You Should See

```lisp
* (defun water-each (litres people)
    (handler-case (/ litres (lenght people))
      (error () 0)))
WATER-EACH

* (water-each 6 '(rod jack jimmy))
0

* (defun water-each (litres people)
    (handler-case (/ litres (lenght people))
      (division-by-zero () 0)))
WARNING: redefining READER637::WATER-EACH in DEFUN
WATER-EACH

* (water-each 6 '(rod jack jimmy))
;; Error (UNDEFINED-FUNCTION): The function COMMON-LISP-USER::LENGHT is undefined.

* (defun water-each (litres people)
    (handler-case (/ litres (length people))
      (division-by-zero () 0)))
WARNING: redefining READER637::WATER-EACH in DEFUN
WATER-EACH

* (water-each 6 '(rod jack jimmy))
2

* (water-each 6 '())
0

* (ignore-errors (/ 6 (length '(rod jack))))
3

* (ignore-errors (error "The spring is dry."))
NIL
#<SIMPLE-ERROR "The spring is dry." {12029D5293}>
```

The handler is there for an empty list of people.  The first version catches `error`, which is far more than that, and so it also catches the misspelling of `length`.  There are 6 litres of water and three people, and the function calmly tells you that they get nothing.  Your Lisp did warn you about an undefined function when you defined it, but it's easy to miss a warning in a long build.

The second version has the same mistake, but it only catches `division-by-zero`.  The error that it wasn't expecting goes straight through to the debugger, which tells you exactly what's wrong, and you fix it in seconds.  Handle the problems you know what to do about, by name, and let the others go.

`ignore-errors` catches every error, and returns two values: `NIL`, and the condition.  When nothing goes wrong, it returns whatever the form returned.  It's handy at the REPL, or for something that truly doesn't matter, such as deleting a temporary file that may already be gone.  Anywhere else, it has the same fault as the first version of `water-each`, and it's even easier to type.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-05-handler-case/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-07-asking-conditions/">Next &raquo;</a><li>
</ul>
