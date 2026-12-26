<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Reflection Elsewhere</li>
</ol>

## Extra Credit Exercise 2.23.20

# Reflection Elsewhere


3-Lisp was the first reflective tower, and the last to be implemented the way it was described.  Brian Cantwell Smith's thesis defined it in 1982, and with Jim des Rivières he built an implementation that ran only the levels in use.  Its successors kept the idea and simplified it.  Brown, by Daniel Friedman and Mitchell Wand, in 1984, defined the tower with a *meta-continuation*, the stream of levels above the current one, and gave reflective procedures the expression, environment and continuation, as this chapter does.  Blond, by Olivier Danvy and Karoline Malmkjær, in 1988, made each level's environment and continuation explicit and studied what reification and reflection mean, level by level.  Black, by Kenichi Asai, Satoshi Matsuoka and Akinori Yonezawa, in 1996, let programs change the interpreter of the level above and used partial evaluation to compile the levels that weren't changed.  Pink and Purple, by Nada Amin and Tiark Rompf, in 2018, collapsed towers of interpreters, reflective ones included, into single compiled programs.

Outside the towers, reflection is everywhere, in smaller doses.  Smalltalk's programs can reach their own stack frames, as objects of class `Context`, and change them.  Scheme kept 3-Lisp's continuations, as `call/cc`, without its environments.  The Common Lisp Metaobject Protocol, from Chapter 2.21, is reflection on the object system, designed by Gregor Kiczales, des Rivières and Daniel Bobrow, des Rivières having worked on 3-Lisp, and Java, Python and most languages since have some reflective way to examine classes and call methods by name.

The table below is a Lisp list, so it can be searched.

### In the REPL

```lisp
(defparameter *towers*
  '((three-lisp 1982 "Smith" "a reflective procedure, given expression, environment and continuation")
    (brown 1984 "Friedman and Wand" "a meta-continuation: the stream of levels above")
    (blond 1988 "Danvy and Malmkjaer" "each level's environment and continuation made explicit")
    (black 1996 "Asai, Matsuoka and Yonezawa" "changing the interpreter of the level above, with partial evaluation")
    (pink 2018 "Amin and Rompf" "collapsing a tower of interpreters into one compiled program"))
  "Reflective towers: the name of each language, its year, its authors, and what it contributed.")

(defun contribution (language)
  "Return the year, the authors and the contribution of the reflective LANGUAGE."
  (rest (assoc language *towers*)))

(contribution 'brown)

(mapcar #'first (remove-if (lambda (tower) (< (second tower) 1990)) *towers*))

(defparameter *this-chapter*
  '((reflective "a reflective procedure, given operands, environment and continuation" "2.23.7")
    (tower-level "levels made when first reached, each with the primitives" "2.23.12")
    (collapse "a compiler for the levels nobody reflects on" "2.23.16"))
  "What this chapter built of each idea, and the exercise that built it.")

(mapcar #'third *this-chapter*)
```

### What You Should See

```lisp
* (defparameter *towers*
    '((three-lisp 1982 "Smith" "a reflective procedure, given expression, environment and continuation")
      (brown 1984 "Friedman and Wand" "a meta-continuation: the stream of levels above")
      (blond 1988 "Danvy and Malmkjaer" "each level's environment and continuation made explicit")
      (black 1996 "Asai, Matsuoka and Yonezawa" "changing the interpreter of the level above, with partial evaluation")
      (pink 2018 "Amin and Rompf" "collapsing a tower of interpreters into one compiled program"))
    "Reflective towers: the name of each language, its year, its authors, and what it contributed.")
*TOWERS*

* (defun contribution (language)
    "Return the year, the authors and the contribution of the reflective LANGUAGE."
    (rest (assoc language *towers*)))
CONTRIBUTION

* (contribution 'brown)
(1984 "Friedman and Wand" "a meta-continuation: the stream of levels above")

* (mapcar #'first (remove-if (lambda (tower) (< (second tower) 1990)) *towers*))
(BLACK PINK)

* (defparameter *this-chapter*
    '((reflective "a reflective procedure, given operands, environment and continuation" "2.23.7")
      (tower-level "levels made when first reached, each with the primitives" "2.23.12")
      (collapse "a compiler for the levels nobody reflects on" "2.23.16"))
    "What this chapter built of each idea, and the exercise that built it.")
*THIS-CHAPTER*

* (mapcar #'third *this-chapter*)
("2.23.7" "2.23.12" "2.23.16")
```

The chapter's interpreter is closest to Brown's: reflective procedures receive the operands, environment and continuation of their call, and run one level up, where a value they return goes to the level's own continuation.  It made levels lazily, as 3-Lisp's implementation did, and collapsed levels with a compiler, as Black and Pink did, though by hand and only for programs that don't reflect.

None of the towers, this chapter's included, reached below evaluation, to the reader that turns text into the expressions every level works on.  Common Lisp opens that part to programs instead, through readtables and reader macros, as Exercise 2.7.11 showed, which is reflection of a different kind: changing the language a program is written in, before any of it runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-19-breakpoint/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-00-compiler/">Next &raquo;</a><li>
</ul>
