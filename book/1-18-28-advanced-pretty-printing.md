<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Advanced Pretty-Printing</li>
</ol>

## Extra Credit Exercise 1.18.28

# Advanced Pretty-Printing

Exercise 1.18.25 showed you logical blocks, the linear conditional newline `~_`, and block indentation with `~I`.  The pretty printer has more kinds of conditional newline, a second kind of indentation, tabulation of its own, and a few functions designed to be called with `~/` from Exercise 1.18.24.  This exercise builds on those two exercises; as before, every example binds `*print-pretty*` and `*print-right-margin*`, so the output is the same in every Lisp.

* `~_` is a *linear* newline: it breaks if the whole block doesn't fit on one line.
* `~:_` is a *fill* newline: it breaks only if the next section won't fit on the current line, filling each line as full as it can, like a paragraph.
* `~@_` is a *miser* newline: it breaks only when the block is being printed in miser style, which the pretty printer uses for a block that starts close to the right margin, within `*print-miser-width*` columns of it.
* `~:@_` is a *mandatory* newline: it always breaks, and it forces every linear newline in the same block to break too.

### In the REPL

```lisp
(let ((*print-pretty* t)
      (*print-right-margin* 30))
  (format nil "~:<~A ~:_~A ~:_~A ~:_~A ~:_~A~:>"
          '(dak rog penny-and-capek earth home)))

(let ((*print-pretty* t)
      (*print-right-margin* 30))
  (format nil "~:<~A ~_~A ~:@_~A~:>" '(dak rog earth)))

(let ((*print-pretty* t)
      (*print-right-margin* 30))
  (format nil "~:<~A ~:I~_~A ~_~A~:>" '(doubles lorenzo-smythe john-bonforte)))

(let ((*print-pretty* t)
      (*print-right-margin* 24))
  (format nil "~<~A ~A ~A ~A ~A ~A ~A~:@>"
          '(dak and rog could fly across space)))
```

### What You Should See

```lisp
* (let ((*print-pretty* t)
        (*print-right-margin* 30))
    (format nil "~:<~A ~:_~A ~:_~A ~:_~A ~:_~A~:>"
            '(dak rog penny-and-capek earth home)))
"(DAK ROG PENNY-AND-CAPEK
 EARTH HOME)"

* (let ((*print-pretty* t)
        (*print-right-margin* 30))
    (format nil "~:<~A ~_~A ~:@_~A~:>" '(dak rog earth)))
"(DAK
 ROG
 EARTH)"

* (let ((*print-pretty* t)
        (*print-right-margin* 30))
    (format nil "~:<~A ~:I~_~A ~_~A~:>" '(doubles lorenzo-smythe john-bonforte)))
"(DOUBLES
         LORENZO-SMYTHE
         JOHN-BONFORTE)"

* (let ((*print-pretty* t)
        (*print-right-margin* 24))
    (format nil "~<~A ~A ~A ~A ~A ~A ~A~:@>"
            '(dak and rog could fly across space)))
"DAK AND ROG COULD FLY
ACROSS SPACE"
```

The first form fills: each line holds as many names as fit in thirty columns.  The second has a mandatory newline, so the block can't fit on one line, and the linear newline before it breaks too.  The third uses `~:I`, which sets the indentation relative to where the output is *now*, rather than to the start of the block, so the lines after the break line up where the second word would have started if the line hadn't broken.

The last form ends its logical block with `~:@>` instead of `~:>`.  That inserts a fill newline after every group of spaces in the body, so a plain sentence is filled into lines, like a paragraph, without your writing a single `~:_`.

### In the REPL

```lisp
(let ((*print-pretty* t)
      (*print-right-margin* 30))
  (format nil "~/pprint-fill/" '(dak rog penny-and-capek earth home)))

(let ((*print-pretty* t)
      (*print-right-margin* 30))
  (format nil "~:/pprint-linear/" '(dak rog penny-and-capek earth home)))

(let ((*print-pretty* t)
      (*print-right-margin* 40))
  (format nil "~8:/pprint-tabular/" '(dak rog penny-and-capek earth home)))

(let ((*print-pretty* t)
      (*print-right-margin* 40))
  (format nil "~:<~A~12:T~A~:@_~A~12:T~A~:>" '(name ship dak penny-and-capek)))
```

### What You Should See

```lisp
* (let ((*print-pretty* t)
        (*print-right-margin* 30))
    (format nil "~/pprint-fill/" '(dak rog penny-and-capek earth home)))
"DAK ROG PENNY-AND-CAPEK EARTH
HOME"

* (let ((*print-pretty* t)
        (*print-right-margin* 30))
    (format nil "~:/pprint-linear/" '(dak rog penny-and-capek earth home)))
"(DAK
 ROG
 PENNY-AND-CAPEK
 EARTH
 HOME)"

* (let ((*print-pretty* t)
        (*print-right-margin* 40))
    (format nil "~8:/pprint-tabular/" '(dak rog penny-and-capek earth home)))
"(DAK     ROG     PENNY-AND-CAPEK EARTH
 HOME)"

* (let ((*print-pretty* t)
        (*print-right-margin* 40))
    (format nil "~:<~A~12:T~A~:@_~A~12:T~A~:>" '(name ship dak penny-and-capek)))
"(NAME        SHIP
 DAK         PENNY-AND-CAPEK)"
```

`pprint-fill`, `pprint-linear` and `pprint-tabular` print a list as a logical block, with fill or linear newlines between its elements, or in columns.  Because they're in the `COMMON-LISP` package, which `COMMON-LISP-USER` uses, `~/` finds them without a package prefix.  The colon modifier tells each of them to print parentheses around the list, and `pprint-tabular` takes a prefix parameter: the width of each column.

The last form uses `~:T`, tabulation within a logical block: `~12:T` moves to column 12, counting from the start of the block rather than from the start of the line, so the table stays lined up wherever the block begins.

One rule from Exercise 1.18.17 still applies: these directives can't be mixed with the justification directive `~<...~>` in the same control string.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-27-format-style/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-00-conditions/">Next &raquo;</a><li>
</ul>
