<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Macros That Write Macros</li>
</ol>

## Exercise 2.7.5

# Macros That Write Macros


A macro's expansion can be anything, including another `defmacro`.  That makes it possible to write a whole family of similar macros with one macro.  The difficulty is backquote: the expansion of the outer macro is itself a backquoted template, so the inner macro's template is a backquote inside a backquote, and each comma has to know which level it belongs to.  The common idiom is `,',name`: the inner comma-quote makes the value of `name`, from the outer macro, into a constant in the inner template.

The style guide in Exercise 1.1.7 says not to write definers that only bundle what the standard definer already does.  A macro-writing macro has to earn its place by writing a family worth having.  Here, it writes one comparison macro for each of Minerva's units, each converting its arguments to a common unit before it compares them.

### In the REPL

```lisp
(defmacro unit-comparisons (&rest specs)
  "For each (name factor) in SPECS, define a macro NAME that compares two
amounts in that unit, given in base units times FACTOR, with any predicate."
  `(progn
     ,@(loop for (name factor) in specs
             collect `(defmacro ,name (predicate a b)
                        ,(format nil "Compare A and B with PREDICATE, scaled as ~(~A~)." name)
                        `(,predicate (* ,a ,',factor) (* ,b ,',factor))))))

(macroexpand-1 '(unit-comparisons (in-tonnes 1000) (in-grams 1/1000)))

(unit-comparisons (in-tonnes 1000) (in-grams 1/1000))

(macroexpand-1 '(in-tonnes < 3 4))

(list (in-tonnes < 3 4) (in-grams = 500 500))

(defmacro with-backquotes (x)
  "Show what nested backquote does with X at each level."
  `(list ',x `(inner ,',x)))

(with-backquotes hello)
```

### What You Should See

```lisp
* (defmacro unit-comparisons (&rest specs)
    "For each (name factor) in SPECS, define a macro NAME that compares two
amounts in that unit, given in base units times FACTOR, with any predicate."
    `(progn
       ,@(loop for (name factor) in specs
               collect `(defmacro ,name (predicate a b)
                          ,(format nil "Compare A and B with PREDICATE, scaled as ~(~A~)." name)
                          `(,predicate (* ,a ,',factor) (* ,b ,',factor))))))
UNIT-COMPARISONS

* (macroexpand-1 '(unit-comparisons (in-tonnes 1000) (in-grams 1/1000)))
(PROGN
 (DEFMACRO IN-TONNES (PREDICATE A B)
   "Compare A and B with PREDICATE, scaled as in-tonnes."
   `(,PREDICATE (* ,A ,'1000) (* ,B ,'1000)))
 (DEFMACRO IN-GRAMS (PREDICATE A B)
   "Compare A and B with PREDICATE, scaled as in-grams."
   `(,PREDICATE (* ,A ,'1/1000) (* ,B ,'1/1000))))
T

* (unit-comparisons (in-tonnes 1000) (in-grams 1/1000))
IN-GRAMS

* (macroexpand-1 '(in-tonnes < 3 4))
(< (* 3 1000) (* 4 1000))
T

* (list (in-tonnes < 3 4) (in-grams = 500 500))
(T T)

* (defmacro with-backquotes (x)
    "Show what nested backquote does with X at each level."
    `(list ',x `(inner ,',x)))
WITH-BACKQUOTES

* (with-backquotes hello)
(HELLO (INNER HELLO))
```

The expansion of `unit-comparisons` is two `defmacro`s, and each one's template still has commas in it, waiting for the inner macro's own expansion: `,a` and `,b` belong to the inner macro, and the factors, 1000 and 1/1000, are already filled in, because `,',factor` evaluated `factor` in the outer macro and quoted the result for the inner one.  Expanding `(in-tonnes < 3 4)` shows the second level, a comparison with each amount multiplied by 1000.

`with-backquotes` shows the idiom on its own: the outer level puts `hello` in a quoted list, and the inner backquote, still a template after the outer expansion, gets the same `hello` through `,',x`.

Nested backquote is famously hard to read, and Common Lisp's own specification of it is two pages of rules (CLHS 2.4.6).  When you need it, write the inner macro by hand first, then replace the parts that vary with `,',` one at a time, and check each step with `macroexpand-1`.  Most of the time, a helper function that builds the inner expansion is clearer than a second level of backquote.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-04-lambda-lists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-06-macrolet/">Next &raquo;</a><li>
</ul>
