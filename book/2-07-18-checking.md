<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Checking Rules</li>
</ol>

## Exercise 2.7.18

# Checking Rules


A bad rule can make `with-rewrites` misbehave in two ways that are easy to spot from the rule alone.  A template can use a pattern variable that its pattern never binds, so `fill-template` would put `nil` there.  And a rule can produce something its own pattern matches again, like `((+ ?a ?b) (+ ?b ?a))`, which swaps the arguments of every sum forever, since `rewrite` applies rules until none match.  Both can be checked at macroexpansion time, before any code is rewritten.

The second check, matching a rule's pattern against its own template, finds the commonest kind of loop, though not every kind: two rules can undo each other, and a rule can grow a form that another rule then shrinks.  Deciding in general whether a set of rewrite rules always stops is undecidable, so a check can only catch the cases it knows.

Add to the end of `rewrite.lisp`:

```lisp
(defun pattern-variables (tree)
  "Return the pattern variables in TREE."
  (cond ((pattern-variable-p tree) (list tree))
        ((atom tree) '())
        (t (union (pattern-variables (car tree)) (pattern-variables (cdr tree))))))

(defun check-rules (rules)
  "Signal an error if a rule's template uses a variable its pattern doesn't
bind, or if its pattern matches its own template."
  (dolist (rule rules)
    (destructuring-bind (pattern template) rule
      (let ((unbound (set-difference (pattern-variables template)
                                     (pattern-variables pattern))))
        (when unbound
          (error "The rule ~S uses ~{~S~^, ~}, which its pattern doesn't bind."
                 rule unbound)))
      (when (nth-value 1 (match-pattern pattern template))
        (error "The rule ~S would rewrite its own result forever." rule)))))
```

Replace `with-rewrites` in `rewrite.lisp` with:

```lisp
(defmacro with-rewrites ((&rest rules) &body body)
  "Check RULES, rewrite BODY with them, each (pattern template), at
macroexpansion time, and run the result."
  (check-rules rules)
  `(progn ,@(rewrite body rules)))
```

### In the REPL

```lisp
(load "rewrite.lisp")

(macroexpand-1 '(with-rewrites (((+ ?x 0) ?y))
                  (+ a 0)))

(macroexpand-1 '(with-rewrites (((+ ?a ?b) (+ ?b ?a)))
                  (+ 1 2)))

(macroexpand-1 '(with-rewrites ((?x (+ ?x 0)))
                  volume))

(macroexpand-1 '(with-rewrites (((* ?x (+ ?y ?z)) (+ (* ?x ?y) (* ?x ?z))))
                  (* mass (+ fuel cargo))))
```

### What You Should See

```lisp
* (load "rewrite.lisp")
T

* (macroexpand-1 '(with-rewrites (((+ ?x 0) ?y))
                    (+ a 0)))
;; Error (SIMPLE-ERROR): The rule ((+ ?X 0) ?Y) uses ?Y, which its pattern doesn't bind.

* (macroexpand-1 '(with-rewrites (((+ ?a ?b) (+ ?b ?a)))
                    (+ 1 2)))
;; Error (SIMPLE-ERROR): The rule ((+ ?A ?B) (+ ?B ?A)) would rewrite its own result forever.

* (macroexpand-1 '(with-rewrites ((?x (+ ?x 0)))
                    volume))
;; Error (SIMPLE-ERROR): The rule (?X (+ ?X 0)) would rewrite its own result forever.

* (macroexpand-1 '(with-rewrites (((* ?x (+ ?y ?z)) (+ (* ?x ?y) (* ?x ?z))))
                    (* mass (+ fuel cargo))))
(PROGN (+ (* MASS FUEL) (* MASS CARGO)))
T
```

The first rule uses `?y`, which its pattern doesn't bind, and the macro refuses it, naming the variable.  The second and third rules would loop: swapping the arguments of a sum produces another sum, and wrapping anything in `(+ ... 0)` produces something `?x` matches again.  Without the check, `with-rewrites` would run until it ran out of stack, at compile time, with no hint of which rule was to blame.  With it, each is refused with an error that names the rule.

The last rule passes, and distributes a product over a sum, which is a real algebraic law, so the expansion is the multiplied-out formula.  It's still a rule that duplicates `?x`, so `mass` is computed twice, which is the purity caveat from the last exercise again; here `mass` is a variable, so it's harmless.

Rules are data, and checking data is what every language in Part Two has done at macroexpansion time.  What's different here is that the data is about code, so the check is a small piece of static analysis of a program transformation, which is the kind of reasoning compiler writers do about their optimizations, done here in a dozen lines.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-17-rewriting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-19-costs/">Next &raquo;</a><li>
</ul>
