<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Storing Code</li>
</ol>

## Exercise 2.13.10

# Storing Code


A description, like `(:interest 10)` in the last exercise, is a tiny language, and Lisp can take the idea all the way: store code itself, as forms, and evaluate it when it's needed.  The company could keep its rules for charging labourers as Lisp forms in a file, to be changed without changing the program.  That's powerful, and it's also exactly the danger of Exercise 2.13.3: code read from a file can do anything, if it's evaluated as it is.

The safe way is to treat stored code as data until it has been checked: walk the form, and accept it only if every operator in it is on a list of allowed operators, and every variable is one the rule is meant to see.  Then compile it into a function of those variables, with no access to anything else.

### In the REPL

```lisp
(defparameter *allowed* '(+ - * / round min max if < > <= >= = and or)
  "The operators a stored rule may use.")

(defun check-rule (form variables)
  "Signal an error unless FORM uses only *ALLOWED* operators, numbers and VARIABLES."
  (cond ((numberp form) t)
        ((symbolp form)
         (or (member form variables)
             (error "The rule uses ~S, which isn't one of its variables." form)))
        ((and (consp form) (member (first form) *allowed*))
         (every (lambda (argument) (check-rule argument variables)) (rest form)))
        (t (error "The rule uses ~S, which isn't allowed." (if (consp form) (first form) form)))))

(defun compile-rule (form)
  "Check FORM, a rule over DEBT and MONTHS, and return it as a compiled function of those two."
  (check-rule form '(debt months))
  (compile nil `(lambda (debt months)
                  (declare (ignorable debt months))
                  ,form)))

(defparameter *rules*
  (let ((package *package*))
    (with-standard-io-syntax
      (let ((*read-eval* nil)
            (*package* package))
        (read-from-string "((round (* debt (+ 100 (* 5 months))) 100)
                           (min (* debt 2) (+ debt (* 10 months)))
                           (progn (delete-file \"ledger.sexp\") 0)
                           (+ debt bonus))")))))

(funcall (compile-rule (first *rules*)) 100 12)

(funcall (compile-rule (second *rules*)) 100 12)

(compile-rule (third *rules*))

(compile-rule (fourth *rules*))
```

### What You Should See

```lisp
* (defparameter *allowed* '(+ - * / round min max if < > <= >= = and or)
    "The operators a stored rule may use.")
*ALLOWED*

* (defun check-rule (form variables)
    "Signal an error unless FORM uses only *ALLOWED* operators, numbers and VARIABLES."
    (cond ((numberp form) t)
          ((symbolp form)
           (or (member form variables)
               (error "The rule uses ~S, which isn't one of its variables." form)))
          ((and (consp form) (member (first form) *allowed*))
           (every (lambda (argument) (check-rule argument variables)) (rest form)))
          (t (error "The rule uses ~S, which isn't allowed." (if (consp form) (first form) form)))))
CHECK-RULE

* (defun compile-rule (form)
    "Check FORM, a rule over DEBT and MONTHS, and return it as a compiled function of those two."
    (check-rule form '(debt months))
    (compile nil `(lambda (debt months)
                    (declare (ignorable debt months))
                    ,form)))
COMPILE-RULE

* (defparameter *rules*
    (let ((package *package*))
      (with-standard-io-syntax
        (let ((*read-eval* nil)
              (*package* package))
          (read-from-string "((round (* debt (+ 100 (* 5 months))) 100)
                           (min (* debt 2) (+ debt (* 10 months)))
                           (progn (delete-file \"ledger.sexp\") 0)
                           (+ debt bonus))")))))
*RULES*

* (funcall (compile-rule (first *rules*)) 100 12)
160
0

* (funcall (compile-rule (second *rules*)) 100 12)
200

* (compile-rule (third *rules*))
;; Error (SIMPLE-ERROR): The rule uses PROGN, which isn't allowed.

* (compile-rule (fourth *rules*))
;; Error (SIMPLE-ERROR): The rule uses BONUS, which isn't one of its variables.
```

The two honest rules passed the check and ran as compiled functions.  The third rule would have deleted a file if it had been evaluated, and `check-rule` refused it, because `progn` and `delete-file` aren't on the list; the fourth was refused because it names a variable, `bonus`, that rules don't have.  Nothing in the refused rules ran.

The list is an *allow list*: it names what's permitted, and everything else is refused, including operators no one thought of, which is far safer than a list of forbidden operators, which would have to anticipate every danger.  The rules are read with `*read-eval*` off, as in Exercise 2.13.3, so reading can't run anything either, and in the current package rather than the standard one, `common-lisp-user`, which `with-standard-io-syntax` would choose, so that `debt` in a rule is the same symbol as `debt` in `compile-rule`; and the rules are compiled into functions that can see only `debt` and `months`.  This is the core of secure programming with stored code: treat it as untrusted data, check it against a description of what's allowed, and only then let it run.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-09-cannot-store/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-11-saving-image/">Next &raquo;</a><li>
</ul>
