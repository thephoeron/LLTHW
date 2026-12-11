<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-conditionals/">Conditionals</a></li>
  <li class="active">TYPECASE and ETYPECASE</li>
</ol>

## Exercise 1.15.15

# TYPECASE and ETYPECASE

`typecase` is `case` for types.  Each clause starts with a *type specifier* instead of a key, and `typecase` evaluates the body of the first clause whose type the value belongs to, as if by `typep`.  Like `case`, it has an error-signalling version, `etypecase`, and a correctable one, `ctypecase`.

### In the REPL

```lisp
(defun describe-thing (x)
  (typecase x
    (integer :integer)
    (number :some-other-number)
    (string :string)
    (list :list)
    (symbol :symbol)
    (t :something-else)))

(describe-thing 42)

(describe-thing 1/2)

(describe-thing "Gilead")

(describe-thing 'gilead)

(describe-thing nil)

(describe-thing #\G)

(typecase nil
  (symbol :symbol)
  (list :list))

(etypecase 2.5
  (integer :integer)
  (string :string))
```

### What You Should See

```lisp
* (defun describe-thing (x)
    (typecase x
      (integer :integer)
      (number :some-other-number)
      (string :string)
      (list :list)
      (symbol :symbol)
      (t :something-else)))
DESCRIBE-THING

* (describe-thing 42)
:INTEGER

* (describe-thing 1/2)
:SOME-OTHER-NUMBER

* (describe-thing "Gilead")
:STRING

* (describe-thing 'gilead)
:SYMBOL

* (describe-thing nil)
:LIST

* (describe-thing #\G)
:SOMETHING-ELSE

* (typecase nil
    (symbol :symbol)
    (list :list))
:SYMBOL

* (etypecase 2.5
    (integer :integer)
    (string :string))
;; Error (TYPE-ERROR): 2.5 fell through ETYPECASE expression. Wanted one of (INTEGER STRING).
```

Clause order matters even more here than it did for `cond`, because types overlap.  Every integer is a number, so the `integer` clause must come before the `number` clause, or it would never be reached; `1/2` is a number but not an integer, so it falls through to the second clause.  The final `t` clause works because every object is of type `t`.

`nil` is the classic overlap.  It's a symbol and a list at the same time, so the answer depends entirely on which clause comes first: `describe-thing` checks `list` before `symbol` and says `:LIST`, and the `typecase` after it checks `symbol` first and says `:SYMBOL`.  Neither is wrong.  When you write a `typecase` that might meet `nil`, decide which answer you want and order the clauses to get it.

`etypecase` signals a `type-error` when no clause matches, listing the types it wanted.  It's an excellent way to write a function that handles several types and refuses all others, and Part Two will show you a more powerful one: generic functions, which choose a method by the types of all their arguments.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-14-case/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-16-conditional-macros/">Next &raquo;</a><li>
</ul>
