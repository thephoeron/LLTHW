<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Capstone: Standing Orders</li>
</ol>

## Exercise 2.30.19

# Capstone: Standing Orders


This is the capstone of Challenge Three, and of the project's code.  Every ship has *standing orders*, the rules that hold until the captain changes them, and the watch bill's are scattered across its parameters: `*stations*`, `*minimum-ranks*`, `*rest*` and `*fatigue-limit*`.  The goal is a language for them, a macro called `standing-orders`, in a new file called `standing-orders.lisp` that comes right after `order-log` in `watch-bill.asd`:

```lisp
(standing-orders
  (station bridge :needs :pilot :minimum-rank corporal)
  (station engines :needs :engineer)
  (rest 1)
  (fatigue 8))
```

* Each `station` clause names a station, the qualification it `:needs`, and, if it has one, its `:minimum-rank`; together, in order, they replace `*stations*` and `*minimum-ranks*`, so a station without a minimum rank has none.
* A `rest` clause sets `*rest*`, and a `fatigue` clause sets `*fatigue-limit*`; each is optional, and the parameter keeps its value when it's left out.
* A `standing-orders` form returns `T`.
* And it's checked at macroexpansion time, like every language in Part Two: it signals an error, before anything is set, for an order that isn't one of the three, a station named by anything but a symbol, a station given twice, a qualification or a rank that isn't one, by the types of Exercise 2.30.3, a rest or fatigue that isn't a single positive whole number, and orders with no station at all.

The checks test the effects of your standing orders through the rest of the project, `standing-candidates` and `plan-day` included, and its refusals with `macroexpand-1`, which is where a mistake should be found.

Create `standing-orders.lisp`:

```lisp
(in-package :watch-bill)
```

Add the component `standing-orders` to `watch-bill.asd`, after `order-log`.

Add to the exports in `package.lisp`:

```lisp
#:standing-orders #:station #:fatigue
```

Add to the end of `checks.lisp`:

```lisp
(defun refused-p (form)
  "Return :REFUSED if expanding FORM signals an error, and :ACCEPTED if it doesn't."
  (handler-case (progn (macroexpand-1 form) :accepted)
    (error () :refused)))

(defparameter *standing-orders-checks*
  '(((standing-orders (station bridge :needs :pilot :minimum-rank corporal)
                      (station engines :needs :engineer))
     . t)
    (*stations* . ((bridge :pilot) (engines :engineer)))
    (*minimum-ranks* . ((bridge . corporal)))
    ((standing-candidates 'bridge) . (carmen rasczak))
    ((progn (standing-orders (station bridge :needs :pilot)
                             (station engines :needs :engineer)
                             (station sick-bay :needs :medic)
                             (rest 1)
                             (fatigue 12))
            (list *rest* *fatigue-limit* (length *stations*) *minimum-ranks*))
     . (1 12 3 nil))
    ((valid-bill-p (plan-day)) . t)
    ((refused-p '(standing-orders (station bridge :needs :pilot))) . :accepted)
    ((refused-p '(standing-orders (station bridge :needs :piloting))) . :refused)
    ((refused-p '(standing-orders (station bridge :needs :pilot :minimum-rank admiral))) . :refused)
    ((refused-p '(standing-orders (station "bridge" :needs :pilot))) . :refused)
    ((refused-p '(standing-orders (station bridge :needs :pilot) (station bridge :needs :pilot))) . :refused)
    ((refused-p '(standing-orders (station bridge :needs :pilot) (rest 0))) . :refused)
    ((refused-p '(standing-orders (station bridge :needs :pilot) (fatigue 8 12))) . :refused)
    ((refused-p '(standing-orders (station bridge :needs :pilot) (curfew 22))) . :refused)
    ((refused-p '(standing-orders (fatigue 8))) . :refused)
    ((standing-orders (station bridge :needs :pilot)
                      (station engines :needs :engineer)
                      (rest 1)
                      (fatigue 8))
     . t)))
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(load (asdf:system-relative-pathname "watch-bill" "checks.lisp"))

(run-checks *standing-orders-checks*)

(macroexpand-1 '(standing-orders (station bridge :needs :pilot :minimum-rank corporal) (fatigue 12)))
```

### What You Should See

Before you've written `standing-orders`, the checks stop at the first one.  Lisp evaluates it as a call to a function, `standing-orders`, and evaluates its arguments first, starting with `(station bridge ...)`, also a function call, whose own first argument, `bridge`, is a variable with no value; the expansion, at the end, is the form itself, unexpanded, since it isn't a macro yet:

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (load (asdf:system-relative-pathname "watch-bill" "checks.lisp"))
T

* (run-checks *standing-orders-checks*)
;; Error (UNBOUND-VARIABLE): The variable BRIDGE is unbound.

* (macroexpand-1 '(standing-orders (station bridge :needs :pilot :minimum-rank corporal) (fatigue 12)))
(STANDING-ORDERS (STATION BRIDGE :NEEDS :PILOT :MINIMUM-RANK CORPORAL)
 (FATIGUE 12))
NIL
```

When your `standing-orders` is finished, you should see this:

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (load (asdf:system-relative-pathname "watch-bill" "checks.lisp"))
T

* (run-checks *standing-orders-checks*)
NIL

* (macroexpand-1 '(standing-orders (station bridge :needs :pilot :minimum-rank corporal) (fatigue 12)))
(PROGN
 (SETF *STATIONS* '((BRIDGE :PILOT))
       *MINIMUM-RANKS* '((BRIDGE . CORPORAL)))
 (SETF *FATIGUE-LIMIT* 12)
 T)
T
```

Every check passed, and the expansion shows how mine works: it sets the station parameters from the `station` clauses, together, and each other parameter its clause names, then returns `T`; your expansion may look different and pass the same checks.  The check that orders a sick bay as well, with a fatigue limit of twelve hours, plans a valid day with three stations, which takes the medics, Ace and Flores, at the sick bay, and leaves the engines to Jelal and Shujumi.  The last check restores the ship's usual orders, so the checks leave the ship as they found it.

The usual mistakes are setting the parameters before checking every clause, which a refusal check can't see but your ship would, forgetting to reset `*minimum-ranks*` when no station has a minimum rank, which the fifth check catches, and checking at run time instead of at expansion, which `refused-p` catches, since it never evaluates the expansion.

### Your Own Schedule

Design a language for your schedule's standing rules, write its checks, effects and refusals both, and implement it until `run-checks` returns `NIL`.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-18-fast/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-20-packaging/">Next &raquo;</a><li>
</ul>
