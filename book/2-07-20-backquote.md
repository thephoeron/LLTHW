<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Backquote, Implemented</li>
</ol>

## Extra Credit Exercise 2.7.20

# Backquote, Implemented


Backquote is a reader macro: the reader turns `` `(a ,b ,@c) `` into some code that builds the list when it's evaluated.  What code is up to the implementation, because the Standard only says what the result must be, not how it's built (CLHS 2.4.6), and SBCL, for example, reads backquote into special forms of its own.  Writing backquote yourself, as an ordinary macro, shows that there's no magic in it: just `list`, `cons` and `append`.

`quasi` takes a template in which `(unquote form)` marks a form to evaluate and `(unquote-splicing form)` marks one whose value is spliced in, and expands into the code that builds the result.  It doesn't handle nested templates, which are where real implementations spend most of their effort.

### In the REPL

```lisp
(defun quasi-expand (template)
  "Return code that builds TEMPLATE, with UNQUOTE and UNQUOTE-SPLICING evaluated."
  (cond ((atom template) `',template)
        ((eq (first template) 'unquote) (second template))
        (t `(append ,@(loop for part in template
                            collect (if (and (consp part) (eq (first part) 'unquote-splicing))
                                        (second part)
                                        `(list ,(quasi-expand part))))))))

(defmacro quasi (template)
  "Build TEMPLATE, evaluating its UNQUOTE and UNQUOTE-SPLICING forms."
  (quasi-expand template))

(quasi-expand '(a (unquote b) (unquote-splicing c) d))

(let ((b 2) (c '(3 4)))
  (quasi (a (unquote b) (unquote-splicing c) d)))

(let ((name 'lazarus) (ages '(2000 2001)))
  (quasi (traveller (name (unquote name)) (ages (unquote-splicing ages)))))

(let ((b 2) (c '(3 4)))
  `(a ,b ,@c d))

(read-from-string "`(a ,b ,@c d)")
```

### What You Should See

```lisp
* (defun quasi-expand (template)
    "Return code that builds TEMPLATE, with UNQUOTE and UNQUOTE-SPLICING evaluated."
    (cond ((atom template) `',template)
          ((eq (first template) 'unquote) (second template))
          (t `(append ,@(loop for part in template
                              collect (if (and (consp part) (eq (first part) 'unquote-splicing))
                                          (second part)
                                          `(list ,(quasi-expand part))))))))
QUASI-EXPAND

* (defmacro quasi (template)
    "Build TEMPLATE, evaluating its UNQUOTE and UNQUOTE-SPLICING forms."
    (quasi-expand template))
QUASI

* (quasi-expand '(a (unquote b) (unquote-splicing c) d))
(APPEND (LIST 'A) (LIST B) C (LIST 'D))

* (let ((b 2) (c '(3 4)))
    (quasi (a (unquote b) (unquote-splicing c) d)))
(A 2 3 4 D)

* (let ((name 'lazarus) (ages '(2000 2001)))
    (quasi (traveller (name (unquote name)) (ages (unquote-splicing ages)))))
(TRAVELLER (NAME LAZARUS) (AGES 2000 2001))

* (let ((b 2) (c '(3 4)))
    `(a ,b ,@c d))
(A 2 3 4 D)

* (read-from-string "`(a ,b ,@c d)")
`(A ,B ,@C D)
13
```

`quasi-expand` turns each element of a template into a list to append: a constant becomes a one-element list of the quoted constant, an `unquote` becomes a one-element list of the form's value, and an `unquote-splicing` contributes its value directly, so `append` splices it in.  The expansion is plain Lisp, and `quasi` builds the same list as the backquote that follows it, nested templates and all, as long as they don't nest another `quasi`.

The last form reads backquote syntax without evaluating it, and shows what SBCL's reader made of it: a form using SBCL's own `quasiquote` operator, printed back as backquote syntax by SBCL's printer.  Another implementation might read it into calls to `list` and `append`, as `quasi` does, and might print it that way too.  That's why a macro mustn't depend on the forms backquote reads into, as the style guide in Exercise 1.1.7 says, and why libraries that need to walk backquoted code use a portable implementation, like fare-quasiquote.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-21-compile-time/">Next &raquo;</a><li>
</ul>
