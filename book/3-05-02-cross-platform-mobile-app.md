<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-05-00-mobile/">Native Mobile Applications</a></li>
  <li class="active">A Cross-Platform Mobile App, for iOS and Android</li>
</ol>

## Project 3.5.2

# A Cross-Platform Mobile App, for iOS and Android

<!-- Stages 1 and 2 were replayed on 2026-12-31 on Ubuntu 24.04: Stage 1 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, and with ECL 26.5.5, built from source; Stage 2 with LQML at commit ed0d734, built against ECL 26.5.5 and Ubuntu's Qt 6.4.2, under Xvfb, each against a snapshot of the projects as they stand at the end of that stage, with an empty ASDF cache.  The bridge in Stage 5 was replayed on SBCL the same day.  Nothing else in Stages 3 to 7 has been run: the Android and iOS steps, the Kotlin and Swift code, and everything that needs LispWorks for Android Runtime or LispWorks for iOS Runtime were written from the official documentation of each tool, which each TODO(verify) names, and need to be tried on an emulator, the iOS Simulator and real phones.  Object addresses, and the dots that Quicklisp prints while it loads, will be different on your computer. -->

In *The Rolling Stones*, the Stone family buys a ship and sets out from Luna City to see the Solar System, and the twins, Castor and Pollux, take a cargo of second-hand bicycles with them, to sell on Mars at a profit.  The ship has a mass budget, and everything that the twins take has to fit in it, so the trip is an exercise in bookkeeping as much as in trade.  In this Project, you'll write the twins' ledger: the goods that they carry, what each cost and weighs, what each sells for at each stop, and how much of the mass budget is left.

The ledger is small on purpose.  The interesting part is where it runs: on both kinds of phone, twice.  First you'll write its core, all of its logic, as plain Common Lisp, with tests that run on the desktop.  Then you'll give it an interface in QML with LQML, and run it on the desktop, on Android, and on iOS, with ECL underneath.  Then you'll deliver the same core as a library with the LispWorks runtimes, and give it a native interface on each platform, in Kotlin and in Swift.  The core never changes.

### Requirements

* The Stone twins' ledger: the goods that they carry, what each cost and weighs, what each sells for and where, and the ship's mass budget, which limits what they can carry
* All of the business logic in one portable core of Common Lisp, with tests that run on SBCL and ECL on the desktop
* Storage on the phone, in each platform's own place for an app's data
* An app that runs on Android and on iOS, from the same core, on each of the two paths: ECL and LQML with a QML interface, and the LispWorks runtimes with a native interface
* Ready to publish: signed, with an icon, and with each path's licence obligations met

### Tools

* Open source: **ECL** 26.5.5 (LGPL-2.1 or later), for the desktop and cross-compiled for each phone; **LQML** (BSD Zero Clause), with **Qt** 6 (LGPL), including Qt for Android and Qt for iOS; **FiveAM** (BSD), for the core's tests, which also run on SBCL.
* Commercial: **LispWorks** 8.1, with **LispWorks for Android Runtime** and **LispWorks for iOS Runtime**.
* Each platform's own tools: the **Android SDK** and **NDK**, with **Android Studio**, a JDK and Gradle, on Linux, macOS or Windows; and **Xcode** on macOS, with an Apple developer account for running on a phone and publishing.

The two paths don't need the same computer.  ECL and LQML build for Android on Linux or macOS, and for iOS on macOS only.  LispWorks for Android Runtime delivers from an ARM image, which runs on an ARM Linux computer, or through the QEMU emulator on an x86 Linux computer or a Mac, and it also comes as an x86-64 image for Linux, for the Android Emulator; LispWorks for iOS Runtime delivers on a Mac.  Android Studio itself runs on all three desktop platforms, and Xcode only on macOS, so if you want to build every app in this Project, you'll need a Mac.

You'll keep the core, and the bridge that Stage 5 adds, in `~/common-lisp/`.  That's a folder that ASDF searches by default, whether Quicklisp is loaded or not, and that matters here: LQML's own executable, and the ECL that cross-compiles for a phone, load ASDF without Quicklisp.

### Building It

#### Stage 1: The Core

The ledger's core is a library with nothing in it but the ledger: classes for the ledger and its goods, functions that buy and sell and work out the profit, conditions for what the ledger won't allow, and two functions that save it to a file and load it back.  It doesn't know what a phone is, or what an interface is; everything that it returns is a number, a string or a list.  That's the whole trick of this chapter.  An interface written in QML, Kotlin, Swift or HTML can show numbers, strings and lists, so it can show the ledger, and since the core is plain Common Lisp, you can test all of it on the desktop, where a test takes a fraction of a second, instead of on a phone, where installing the app alone takes much longer.

##### In the File

Make a folder called `stone-ledger` in `~/common-lisp/`, with folders called `src` and `tests` inside it, and create `stone-ledger.asd`:

```lisp
;;;; stone-ledger.asd

(asdf:defsystem "stone-ledger"
  :description "The Stone twins' trading ledger, with no interface of its own."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "ledger")
                             (:file "storage"))))
  :in-order-to ((test-op (test-op "stone-ledger/tests"))))

(asdf:defsystem "stone-ledger/tests"
  :description "Tests for the ledger, which run on any Common Lisp."
  :depends-on ("stone-ledger" "fiveam")
  :components ((:module "tests"
                :components ((:file "ledger"))))
  :perform (test-op (op c)
             (uiop:symbol-call :fiveam :run! :stone-ledger)))
```

The tests are a system of their own, as in Chapter 3.4, so that an app that uses the ledger doesn't have to load FiveAM.

Create `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:stone-ledger
  (:use #:cl)
  (:export #:ledger #:make-ledger #:ledger-cash #:ledger-mass-limit
           #:ledger-goods #:find-good
           #:good #:good-name #:good-quantity #:good-unit-mass
           #:good-unit-cost #:good-prices #:price-at
           #:*markets*
           #:buy #:sell #:set-price
           #:cargo-mass #:mass-left #:profit-at #:best-market
           #:ledger-error #:over-mass #:short-of-cash #:short-of-stock
           #:summary #:goods-rows
           #:save-ledger #:load-ledger))
```

Create `src/ledger.lisp`:

```lisp
;;;; src/ledger.lisp

(in-package #:stone-ledger)

;;; The ledger knows nothing about phones or interfaces.  Every
;;; function returns plain Lisp data, numbers, strings and lists, which
;;; any interface can show, whatever language it's written in.

(defparameter *markets* '("Luna City" "Mars" "the asteroids")
  "The places where the twins can sell, in the order the ship reaches them.")

(defclass good ()
  ((name :initarg :name
         :reader good-name
         :documentation "What the good is called, such as \"bicycle\".")
   (quantity :initarg :quantity
             :initform 0
             :accessor good-quantity
             :documentation "How many the twins carry.")
   (unit-mass :initarg :unit-mass
              :reader good-unit-mass
              :documentation "The mass of one, in kilograms.")
   (unit-cost :initarg :unit-cost
              :accessor good-unit-cost
              :documentation "What one cost the twins, on average.")
   (prices :initarg :prices
           :initform '()
           :accessor good-prices
           :documentation "What one sells for, as an alist of market names
and prices."))
  (:documentation "A kind of goods that the twins carry."))

(defclass ledger ()
  ((cash :initarg :cash
         :initform 0
         :accessor ledger-cash
         :documentation "The twins' money, in whole units.")
   (mass-limit :initarg :mass-limit
               :initform 500
               :reader ledger-mass-limit
               :documentation "How much cargo the ship allows them, in kilograms.")
   (goods :initform '()
          :accessor ledger-goods
          :documentation "The goods they carry, newest first."))
  (:documentation "The Stone twins' trading ledger."))

(defun make-ledger (&key (cash 0) (mass-limit 500))
  "Return an empty ledger with CASH and a cargo allowance of MASS-LIMIT kilograms."
  (make-instance 'ledger :cash cash :mass-limit mass-limit))

(define-condition ledger-error (error)
  ()
  (:documentation "Something the ledger won't allow."))

(define-condition over-mass (ledger-error)
  ((needed :initarg :needed :reader needed)
   (left :initarg :left :reader left))
  (:report (lambda (condition stream)
             (format stream "That needs ~,1F kg, and only ~,1F kg is left."
                     (needed condition) (left condition))))
  (:documentation "Buying would take the cargo over its mass limit."))

(define-condition short-of-cash (ledger-error)
  ((needed :initarg :needed :reader needed)
   (cash :initarg :cash :reader cash))
  (:report (lambda (condition stream)
             (format stream "That costs ~D, and there's only ~D."
                     (needed condition) (cash condition))))
  (:documentation "Buying would cost more than the twins have."))

(define-condition short-of-stock (ledger-error)
  ((name :initarg :name :reader stock-name)
   (wanted :initarg :wanted :reader wanted)
   (held :initarg :held :reader held))
  (:report (lambda (condition stream)
             (format stream "There ~:[are~;is~] only ~D ~A to sell, not ~D."
                     (= 1 (held condition)) (held condition)
                     (stock-name condition) (wanted condition))))
  (:documentation "Selling more than the twins carry."))

(defun find-good (ledger name)
  "Return the good called NAME in LEDGER, or NIL."
  (find name (ledger-goods ledger) :key #'good-name :test #'string-equal))

(defun cargo-mass (ledger)
  "Return the mass of everything in LEDGER, in kilograms."
  (loop for good in (ledger-goods ledger)
        sum (* (good-quantity good) (good-unit-mass good))))

(defun mass-left (ledger)
  "Return how many more kilograms the twins may carry."
  (- (ledger-mass-limit ledger) (cargo-mass ledger)))

(defun buy (ledger name quantity unit-cost &key unit-mass)
  "Buy QUANTITY of the good called NAME at UNIT-COST each, and return the
good.  A good that's new to the ledger needs its UNIT-MASS."
  (check-type quantity (integer 1))
  (check-type unit-cost (integer 0))
  (let* ((good (find-good ledger name))
         (mass (* quantity (if good (good-unit-mass good) unit-mass)))
         (cost (* quantity unit-cost)))
    (unless (or good unit-mass)
      (error "A new good needs its unit mass."))
    (when (> mass (mass-left ledger))
      (error 'over-mass :needed mass :left (mass-left ledger)))
    (when (> cost (ledger-cash ledger))
      (error 'short-of-cash :needed cost :cash (ledger-cash ledger)))
    (unless good
      (setf good (make-instance 'good :name name :unit-mass unit-mass
                                      :unit-cost unit-cost))
      (push good (ledger-goods ledger)))
    (let ((held (good-quantity good)))
      (setf (good-unit-cost good) (round (+ (* held (good-unit-cost good)) cost)
                                         (+ held quantity))
            (good-quantity good) (+ held quantity)))
    (decf (ledger-cash ledger) cost)
    good))

(defun sell (ledger name quantity unit-price)
  "Sell QUANTITY of the good called NAME at UNIT-PRICE each, and return the
money taken."
  (check-type quantity (integer 1))
  (let ((good (find-good ledger name)))
    (when (or (null good) (> quantity (good-quantity good)))
      (error 'short-of-stock :name name :wanted quantity
                             :held (if good (good-quantity good) 0)))
    (decf (good-quantity good) quantity)
    (when (zerop (good-quantity good))
      (setf (ledger-goods ledger) (remove good (ledger-goods ledger))))
    (incf (ledger-cash ledger) (* quantity unit-price))
    (* quantity unit-price)))

(defun set-price (ledger name market price)
  "Record that the good called NAME sells for PRICE at MARKET."
  (let ((good (find-good ledger name)))
    (unless good
      (error 'short-of-stock :name name :wanted 1 :held 0))
    (setf (good-prices good)
          (acons market price (remove market (good-prices good)
                                      :key #'car :test #'string=)))
    price))

(defun price-at (good market)
  "Return what GOOD sells for at MARKET, or NIL if it isn't known."
  (cdr (assoc market (good-prices good) :test #'string=)))

(defun profit-at (ledger market)
  "Return the profit from selling everything whose price at MARKET is known."
  (loop for good in (ledger-goods ledger)
        for price = (price-at good market)
        when price
          sum (* (good-quantity good) (- price (good-unit-cost good)))))

(defun best-market (good)
  "Return the market where GOOD sells for most, and the price, as two values."
  (let ((best (first (sort (copy-list (good-prices good)) #'> :key #'cdr))))
    (values (car best) (cdr best))))

;;; What an interface shows.

(defun summary (ledger)
  "Return a property list of the ledger's totals."
  (list :cash (ledger-cash ledger)
        :cargo-mass (cargo-mass ledger)
        :mass-left (mass-left ledger)
        :profits (loop for market in *markets*
                       collect (list market (profit-at ledger market)))))

(defun goods-rows (ledger)
  "Return one list for each good, oldest first: its name, quantity, unit
mass, unit cost, and its best market and price, or NIL and NIL."
  (loop for good in (reverse (ledger-goods ledger))
        collect (multiple-value-bind (market price) (best-market good)
                  (list (good-name good) (good-quantity good)
                        (good-unit-mass good) (good-unit-cost good)
                        market price))))
```

Money is in whole units, and kept as integers, so that the twins' cash is never off by a fraction of a cent.  Masses can be fractions, a kitten weighs half a kilogram, and they're kept as rationals, so that adding them up is exact too; they're only turned into decimals when they're printed, by `~,1F`.  When the twins buy more of something that they already carry, its cost is averaged with what they paid before, rounded to a whole unit, so that its profit at each market is still right.

Each condition reports itself as a sentence, which is what the interfaces will show.  Signalling a condition, instead of returning a flag, means that every interface handles a refusal the same way, with `handler-case`, and that a refusal can't be ignored by mistake.

Create `src/storage.lisp`:

```lisp
;;;; src/storage.lisp

(in-package #:stone-ledger)

;;; The ledger is kept as readable Lisp data, as the flight planner's
;;; plans were in Chapter 3.4.  Where the file goes is up to each
;;; platform, so these functions take its pathname.

(defun save-ledger (ledger pathname)
  "Write LEDGER to the file at PATHNAME, creating its directory if
necessary, and return PATHNAME."
  (ensure-directories-exist pathname)
  (with-open-file (out pathname :direction :output :if-exists :supersede
                                :external-format :utf-8)
    (with-standard-io-syntax
      (let ((*print-pretty* t))
        (print (list :ledger
                     :cash (ledger-cash ledger)
                     :mass-limit (ledger-mass-limit ledger)
                     :goods (loop for good in (reverse (ledger-goods ledger))
                                  collect (list :name (good-name good)
                                                :quantity (good-quantity good)
                                                :unit-mass (good-unit-mass good)
                                                :unit-cost (good-unit-cost good)
                                                :prices (good-prices good))))
               out))))
  pathname)

(defun load-ledger (pathname)
  "Read a ledger from the file at PATHNAME, or return a new one if there's
no such file."
  (if (not (probe-file pathname))
      (make-ledger)
      (with-open-file (in pathname :external-format :utf-8)
        (with-standard-io-syntax
          (let* ((*read-eval* nil)
                 (data (read in)))
            (unless (and (consp data) (eq (first data) :ledger))
              (error "~A is not a ledger." pathname))
            (destructuring-bind (&key cash mass-limit goods) (rest data)
              (let ((ledger (make-ledger :cash cash :mass-limit mass-limit)))
                (dolist (plist goods ledger)
                  (destructuring-bind (&key name quantity unit-mass unit-cost prices)
                      plist
                    (push (make-instance 'good :name name :quantity quantity
                                               :unit-mass unit-mass
                                               :unit-cost unit-cost
                                               :prices prices)
                          (ledger-goods ledger)))))))))))
```

This is the storage *protocol*, in the smallest form that does the job: the ledger is saved to, and loaded from, a pathname, and choosing the pathname is each platform's business.  An Android app has a private folder of its own, an iOS app has several, and the desktop has its own conventions; the core doesn't need to know any of them.  As in Chapter 2.13, the file is readable Lisp data, written with standard syntax and read with `*read-eval*` bound to `nil`, so that a file can't run code when it's loaded.

Create `tests/ledger.lisp`:

```lisp
;;;; tests/ledger.lisp

(defpackage #:stone-ledger/tests
  (:use #:cl #:fiveam #:stone-ledger))

(in-package #:stone-ledger/tests)

(def-suite :stone-ledger :description "The Stone twins' ledger.")

(in-suite :stone-ledger)

(defun bicycles ()
  "Return a ledger with ten bicycles in it, priced at Mars."
  (let ((ledger (make-ledger :cash 1000 :mass-limit 200)))
    (buy ledger "bicycle" 10 40 :unit-mass 12)
    (set-price ledger "bicycle" "Mars" 150)
    ledger))

(test buying
  "Buying takes cash and adds cargo."
  (let ((ledger (bicycles)))
    (is (= 600 (ledger-cash ledger)))
    (is (= 120 (cargo-mass ledger)))
    (is (= 80 (mass-left ledger)))))

(test averaging-cost
  "Buying more of a good averages its cost."
  (let ((ledger (bicycles)))
    (buy ledger "bicycle" 5 70)
    (is (= 50 (good-unit-cost (find-good ledger "Bicycle"))))))

(test mass-limit
  "The ship's mass limit can't be exceeded."
  (signals over-mass (buy (bicycles) "bicycle" 7 10)))

(test cash-limit
  "The twins can't spend what they don't have."
  (signals short-of-cash (buy (bicycles) "bicycle" 6 101)))

(test selling
  "Selling returns cash, and a good that's sold out leaves the ledger."
  (let ((ledger (bicycles)))
    (is (= 1500 (sell ledger "bicycle" 10 150)))
    (is (null (find-good ledger "bicycle")))
    (signals short-of-stock (sell ledger "bicycle" 1 150))))

(test profits
  "Profit at a market counts only goods whose price there is known."
  (let ((ledger (bicycles)))
    (is (= 1100 (profit-at ledger "Mars")))
    (is (= 0 (profit-at ledger "Luna City")))))

(test rows
  "Each row is plain data for an interface."
  (is (equal '(("bicycle" 10 12 40 "Mars" 150)) (goods-rows (bicycles)))))

(test messages
  "Errors explain themselves."
  (is (string= "That needs 84.0 kg, and only 80.0 kg is left."
               (handler-case (buy (bicycles) "bicycle" 7 10)
                 (ledger-error (condition) (princ-to-string condition))))))

(test round-trip
  "A saved ledger reads back the same, and reading can't run code."
  (let ((file (merge-pathnames "stone-ledger-test/ledger.sexp"
                               (uiop:temporary-directory))))
    (unwind-protect
         (progn
           (save-ledger (bicycles) file)
           (is (equal (goods-rows (bicycles)) (goods-rows (load-ledger file))))
           (with-open-file (out file :direction :output :if-exists :supersede)
             (write-string "(:ledger :cash #.(error \"boom\"))" out))
           (signals reader-error (load-ledger file)))
      (uiop:delete-directory-tree (merge-pathnames "stone-ledger-test/"
                                                   (uiop:temporary-directory))
                                  :validate t))))

(test missing-file
  "A ledger that's never been saved starts empty."
  (is (null (ledger-goods (load-ledger #p"/nonexistent/ledger.sexp")))))
```

##### In the REPL

```lisp
(ql:quickload "stone-ledger")

(in-package :stone-ledger)

(defparameter *ledger* (make-ledger :cash 3000 :mass-limit 500))

(buy *ledger* "bicycle" 40 35 :unit-mass 12)

(cargo-mass *ledger*)

(mass-left *ledger*)

(buy *ledger* "bicycle" 5 10)

(set-price *ledger* "bicycle" "Mars" 150)

(profit-at *ledger* "Mars")

(profit-at *ledger* "Luna City")

(goods-rows *ledger*)

(summary *ledger*)

(save-ledger *ledger* #p"/home/you/ledger-test.sexp")
```

Then, in your shell:

```
$ cat /home/you/ledger-test.sexp
```

And back in the REPL:

```lisp
(goods-rows (load-ledger #p"/home/you/ledger-test.sexp"))

(ql:quickload "stone-ledger/tests")

(asdf:test-system "stone-ledger")
```

##### What You Should See

```
* (ql:quickload "stone-ledger")
To load "stone-ledger":
  Load 1 ASDF system:
    stone-ledger
; Loading "stone-ledger"
[package stone-ledger]
("stone-ledger")

* (in-package :stone-ledger)
#<PACKAGE "STONE-LEDGER">

* (defparameter *ledger* (make-ledger :cash 3000 :mass-limit 500))
*LEDGER*

* (buy *ledger* "bicycle" 40 35 :unit-mass 12)
#<GOOD {12041B7253}>

* (cargo-mass *ledger*)
480

* (mass-left *ledger*)
20

* (buy *ledger* "bicycle" 5 10)
;; Error (OVER-MASS): That needs 60.0 kg, and only 20.0 kg is left.

* (set-price *ledger* "bicycle" "Mars" 150)
150

* (profit-at *ledger* "Mars")
4600

* (profit-at *ledger* "Luna City")
0

* (goods-rows *ledger*)
(("bicycle" 40 12 35 "Mars" 150))

* (summary *ledger*)
(:CASH 1600 :CARGO-MASS 480 :MASS-LEFT 20 :PROFITS
 (("Luna City" 0) ("Mars" 4600) ("the asteroids" 0)))

* (save-ledger *ledger* #p"/home/you/ledger-test.sexp")
#P"/home/you/ledger-test.sexp"
```

```
$ cat /home/you/ledger-test.sexp

(:LEDGER :CASH 1600 :MASS-LIMIT 500 :GOODS
 ((:NAME "bicycle" :QUANTITY 40 :UNIT-MASS 12 :UNIT-COST 35 :PRICES
   (("Mars" . 150))))) 
```

```
* (goods-rows (load-ledger #p"/home/you/ledger-test.sexp"))
(("bicycle" 40 12 35 "Mars" 150))

* (ql:quickload "stone-ledger/tests")
To load "stone-ledger/tests":
  Load 1 ASDF system:
    stone-ledger/tests
; Loading "stone-ledger/tests"
[package alexandria]..............................
[package alexandria-2]............................
[package net.didierverna.asdf-flv]................
[package trivial-backtrace].......................
[package it.bese.fiveam]..........................
[package stone-ledger/tests].
("stone-ledger/tests")

* (asdf:test-system "stone-ledger")

Running test suite STONE-LEDGER
 Running test BUYING ...
 Running test AVERAGING-COST .
 Running test MASS-LIMIT .
 Running test CASH-LIMIT .
 Running test SELLING ...
 Running test PROFITS ..
 Running test ROWS .
 Running test MESSAGES .
 Running test ROUND-TRIP ..
 Running test MISSING-FILE .
 Did 16 checks.
    Pass: 16 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The second purchase of bicycles is refused: forty bicycles at twelve kilograms each leave twenty kilograms of the ship's five hundred, and five more would need sixty.  The profit at Mars counts only the goods whose price at Mars is known, which is why the profit at Luna City is zero.  And the saved file is the ledger, as data, which you can read, and if you had to, edit.

Now run the same tests on ECL, from your shell.  ECL loads Quicklisp like any other implementation, and Quicklisp finds the core in `~/common-lisp/` through ASDF:

```
$ ecl --norc --load ~/quicklisp/setup.lisp --eval '(ql:quickload "stone-ledger/tests" :silent t)' --eval '(asdf:test-system "stone-ledger")' --eval '(ext:quit)'
```

##### What You Should See

```
$ ecl --norc --load ~/quicklisp/setup.lisp --eval '(ql:quickload "stone-ledger/tests" :silent t)' --eval '(asdf:test-system "stone-ledger")' --eval '(ext:quit)'
;;; Loading #P"/home/you/quicklisp/setup.lisp"
;;; Loading #P"/usr/local/lib/ecl-26.5.5/asdf.fas"

Running test suite STONE-LEDGER
 Running test BUYING ...
 Running test AVERAGING-COST .
 Running test MASS-LIMIT .
 Running test CASH-LIMIT .
 Running test SELLING ...
 Running test PROFITS ..
 Running test ROWS .
 Running test MESSAGES .
 Running test ROUND-TRIP ..
 Running test MISSING-FILE .
 Did 16 checks.
    Pass: 16 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)
```

It takes much longer the first time than SBCL did, and the reason is the most important thing about ECL for this chapter.  SBCL compiles Lisp straight to machine code, in memory.  ECL compiles Lisp to C, and then calls a C compiler, such as GCC or Clang, to turn the C into machine code.  You can see the C for yourself: `compile-file` keeps it when you pass `:c-file t`.  This is what ECL makes of `mass-left`:

```c
static cl_object L10mass_left(cl_object v1ledger)
{
 cl_object T0, T1;
 cl_object env0 = ECL_NIL;
 const cl_env_ptr cl_env_copy = ecl_process_env();
 cl_object value0;
 ecl_cs_check(cl_env_copy,value0);
L1:;
 T0 = (cl_env_copy->function=ecl_fdefinition(VV[42]))->cfun.entry(1, v1ledger) /*  LEDGER-MASS-LIMIT */;
 T1 = L9cargo_mass(v1ledger);
 value0 = ecl_minus(T0,T1);
 cl_env_copy->nvalues = 1;
 return value0;
}
```

That's ordinary C, which calls functions in ECL's own library, `libecl`, for everything that's Lisp, such as generic arithmetic in `ecl_minus`.  So anything that can build C can build Lisp, through ECL, and that's exactly what you need for a phone.  An app for iOS can't generate machine code while it runs, as SBCL's compiler does; it has to be compiled before it ships.  ECL, with the C compiler that comes with Xcode or the Android NDK, compiles your Lisp ahead of time, for the phone's processor, and links it into the app like any other C code.

#### Stage 2: LQML on the Desktop

LQML puts ECL inside a Qt application.  The interface is written in QML, Qt's language for interfaces: you describe each item, a label, a list, a text field, a button, with its properties, and Qt draws it, on the desktop, on Android and on iOS alike.  Lisp holds the logic.  QML calls Lisp with `Lisp.call()`, passing the name of a Lisp function and its arguments; and Lisp reaches into QML by the `objectName` of an item, with `q>` to set a property, `q<` to read one, `q!` to call a method, and `qjs` to call a JavaScript function defined in the QML.  That's all the glue there is.

##### Setting Up

You'll need ECL and Qt 6 on your desktop first, then LQML.  Build ECL 26.5.5 from its source, with `./configure`, `make` and `sudo make install`, which puts it in `/usr/local`.  Install Qt 6 with its QML modules, either with the Qt online installer, which also gives you Qt for Android and Qt for iOS, or from your distribution: on Ubuntu, the packages `qt6-declarative-dev`, `qmake6` and the `qml6-module-*` packages for QtQuick, its Controls and its Layouts.  Then clone LQML from `gitlab.com/eql/lqml` into `~/lqml`, and build its executable and its library, as its `readme-build.md` describes:

```
$ cd ~/lqml/src/build
$ qmake ../lqml.pro
$ make
$ sudo make install
$ qmake ../lqml-lib.pro
$ make
```

Ubuntu calls Qt 6's `qmake` `qmake6`, so use that name wherever this chapter says `qmake`, or make an alias.  On Linux, if `lqml` can't find `libecl.so` when it starts, run `sudo ldconfig` once.

LQML's own documentation says that it needs ECL 23.9.9; that's the minimum, and everything in this stage works with 26.5.5.

Every LQML app starts as a copy of its template.  From `~/lqml/examples`, run:

```
$ ./copy.sh ledger
```

That makes `~/lqml/examples/ledger`, with an ASDF system called `app`, a `lisp` folder, a `qml` folder, a project file for Qt called `app.pro`, and folders to build in, `build`, `build-android` and `build-ios`.

##### In the File

In `app.pro`, change the name of the program that it builds, from `app` to `ledger`:

```
TARGET      = ledger
```

Change `app.asd`, so that the app depends on the core, and has a file for the names of its QML items:

```lisp
(defsystem :app
  :serial t
  :depends-on ("stone-ledger")
  :components ((:file "lisp/package")
               (:file "lisp/ui-vars")
               (:file "lisp/main")))
```

Change `lisp/package.lisp`:

```lisp
(defpackage :app
  (:use :cl :qml)
  (:export #:buy #:sell #:set-price #:market-changed))

(defpackage :ui
  (:use :cl :qml)
  (:export #:*main* #:*cash* #:*mass* #:*profit* #:*message*))
```

Create `lisp/ui-vars.lisp`:

```lisp
(in-package :ui)

;;; The objectName of each QML item that Lisp reads or changes.

(defparameter *main* "main")
(defparameter *cash* "cash")
(defparameter *mass* "mass")
(defparameter *profit* "profit")
(defparameter *message* "message")
```

Keeping the object names in variables, in a package of their own, is LQML's convention, which its examples follow: a typo in a name is then an unbound variable, which the compiler warns you about, instead of a QML item that silently isn't found.

Change `lisp/main.lisp`:

```lisp
(in-package :app)

(defvar *ledger* nil
  "The twins' ledger, loaded when the app starts.")

(defvar *market* (first stone-ledger:*markets*)
  "The market whose profit the app shows.")

(defun ledger-file ()
  "Return where the ledger is kept.  On a phone, LQML's home directory is
the app's own private folder."
  #+mobile (merge-pathnames "ledger.sexp" (user-homedir-pathname))
  #-mobile (merge-pathnames ".local/share/stone-ledger/ledger.sexp"
                            (user-homedir-pathname)))

(defun show ()
  "Show the ledger's totals and goods in the QML interface."
  (let ((summary (stone-ledger:summary *ledger*)))
    (q> |text| ui:*cash* (format nil "Cash: ~D" (getf summary :cash)))
    (q> |text| ui:*mass* (format nil "Cargo: ~,1F kg, ~,1F kg left"
                                (getf summary :cargo-mass)
                                (getf summary :mass-left)))
    (q> |text| ui:*profit* (format nil "Profit at ~A: ~D" *market*
                                  (stone-ledger:profit-at *ledger* *market*))))
  ;; Integers would reach QML as hex strings, so every value goes as text.
  (qjs |setGoods| ui:*main*
       (loop for (name quantity mass cost market price)
               in (stone-ledger:goods-rows *ledger*)
             collect (list :name name
                           :detail (format nil "~D at ~D, ~,1F kg each"
                                           quantity cost mass)
                           :best (if market
                                     (format nil "best: ~D at ~A" price market)
                                     "no prices yet")))))

(defun tell (format-control &rest arguments)
  "Show a message under the form."
  (q> |text| ui:*message* (apply #'format nil format-control arguments)))

(defun number-from (text)
  "Return the whole number in TEXT, or NIL."
  (ignore-errors (parse-integer text)))

(defun decimal-from (text)
  "Return the number in TEXT, such as \"12\" or \"0.5\", or NIL."
  (let ((number (ignore-errors
                 (let ((*read-eval* nil))
                   (read-from-string text)))))
    (and (realp number) (plusp number) (rational number))))

(defmacro with-ledger-errors (&body body)
  "Run BODY, showing any ledger error as a message, and save and show the
ledger if it succeeds."
  `(handler-case
       (progn ,@body
              (stone-ledger:save-ledger *ledger* (ledger-file))
              (show))
     (stone-ledger:ledger-error (condition)
       (tell "~A" condition))))

(defun buy (name quantity cost mass)
  "Called from QML with the buy form's text."
  (let ((quantity (number-from quantity))
        (cost (number-from cost))
        (mass (decimal-from mass)))
    (cond ((or (string= name "") (null quantity) (null cost))
           (tell "Give a name, a quantity and a cost."))
          ((and (null mass) (null (stone-ledger:find-good *ledger* name)))
           (tell "A new good needs its mass."))
          (t
           (with-ledger-errors
             (stone-ledger:buy *ledger* name quantity cost :unit-mass mass)
             (tell "Bought ~D of ~A." quantity name))))))

(defun sell (name quantity price)
  "Called from QML with the sell form's text."
  (let ((quantity (number-from quantity))
        (price (number-from price)))
    (if (or (null quantity) (null price))
        (tell "Give a quantity and a price.")
        (with-ledger-errors
          (stone-ledger:sell *ledger* name quantity price)
          (tell "Sold ~D of ~A." quantity name)))))

(defun set-price (name price)
  "Called from QML to record a price at the current market."
  (let ((price (number-from price)))
    (if (null price)
        (tell "Give a price.")
        (with-ledger-errors
          (stone-ledger:set-price *ledger* name *market* price)
          (tell "~A sells for ~D at ~A." name price *market*)))))

(defun market-changed (market)
  "Called from QML when the market selector changes."
  (setf *market* market)
  (show))

(defun start ()
  "Load the ledger and show it."
  (setf *ledger* (stone-ledger:load-ledger (ledger-file)))
  (when (and (null (stone-ledger:ledger-goods *ledger*))
             (zerop (stone-ledger:ledger-cash *ledger*)))
    ;; A first run: the twins' starting money and the ship's allowance.
    (setf *ledger* (stone-ledger:make-ledger :cash 3000 :mass-limit 500)))
  (show))

(qlater 'start)
```

Every function that QML calls takes the text of a form, as strings, and turns it into numbers itself, since a text field can hold anything.  Every value that goes the other way, to QML, is a string too, formatted in Lisp.  That's partly a matter of taste, since formatting belongs with the logic, and partly a necessity: QML's numbers are JavaScript's, which are all floats, so LQML passes a Lisp integer to `qjs` as a string of hexadecimal digits, which it turns back into an integer if it comes back through `Lisp.call()`, but which QML would show as it is.

`ledger-file` is the one place where the desktop and the phone differ.  On a phone, the home directory is the app's own private folder, as Stages 3 and 4 explain, so the ledger goes there; on the desktop, it goes in `~/.local/share/stone-ledger/`, where the XDG conventions on Linux put an application's data.  `#+mobile` is a feature that LQML pushes onto `*features*` when it builds for Android or iOS.

`(qlater 'start)` calls `start` once Qt's event loop is running, when the QML items exist; calling it while the file is loaded would be too early.

Replace `qml/main.qml`:

```qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
  objectName: "main"
  width: 360
  height: 640
  color: "#f4f1ea"

  // Called from Lisp with a list of goods, each a dictionary of strings.
  function setGoods(rows) {
    goods.clear()
    for (var i = 0; i < rows.length; i++) {
      goods.append(rows[i])
    }
  }

  ListModel { id: goods }

  ColumnLayout {
    anchors.fill: parent
    anchors.margins: 12
    spacing: 8

    Label { text: "The Stone Twins' Ledger"; font.pixelSize: 20; font.bold: true }
    Label { objectName: "cash" }
    Label { objectName: "mass" }

    RowLayout {
      Label { text: "Market:" }
      ComboBox {
        id: market
        Layout.fillWidth: true
        model: ["Luna City", "Mars", "the asteroids"]
        onActivated: Lisp.call("app:market-changed", currentText)
      }
    }
    Label { objectName: "profit"; font.bold: true }

    ListView {
      id: list
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      model: goods
      delegate: ItemDelegate {
        width: list.width
        highlighted: ListView.isCurrentItem
        onClicked: { list.currentIndex = index; nameField.text = model.name }
        contentItem: Column {
          Label { text: model.name; font.bold: true; textFormat: Text.PlainText }
          Label { text: model.detail }
          Label { text: model.best; color: "#555" }
        }
      }
    }

    GridLayout {
      columns: 2
      Layout.fillWidth: true
      TextField { id: nameField; placeholderText: "Good"; Layout.fillWidth: true }
      TextField { id: quantityField; placeholderText: "How many"; Layout.fillWidth: true
                  inputMethodHints: Qt.ImhDigitsOnly }
      TextField { id: moneyField; placeholderText: "Cost or price"; Layout.fillWidth: true
                  inputMethodHints: Qt.ImhDigitsOnly }
      TextField { id: massField; placeholderText: "kg each (new goods)"; Layout.fillWidth: true
                  inputMethodHints: Qt.ImhFormattedNumbersOnly }
    }

    RowLayout {
      Layout.fillWidth: true
      Button { text: "Buy"; Layout.fillWidth: true
               onClicked: Lisp.call("app:buy", nameField.text, quantityField.text,
                                    moneyField.text, massField.text) }
      Button { text: "Sell"; Layout.fillWidth: true
               onClicked: Lisp.call("app:sell", nameField.text, quantityField.text,
                                    moneyField.text) }
      Button { text: "Price here"; Layout.fillWidth: true
               onClicked: Lisp.call("app:set-price", nameField.text, moneyField.text) }
    }

    Label { objectName: "message"; color: "#8a2b0e"; Layout.fillWidth: true; wrapMode: Text.Wrap
            textFormat: Text.PlainText }
  }
}
```

The list of goods is a `ListModel`, which `setGoods` fills from a list of dictionaries; LQML turns each property list from Lisp into a JavaScript dictionary on the way, so `(:name "bicycle" :detail ...)` becomes `{name: "bicycle", detail: ...}`, and each delegate in the `ListView` reads its row's `name`, `detail` and `best`.  Tapping a good puts its name in the form, which saves typing it on a phone.  The `inputMethodHints` ask a phone for a keyboard of digits, and do nothing on the desktop.  And the labels that show a name that someone typed are set to `Text.PlainText`: by default, a QML label guesses whether its text is HTML, so a good called `<i>tea</i>` would be shown in italics.

##### On the Command Line

From `~/lqml/examples/ledger`, run the app:

```
$ lqml run.lisp
```

Type `bicycle`, `40`, `35` and `12` in the four fields, and tap **Buy**; then try to buy 5 more bicycles at 10, without a mass.  Then buy 20 kittens at 5, at 0.5 kg each, type `bicycle` and `150` in the first and third fields, and tap **Price here**, with the market set to Luna City.  Close the window.

Then build it as a program of its own, from the `build` folder:

```
$ cd build
$ qmake ..
$ make
$ ./ledger
```

##### What You Should See

```
$ lqml run.lisp
;;; Loading #P"/home/you/lqml/examples/ledger/run.lisp"
;;; Loading #P"/usr/local/lib/ecl-26.5.5/asdf.fas"
```

`lqml run.lisp` loads the app's Lisp files as source, and opens its window:

<picture>![The ledger's window on the desktop, in the shape of a phone: the title "The Stone Twins' Ledger", "Cash: 1600", "Cargo: 480.0 kg, 20.0 kg left", a market selector set to Luna City, "Profit at Luna City: 0", one good in the list, "bicycle, 40 at 35, 12.0 kg each, no prices yet", the four fields filled in with bicycle, 40, 35 and 12, Buy, Sell and Price here buttons, and the message "Bought 40 of bicycle."](/static/img/3-05-02-desktop-bought.png)</picture>

The second purchase is refused, with the core's own message:

<picture>![The same window, with the fields set to bicycle, 5 and 10, and the message "That needs 60.0 kg, and only 20.0 kg is left." in red under the buttons.](/static/img/3-05-02-desktop-over-mass.png)</picture>

And after the kittens, and the bicycles' price at Luna City, with the market selector open:

<picture>![The window with two goods in the list, bicycle with "best: 150 at Luna City" and kitten with "no prices yet", "Cash: 1500", "Cargo: 490.0 kg, 10.0 kg left", the market selector open on Luna City, Mars and the asteroids, and the message "bicycle sells for 150 at Luna City."](/static/img/3-05-02-desktop-markets.png)</picture>

`make` runs ECL first, which compiles the core and the app to C and then to a static library, and then compiles LQML's C++ and links everything into one program.  Its output is long; the Lisp part of it begins like this (the warnings about overriding recipes come from LQML's template, and are harmless):

```
/usr/local/bin/ecl -shell /home/you/lqml/examples/ledger/make.lisp
;;; Loading #P"/usr/local/lib/ecl-26.5.5/asdf.fas"
creating #P"/home/you/lqml/examples/ledger/i18n/tr.h"
;;;
;;; Compiling /home/you/common-lisp/stone-ledger/src/package.lisp.
;;; OPTIMIZE levels: Safety=2, Space=0, Speed=3, Debug=0
;;;
;;; Finished compiling /home/you/common-lisp/stone-ledger/src/package.lisp.
```

The program that it builds, `ledger`, opens the same window, with the ledger that you saved a moment ago, and the profit of the bicycles at Luna City, which is forty bicycles at 150, less the 35 that each cost:

<picture>![The standalone program's window: "Cash: 1500", "Cargo: 490.0 kg, 10.0 kg left", "Profit at Luna City: 4600", and the two goods, bicycle and kitten, with empty fields and no message.](/static/img/3-05-02-desktop-standalone.png)</picture>

##### Changing It While It Runs

The template's `run.lisp` has two options for working on an app while it runs.  `lqml run.lisp -auto` reloads every QML file as soon as you save one, so you can change the interface and see it at once.  `lqml run.lisp -slime` starts a Swank server, for Emacs and SLIME to connect to with `M-x slime-connect`, after you copy `lqml-start-swank.lisp` from LQML's `slime` folder to `~/slime/`, as the template's `readme.md` describes.  Then you can redefine any function in the running app, from Emacs, including on a phone, as LQML's `swank-server` example shows.

<!-- TODO(verify): -auto and -slime have not been tried; both are described from the template's run.lisp and readme.md. -->

#### Stage 3: Android with LQML

To run on Android, the app needs three things built for the phone's processor, 64-bit ARM: ECL, LQML's library, and the app itself, with Qt for Android.  All three are built with the Android NDK, the kit of C and C++ tools for Android, and the app is packaged with the Android SDK and Gradle, through Qt.

<!-- TODO(verify): every step of this stage.  It follows LQML's beginners-guide-android.md, readme-prepare-android.md and readme-build.md, the template's readme-build.md, ECL 26.5.5's INSTALL file, Qt 6.12's "Qt for Android" page (doc.qt.io/qt-6/android.html), and the NDK's changelogs on developer.android.com.  None of it has been run. -->

##### Setting Up

Install Qt for Android with the Qt online installer, for the Qt version that you use on the desktop, and the Android SDK's command-line tools, a JDK, and the NDK version that your Qt version asks for.  Each Qt release supports one NDK and one JDK, given on its "Qt for Android" page: Qt 6.12, for example, supports NDK r30 and JDK 21, and Android 9 (API level 28) and later.  LQML's own notes name older versions, for the Qt versions that they were written for; go by the page for yours.  You don't need Android Studio for this path, only the command-line tools.

Then set these in your shell's startup file, such as `~/.bashrc`, as LQML's `readme-prepare-android.md` describes:

```
export JAVA_HOME='<path-to-jdk>'
export ANDROID_HOME='<path-to-sdk>'
export ANDROID_NDK_ROOT='<path-to-ndk>'
export ANDROID_NDK_TOOLCHAIN='<path-to-ndk>/toolchains/llvm/prebuilt/linux-x86_64'
export ECL_ANDROID='<path-to-cross-compiled-ecl>/ecl-android'
alias qmake-android='<path-to-qt>/android_arm64_v8a/bin/qmake'
export PATH=$PATH:<path-to-sdk>/platform-tools
```

On a Mac, the NDK's prebuilt folder is `darwin-x86_64` instead of `linux-x86_64`.  The last line puts `adb`, the tool that installs apps on a phone, on your path.

##### Cross-Compiling ECL

ECL has to be built twice: once for your computer, as a *host* ECL, which compiles the Lisp, and once for the phone, which is the library that the app links with.  Unpack a fresh copy of ECL 26.5.5's source in `~/ecl/android`, and copy LQML's two scripts from `~/lqml/platforms/android/build-ecl/` into it.  The first, `1-make-ecl-host.sh`, builds the host ECL into `ecl-android-host`, which is where the template's `app.pro` looks for it.

The second, `2-make-ecl-android.sh`, needs a change.  It calls the NDK's GNU tools, such as `aarch64-linux-android-ar`, but the NDK stopped including GNU binutils in release r23; every NDK that a current Qt supports has LLVM's tools instead, such as `llvm-ar`.  So replace it with this version, which follows ECL's own `INSTALL` file:

```sh
# Cross-compile ECL for 64-bit ARM Android, with the NDK's own LLVM
# tools, as ECL's INSTALL file describes: NDK r23 and later have no
# GNU binutils.  Run it after 1-make-ecl-host.sh, in the same folder.

export ANDROID_API=28
export TARGET=aarch64-linux-android

export CC="$ANDROID_NDK_TOOLCHAIN/bin/clang --target=$TARGET$ANDROID_API"
export AR=$ANDROID_NDK_TOOLCHAIN/bin/llvm-ar
export RANLIB=$ANDROID_NDK_TOOLCHAIN/bin/llvm-ranlib
export STRIP=$ANDROID_NDK_TOOLCHAIN/bin/llvm-strip

# NDK r28 and later align shared libraries for 16 KB pages already;
# with an older NDK, uncomment the next line.
# export LDFLAGS="-Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384"

export ECL_TO_RUN=`pwd`/ecl-android-host/bin/ecl

./configure --host=$TARGET \
            --prefix=`pwd`/ecl-android \
            --disable-c99complex \
            --enable-manual=no \
            --with-cross-config=`pwd`/src/util/android-arm64.cross_config
make
make install
```

Then run both, in order:

```
$ cd ~/ecl/android
$ ./1-make-ecl-host.sh
$ ./2-make-ecl-android.sh
```

You should end with the phone's ECL in `~/ecl/android/ecl-android`, which is where `ECL_ANDROID` points, and the host ECL in `~/ecl/android/ecl-android-host`.

The comment about 16 KB pages matters for publishing.  Some new Android devices use memory pages of 16 KB instead of 4 KB, and Google Play requires every app that targets Android 15 or later, and has native libraries, to support them, for updates released from February 1, 2027.  NDK r28 and later build shared libraries that do, by default; with an older NDK, the two linker flags in the script make them.  Stage 7 shows how to check.

##### Building the App

Build LQML's library for Android, in its own build folder:

```
$ cd ~/lqml/src/build-android
$ qmake-android ../lqml-lib.pro
$ make
```

Then build the app, in the template's `build-android` folder:

```
$ cd ~/lqml/examples/ledger/build-android
$ qmake-android ..
$ make apk
```

`make apk` runs ECL's cross-compiler on the core and the app, compiles LQML's C++ with the NDK, and has Qt's `androiddeployqt` package everything, with Qt's own libraries and `libecl.so`, into an APK in `android-build/`.

Start an Android Virtual Device, from Android Studio's Device Manager or with the SDK's `emulator` tool, with a system image for 64-bit ARM on an ARM computer, such as a Mac with Apple silicon; on an x86 computer, the emulator runs an ARM image much more slowly, and you're better off with a phone, with USB debugging turned on in its developer options.  Then install the app and start it.  The template's `install-run.sh` does both, but it names the app `app`, and since you changed its `TARGET` to `ledger`, Qt names its package `org.qtproject.example.ledger`.  Change the script to:

```sh
# install/update (keeps app data)
adb install -r android-build/*.apk

# start it
adb shell am start -n org.qtproject.example.ledger/org.qtproject.qt.android.bindings.QtActivity
```

And run it:

```
$ ./install-run.sh
```

The template's `log.sh` shows what your app writes with `qlog`, and what QML writes with `console.log()`, from Android's log.

##### What You Should See

The same interface as on the desktop, drawn by Qt on the phone, with its own fonts and colours, and a keyboard of digits for the numeric fields.

<!-- TODO(verify): add a screenshot of the ledger on an Android emulator or phone, at static/img/3-05-02-android-lqml.png. -->

Close the app and start it again: the goods are still there, in `ledger.sexp` in the app's private folder, which no other app can read, and which Android removes when the app is uninstalled.  Qt sets the `HOME` environment variable to that folder when it starts the app, and ECL's `user-homedir-pathname` reads `HOME`, which is how `ledger-file` finds it.

<!-- TODO(verify): that Qt for Android sets HOME to the app's files folder, so that (user-homedir-pathname) returns it in an LQML app; LQML copies its asset files to the home directory on first start, which relies on the same. -->

A phone also does things that a desktop doesn't.  Android may stop an app that's in the background whenever it needs the memory, without warning, so the ledger is saved after every change, never only when the app closes.  The screen is small and its density varies, so Qt's layouts, which size themselves to the window, matter more than on the desktop; and touch has no hover, so nothing in the interface depends on it.

#### Stage 4: iOS with LQML

On iOS, nothing is loaded dynamically: ECL, LQML and the app are all linked into one program, statically.  So you'll cross-compile ECL as a static library, build LQML's library for iOS, and build the app in Xcode.

<!-- TODO(verify): every step of this stage, on a Mac.  It follows LQML's beginners-guide-ios.md, readme-prepare-ios.md and readme-build.md, the template's readme-build.md, and ECL 26.5.5's INSTALL file.  None of it has been run. -->

##### Setting Up

Install the latest Xcode from the App Store, and Qt for iOS with the Qt online installer, for the same Qt version as on the desktop.  You'll need an Apple ID to run the app on your own iPhone; publishing it needs a paid membership of the Apple Developer Program, which Stage 7 covers.  Then set, in `~/.profile`:

```
export ECL_IOS='<path-to-cross-compiled-ecl>/ecl-ios'
alias qmake-ios='<path-to-qt>/ios/bin/qmake'
```

##### Cross-Compiling ECL

LQML has two scripts for iOS too, in `~/lqml/platforms/ios/build-ecl/`, and its `readme-prepare-ios.md` explains them in detail; follow it.  Unpack a fresh copy of ECL's source in `~/ecl/ios`, copy the scripts into it, and run `./1-make-ecl-host.sh`, which builds the host ECL into `ecl-ios-host`, and then `./2-make-ecl-ios.sh`, which cross-compiles ECL for 64-bit ARM, as a static library, into `ecl-ios`.

LQML's notes describe two changes to ECL's C source that its author needed with ECL 23.9.9, between the two scripts: one to `si_system()`, in `src/c/unixsys.d`, since iOS apps can't run other programs, and one to the stack size of new threads, in `src/c/threads/process.d`, since iOS gives threads a small stack.  Whether ECL 26.5.5 still needs them, you'll have to find out; its `INSTALL` file gives a recipe for iOS of its own, without either change, which uses the same settings as LQML's second script, and the flag `-DGC_DISABLE_INCREMENTAL`, which keeps the garbage collector from calling an interface that Apple doesn't allow apps to use.

<!-- TODO(verify): whether ECL 26.5.5 builds and runs on iOS without LQML's two source changes. -->

To run on the iOS Simulator too, LQML's second script takes an argument, `sim`, which builds ECL for the Simulator and combines both builds into universal libraries; its notes say that this needs a newer GMP than the one in ECL's source, and has only been tried on Intel Macs.

##### Building the App

Build LQML's library for iOS:

```
$ cd ~/lqml/src/build-ios
$ qmake-ios ../lqml-lib.pro
$ make
```

Then generate the app's Xcode project, and open it:

```
$ cd ~/lqml/examples/ledger/build-ios
$ qmake-ios ..
$ ./xcode.sh
```

`xcode.sh` cross-compiles the Lisp, with the host ECL, before it opens Xcode, so watch the terminal for errors in your Lisp; Xcode won't show them.  In Xcode, choose your team under Signing & Capabilities, so that Xcode can sign the app for your iPhone, and build and run it, on your iPhone or on the Simulator.  The template's notes warn that the first build after `qmake-ios` almost always fails, with missing files, and that building again, from Xcode, fixes it.  LQML's notes for older Xcode versions also say to set Enable Bitcode to No; Xcode 14 deprecated bitcode, and current versions don't have the setting at all.

##### What You Should See

The same interface again, on an iPhone.

<!-- TODO(verify): add a screenshot of the ledger on the iOS Simulator or an iPhone, at static/img/3-05-02-ios-lqml.png. -->

On iOS, LQML sets the home directory to the app's `Library` folder, inside its own container, so that's where the ledger is saved.  That's the right place for it: the `Documents` folder is for files that the user creates and can see, in the Files app if the app allows it, and `Library` is for the app's own data, which the system backs up and the user never sees.

#### Stage 5: LispWorks for Android Runtime

The commercial path turns the arrangement around.  Instead of a Lisp program with an interface in QML, you'll write an ordinary Android app, in Kotlin, with Android's own interface toolkit, Jetpack Compose; and Lisp is a library inside it, which the Kotlin code calls.  LispWorks for Android Runtime delivers the library, as a dynamic library and a Lisp heap, and comes with an Android library, `lispworks.aar`, whose Java classes load it and call into it.  There's no CAPI on Android, so the interface has to be the platform's own, which is also the point: the app looks and works exactly like any other Android app, because it is one.

##### In the File

Kotlin can call a Lisp function by name, and pass it numbers and strings, which LispWorks converts to Lisp's and back.  So the simplest connection between them is a small *bridge*, a layer of Lisp functions that take strings, as a form's fields hold them, and return strings, ready to show.  The bridge is its own system, which depends on the core and doesn't change it, and the iOS app in the next stage will use it too.

Make a folder called `ledger-bridge` in `~/common-lisp/`, and create `ledger-bridge.asd`:

```lisp
;;;; ledger-bridge.asd

(asdf:defsystem "ledger-bridge"
  :description "The ledger's core, with strings in and strings out, for a
native interface to call."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("uiop" "stone-ledger")
  :components ((:file "bridge")))
```

Create `bridge.lisp`:

```lisp
;;;; bridge.lisp

(defpackage #:ledger-bridge
  (:use #:cl)
  (:export #:start #:buy #:sell #:set-price #:totals #:rows))

(in-package #:ledger-bridge)

;;; Java, Kotlin, Objective-C and Swift all have strings, and both
;;; LispWorks runtimes convert Lisp strings to theirs and back, so
;;; every function here takes strings and returns one.  A native
;;; interface needs nothing else from Lisp.

(defvar *ledger* nil
  "The twins' ledger.")

(defvar *file* nil
  "Where the ledger is kept.")

(defun start (directory)
  "Load the ledger from DIRECTORY, a string naming the app's own folder,
and return \"ready\"."
  (setf *file* (merge-pathnames "ledger.sexp"
                                (uiop:ensure-directory-pathname directory))
        *ledger* (stone-ledger:load-ledger *file*))
  (when (and (null (stone-ledger:ledger-goods *ledger*))
             (zerop (stone-ledger:ledger-cash *ledger*)))
    (setf *ledger* (stone-ledger:make-ledger :cash 3000 :mass-limit 500)))
  "ready")

(defun number-from (text)
  "Return the whole number in TEXT, or NIL."
  (ignore-errors (parse-integer text)))

(defun decimal-from (text)
  "Return the positive number in TEXT, such as \"12\" or \"0.5\", or NIL."
  (let ((number (ignore-errors
                 (let ((*read-eval* nil))
                   (read-from-string text)))))
    (and (realp number) (plusp number) (rational number))))

(defmacro saving (&body body)
  "Run BODY, which returns a message, and save the ledger.  A ledger
error becomes its message instead."
  `(handler-case
       (prog1 (progn ,@body)
         (stone-ledger:save-ledger *ledger* *file*))
     (stone-ledger:ledger-error (condition)
       (princ-to-string condition))))

(defun buy (name quantity cost mass)
  "Buy goods, from the text of a form, and return a message."
  (let ((quantity (number-from quantity))
        (cost (number-from cost))
        (mass (decimal-from mass)))
    (cond ((or (string= name "") (null quantity) (null cost))
           "Give a name, a quantity and a cost.")
          ((and (null mass) (null (stone-ledger:find-good *ledger* name)))
           "A new good needs its mass.")
          (t
           (saving
             (stone-ledger:buy *ledger* name quantity cost :unit-mass mass)
             (format nil "Bought ~D of ~A." quantity name))))))

(defun sell (name quantity price)
  "Sell goods, from the text of a form, and return a message."
  (let ((quantity (number-from quantity))
        (price (number-from price)))
    (if (or (null quantity) (null price))
        "Give a quantity and a price."
        (saving
          (stone-ledger:sell *ledger* name quantity price)
          (format nil "Sold ~D of ~A." quantity name)))))

(defun set-price (name market price)
  "Record what a good sells for at a market, and return a message."
  (let ((price (number-from price)))
    (if (null price)
        "Give a price."
        (saving
          (stone-ledger:set-price *ledger* name market price)
          (format nil "~A sells for ~D at ~A." name price market)))))

(defun totals (market)
  "Return the ledger's totals, and its profit at MARKET, as three lines."
  (let ((summary (stone-ledger:summary *ledger*)))
    (format nil "Cash: ~D~%Cargo: ~,1F kg, ~,1F kg left~%Profit at ~A: ~D"
            (getf summary :cash) (getf summary :cargo-mass)
            (getf summary :mass-left) market
            (stone-ledger:profit-at *ledger* market))))

(defun rows ()
  "Return the goods, one line each, with a tab between the good's name,
its holding, and its best market."
  (format nil "~{~A~^~%~}"
          (loop for (name quantity mass cost market price)
                  in (stone-ledger:goods-rows *ledger*)
                collect (format nil "~A~C~D at ~D, ~,1F kg each~C~A"
                                name #\Tab quantity cost mass #\Tab
                                (if market
                                    (format nil "best: ~D at ~A" price market)
                                    "no prices yet")))))
```

The rows are lines with tabs between their fields, which Kotlin and Swift can split with one call each, and which no name a twin would type can break.  A richer app would send JSON instead, with one of the JSON libraries in Quicklisp, and parse it with the platform's own; for three fields, splitting is enough.

Test the bridge in the REPL, on SBCL, before going anywhere near a phone:

```lisp
(ql:quickload "ledger-bridge")

(ledger-bridge:start "/home/you/ledger-bridge-test/")

(ledger-bridge:buy "bicycle" "40" "35" "12")

(ledger-bridge:buy "bicycle" "5" "10" "")

(ledger-bridge:set-price "bicycle" "Mars" "150")

(ledger-bridge:buy "kitten" "20" "5" "0.5")

(ledger-bridge:sell "kitten" "30" "9")

(ledger-bridge:totals "Mars")

(ledger-bridge:rows)
```

##### What You Should See

```
* (ql:quickload "ledger-bridge")
To load "ledger-bridge":
  Load 1 ASDF system:
    ledger-bridge
; Loading "ledger-bridge"
[package stone-ledger]............................
[package ledger-bridge]
("ledger-bridge")

* (ledger-bridge:start "/home/you/ledger-bridge-test/")
"ready"

* (ledger-bridge:buy "bicycle" "40" "35" "12")
"Bought 40 of bicycle."

* (ledger-bridge:buy "bicycle" "5" "10" "")
"That needs 60.0 kg, and only 20.0 kg is left."

* (ledger-bridge:set-price "bicycle" "Mars" "150")
"bicycle sells for 150 at Mars."

* (ledger-bridge:buy "kitten" "20" "5" "0.5")
"Bought 20 of kitten."

* (ledger-bridge:sell "kitten" "30" "9")
"There are only 20 kitten to sell, not 30."

* (ledger-bridge:totals "Mars")
"Cash: 1500
Cargo: 490.0 kg, 10.0 kg left
Profit at Mars: 4600"

* (ledger-bridge:rows)
"bicycle	40 at 35, 12.0 kg each	best: 150 at Mars
kitten	20 at 5, 0.5 kg each	no prices yet"
```

The bridge does everything that the LQML app's `main.lisp` did, apart from showing the result, which is the native interface's job.

##### Delivering the Library

<!-- TODO(verify): every step from here to the end of this stage, with LispWorks 8.1 and LispWorks for Android Runtime, and Android Studio.  It follows the LispWorks User Guide and Reference Manual, Chapter 16 (lw-android-ug.htm and its sections), the entries for deliver-to-android-project, com.lispworks.Manager.init and com.lispworks.LispCalls, Section 15.2 on Java types, and the Delivery User Guide's entry for deliver-keep-symbols; and, for the Android side, Android Studio's "Empty Activity" template and the Android Developers guides to adding a library as a dependency and to Jetpack Compose. -->

First make the Android project: in Android Studio, create a new project from the **Empty Activity** template, which uses Kotlin and Compose, called `StoneLedger`, with the package name `org.example.stoneledger`, in `~/StoneLedger`.

Then create `deliver-android.lisp`, next to `ledger-bridge.asd`:

```lisp
;;;; deliver-android.lisp
;;;;
;;;; Run with LispWorks for Android Runtime's delivery image, for
;;;; example: run-lw-android.sh -build deliver-android.lisp

(in-package "CL-USER")

(load-all-patches)

(require "asdf")

;;; ASDF finds both systems in ~/common-lisp/.
(asdf:load-system "ledger-bridge")

;;; Kotlin calls these by name, so nothing in Lisp refers to them, and
;;; delivery would otherwise be free to remove them.
(deliver-keep-symbols 'ledger-bridge:start
                      'ledger-bridge:buy
                      'ledger-bridge:sell
                      'ledger-bridge:set-price
                      'ledger-bridge:totals
                      'ledger-bridge:rows)

(hcl:deliver-to-android-project nil
                                (merge-pathnames "StoneLedger/"
                                                 (user-homedir-pathname))
                                0)
```

`deliver-to-android-project` is LispWorks' delivery function for Android, in place of `deliver`.  Its first argument is a function to call once Lisp has started, which this app doesn't need, since Kotlin starts the ledger itself; its second is the project's folder; and its third is the delivery level, from 0 to 5, which you should leave at 0 until the app works, and then raise, to make the heap smaller.  Since nothing in Lisp calls the bridge's functions, only Kotlin does, a higher delivery level could remove them as unused; `deliver-keep-symbols` keeps them, and their names, which Kotlin looks them up by.

`deliver-to-android-project` only runs in LispWorks for Android Runtime's own images, which have no interface and are built for Android's processors: one for 64-bit ARM, one for 32-bit ARM, and, for the Android Emulator on an Intel or AMD computer, one each for x86 and x86-64.  LispWorks includes a script, `examples/android/run-lw-android.sh`, which runs the delivery script in each of those images that your computer can run, through QEMU where it has to:

```
$ run-lw-android.sh -build ~/common-lisp/ledger-bridge/deliver-android.lisp
```

Since `~/StoneLedger` has `app/src/main/AndroidManifest.xml`, `deliver-to-android-project` recognizes an Android Studio project, and puts each architecture's library in `app/src/main/jniLibs/`, such as `jniLibs/arm64-v8a/libLispWorks.so`, and its heap in `app/src/main/assets/`, such as `libLispWorks.so.arm64v8a.lwheap`.  Every architecture that you deliver goes into the same app, which is the simplest arrangement, at the cost of a larger download; the LispWorks manual's Section 16.1.2 shows how its Othello demo uses Gradle's product flavors to make a smaller app for each architecture instead.

##### The Android Project

Copy `lispworks.aar` from LispWorks' `etc` folder, `(lispworks-file "etc/lispworks.aar")`, to `~/StoneLedger/app/libs/`, and add it to the `dependencies` block of `app/build.gradle.kts`:

```kotlin
dependencies {
    // LispWorks' com.lispworks classes, from (lispworks-file "etc/lispworks.aar")
    implementation(files("libs/lispworks.aar"))

    // ... the dependencies that Android Studio's template put here
}
```

Then replace `app/src/main/java/org/example/stoneledger/MainActivity.kt`:

```kotlin
package org.example.stoneledger

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.ListItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.lispworks.LispCalls
import com.lispworks.Manager

/** Calls a function in the ledger's bridge, which always returns a string. */
object Ledger {
    fun call(name: String, vararg args: String): String =
        LispCalls.callObjectV("LEDGER-BRIDGE:$name", *args) as String
}

class MainActivity : ComponentActivity() {
    private var ready by mutableStateOf(false)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Loads LispWorks, and runs the Runnable once Lisp is ready.
        Manager.init(this, Runnable {
            Ledger.call("START", filesDir.absolutePath)
            runOnUiThread { ready = true }
        })
        setContent {
            MaterialTheme {
                Scaffold { padding ->
                    Column(Modifier.padding(padding)) {
                        if (ready) LedgerScreen() else Text("Loading the ledger…")
                    }
                }
            }
        }
    }
}

private val markets = listOf("Luna City", "Mars", "the asteroids")

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LedgerScreen() {
    var market by remember { mutableStateOf(markets[0]) }
    var name by remember { mutableStateOf("") }
    var quantity by remember { mutableStateOf("") }
    var money by remember { mutableStateOf("") }
    var mass by remember { mutableStateOf("") }
    var message by remember { mutableStateOf("") }
    // Counts changes to the ledger, so that what's shown is read again.
    var changes by remember { mutableIntStateOf(0) }

    val totals = remember(changes, market) { Ledger.call("TOTALS", market) }
    val rows = remember(changes) {
        Ledger.call("ROWS").lines().filter { it.isNotEmpty() }.map { it.split('\t') }
    }

    fun act(result: String) {
        message = result
        changes++
    }

    Column(
        Modifier.fillMaxSize().padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Text("The Stone Twins' Ledger", style = MaterialTheme.typography.headlineSmall)
        Text(totals)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            markets.forEach { m ->
                FilterChip(selected = m == market,
                           onClick = { market = m },
                           label = { Text(m) })
            }
        }
        LazyColumn(Modifier.weight(1f)) {
            items(rows) { row ->
                ListItem(
                    headlineContent = { Text(row[0]) },
                    supportingContent = { Text(row.drop(1).joinToString("\n")) },
                    modifier = Modifier.clickable { name = row[0] }
                )
            }
        }
        OutlinedTextField(name, { name = it }, Modifier.fillMaxWidth(),
                          label = { Text("Good") })
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            OutlinedTextField(quantity, { quantity = it }, Modifier.weight(1f),
                              label = { Text("How many") })
            OutlinedTextField(money, { money = it }, Modifier.weight(1f),
                              label = { Text("Cost or price") })
        }
        OutlinedTextField(mass, { mass = it }, Modifier.fillMaxWidth(),
                          label = { Text("kg each (new goods)") })
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Button(onClick = { act(Ledger.call("BUY", name, quantity, money, mass)) }) {
                Text("Buy")
            }
            Button(onClick = { act(Ledger.call("SELL", name, quantity, money)) }) {
                Text("Sell")
            }
            Button(onClick = { act(Ledger.call("SET-PRICE", name, market, money)) }) {
                Text("Price here")
            }
        }
        Text(message, color = MaterialTheme.colorScheme.error)
    }
}
```

`Manager.init` loads the library, finds the heap among the app's assets, and starts LispWorks, asynchronously: it returns at once, and runs the `Runnable` that you give it once Lisp is ready.  Until then, the activity shows "Loading the ledger…".  The `Runnable` starts the ledger, in the app's private folder, `filesDir`, and then tells the interface that it's ready, on the main thread, since Compose's state belongs to it.

`LispCalls.callObjectV` calls a Lisp function by its name, `LEDGER-BRIDGE:START`, written the way that Lisp would print it, with a single colon for an exported symbol, and passes its arguments, Kotlin strings, as Lisp strings.  A Lisp string comes back as a Java string, which Kotlin casts to `String`.  If the Lisp function signals an error that nothing handles, LispWorks passes it to the app's error reporters, which an app can set with `Manager.setErrorReporter`, and returns `null`, so the cast would fail; the bridge handles every ledger error itself, so that only a bug can do that.

The interface itself is ordinary Compose: the totals, a chip for each market, the list of goods, the form, and the three buttons.  `changes` counts the changes to the ledger, and since each `remember` that reads the ledger is keyed on it, the totals and the rows are read again from Lisp after every change, and only then.

Build and run it from Android Studio, on an emulator or a phone.

##### What You Should See

The same ledger, with Android's own look: Material Design's text fields, chips and buttons, the phone's own fonts, and the same messages from the core.

<!-- TODO(verify): add a screenshot of the Compose app on an Android emulator or phone, at static/img/3-05-02-android-lispworks.png. -->

<!-- TODO(verify): whether Compose's state can be read from Lisp calls on the main thread without blocking it noticeably; each call is short, but if not, move the calls to a background thread with a coroutine. -->

#### Stage 6: LispWorks for iOS Runtime

On iOS, LispWorks delivers the Lisp as an object file, a `.o`, which Xcode links into the app, since iOS doesn't allow an app to load a library of its own at run time.  The interface is written in SwiftUI.  And instead of calling Lisp functions by name, Swift sends messages to an Objective-C object, of a class that's implemented in Lisp, with LispWorks' Objective-C interface: the iOS runtime starts that interface for you.

<!-- TODO(verify): every step of this stage, on a Mac, with LispWorks 8.1 and LispWorks for iOS Runtime, and Xcode.  It follows the LispWorks User Guide and Reference Manual, Chapter 17 (lw-ios-ug.htm and its sections), the Objective-C and Cocoa Interface manual, Section 1.4 and the entries for define-objc-class and define-objc-method, the Delivery User Guide, Section 9.1, and Apple's documentation for SwiftUI and for importing Objective-C into Swift. -->

##### In the File

Make a folder called `ledger-ios`, next to the Xcode project that you'll make, and create `ledger-ios.lisp` in it:

```lisp
;;;; ledger-ios.lisp
;;;;
;;;; An Objective-C class, LedgerServer, implemented in Lisp, for the
;;;; Swift interface to call.  Every method takes and returns NSStrings,
;;;; which LispWorks converts to Lisp strings and back.

(defpackage #:ledger-ios
  (:use #:cl)
  (:export #:ready))

(in-package #:ledger-ios)

(objc:define-objc-class ledger-server ()
  ()
  (:objc-class-name "LedgerServer"))

(objc:define-objc-method ("startIn:" objc:objc-object-pointer :lisp)
    ((self ledger-server)
     (directory objc:objc-object-pointer string))
  (ledger-bridge:start directory))

(objc:define-objc-method ("buy:quantity:cost:mass:" objc:objc-object-pointer :lisp)
    ((self ledger-server)
     (name objc:objc-object-pointer string)
     (quantity objc:objc-object-pointer string)
     (cost objc:objc-object-pointer string)
     (mass objc:objc-object-pointer string))
  (ledger-bridge:buy name quantity cost mass))

(objc:define-objc-method ("sell:quantity:price:" objc:objc-object-pointer :lisp)
    ((self ledger-server)
     (name objc:objc-object-pointer string)
     (quantity objc:objc-object-pointer string)
     (price objc:objc-object-pointer string))
  (ledger-bridge:sell name quantity price))

(objc:define-objc-method ("priceOf:market:price:" objc:objc-object-pointer :lisp)
    ((self ledger-server)
     (name objc:objc-object-pointer string)
     (market objc:objc-object-pointer string)
     (price objc:objc-object-pointer string))
  (ledger-bridge:set-price name market price))

(objc:define-objc-method ("totalsAt:" objc:objc-object-pointer :lisp)
    ((self ledger-server)
     (market objc:objc-object-pointer string))
  (ledger-bridge:totals market))

(objc:define-objc-method ("rows" objc:objc-object-pointer :lisp)
    ((self ledger-server))
  (ledger-bridge:rows))

(defun ready ()
  "Called by LispWorks when the app's main function initializes it.  Swift
only finds LedgerServer by its name, so this refers to the Lisp class, to
keep it through delivery."
  (find-class 'ledger-server))
```

`define-objc-class` defines a Lisp class, `ledger-server`, and an Objective-C class, `LedgerServer`, that goes with it; `define-objc-method` defines a method of the Objective-C class in Lisp, with its *selector*, such as `buy:quantity:cost:mass:`, the type that it returns, and the type of each argument.  Every argument is a pointer to an Objective-C object, and the argument style `string` asks LispWorks to treat it as an `NSString`, and convert it to a Lisp string.  The result style `:lisp` asks for the opposite: the Lisp string that the method returns becomes an `NSString`.

The `ready` function is the one that LispWorks calls when the app starts it.  It has nothing to do, except to refer to the class, which keeps the class through delivery, as the entry for `define-objc-class` recommends: Swift only finds `LedgerServer` by its name, at run time, so nothing else in Lisp would.

Create `deliver-ios.lisp`, in the same folder:

```lisp
;;;; deliver-ios.lisp
;;;;
;;;; Run with LispWorks for iOS Runtime's delivery image, as
;;;; examples/ios/run-lw-ios.sh does.

(in-package "CL-USER")

(load-all-patches)

(require "asdf")

(asdf:load-system "ledger-bridge")

(load (compile-file (merge-pathnames "ledger-ios.lisp" *load-truename*)))

;;; Writes ledger-arm64-iphoneos.o, and on an Apple silicon Mac also
;;; ledger-arm64-iphonesimulator.o, next to this file.
(deliver 'ledger-ios:ready
         (merge-pathnames "ledger.o" *load-truename*)
         0)
```

On iOS, there's no special delivery function: `deliver` itself, run in LispWorks for iOS Runtime's image, writes an iOS object file when you give it a name that ends in `.o`, and adds the architecture and the platform to the name, writing `ledger-arm64-iphoneos.o` for an iPhone, and, on an Apple silicon Mac, `ledger-arm64-iphonesimulator.o` for the Simulator too.  Run it with the image for your Mac, as `examples/ios/run-lw-ios.sh` does: natively on Apple silicon, and through QEMU on an Intel Mac, which can only build for real iPhones.

##### The Xcode Project

In Xcode, create a new iOS app called `StoneLedger`, with SwiftUI as its interface and Swift as its language, next to the `ledger-ios` folder.  Then:

* Copy `LispWorks.h` from `examples/ios/OthelloDemo/OthelloDemo/` in your LispWorks installation into the project, and add a bridging header, `StoneLedger-Bridging-Header.h`, set as the Objective-C Bridging Header in the target's build settings, so that Swift can call `LispWorksInitialize`:

```objc
// StoneLedger-Bridging-Header.h
//
// LispWorks.h comes from examples/ios/OthelloDemo/OthelloDemo/ in
// your LispWorks installation; it declares LispWorksInitialize.

#import "LispWorks.h"
```

* In the target's build settings, add the object file to Other Linker Flags, with Xcode's variables for the architecture and the platform, so that the right one is linked for an iPhone or the Simulator:

```
$(PROJECT_DIR)/ledger-ios/ledger-${CURRENT_ARCH}-${PLATFORM_NAME}.o
```

* LispWorks has to be initialized in the app's `main` function, before anything else.  A SwiftUI app normally has none, only an `@main` attribute on its `App` structure; so remove `@main`, and add `main.swift`:

```swift
// main.swift
//
// LispWorks has to be initialized from the app's main function, before
// anything else, so the app has a main.swift instead of an @main
// attribute on StoneLedgerApp.

import SwiftUI

if LispWorksInitialize(CommandLine.argc, CommandLine.unsafeArgv) == 0 {
    abort()
}

StoneLedgerApp.main()
```

<!-- TODO(verify): the return type of LispWorksInitialize in LispWorks.h.  The manual's example calls it as if(!LispWorksInitialize(argc, argv)), so it returns a C int or BOOL; this test fits an int, and a BOOL would be written if !LispWorksInitialize(...) instead. -->

* Replace the app's Swift file, `StoneLedgerApp.swift`, and delete `ContentView.swift`:

```swift
// StoneLedgerApp.swift

import Foundation
import SwiftUI

/// The methods of LedgerServer, the Objective-C class that the Lisp code
/// defines.  The selectors are given explicitly, to match the Lisp.
@objc protocol LedgerServing {
    @objc(startIn:) func start(in directory: String) -> String
    @objc(buy:quantity:cost:mass:)
    func buy(_ name: String, quantity: String, cost: String, mass: String) -> String
    @objc(sell:quantity:price:)
    func sell(_ name: String, quantity: String, price: String) -> String
    @objc(priceOf:market:price:)
    func price(of name: String, market: String, price: String) -> String
    @objc(totalsAt:) func totals(at market: String) -> String
    @objc(rows) func rows() -> String
}

/// The ledger, through LedgerServer.  The class exists only once Lisp has
/// registered it, at run time, so it's looked up by its name; and since
/// Lisp can't declare that it conforms to a Swift protocol, the object is
/// cast to the protocol without a check.
final class Ledger: ObservableObject {
    private let server: LedgerServing
    @Published private(set) var changes = 0

    init() {
        let serverClass = NSClassFromString("LedgerServer") as! NSObject.Type
        server = unsafeBitCast(serverClass.init(), to: LedgerServing.self)
        let support = FileManager.default.urls(for: .applicationSupportDirectory,
                                               in: .userDomainMask)[0]
        _ = server.start(in: support.path + "/")
    }

    func totals(at market: String) -> String { server.totals(at: market) }

    func rows() -> [[String]] {
        server.rows().split(separator: "\n").map {
            $0.split(separator: "\t").map(String.init)
        }
    }

    func act(_ action: (LedgerServing) -> String) -> String {
        let message = action(server)
        changes += 1
        return message
    }
}

struct StoneLedgerApp: App {
    @StateObject private var ledger = Ledger()

    var body: some Scene {
        WindowGroup { LedgerView().environmentObject(ledger) }
    }
}

let markets = ["Luna City", "Mars", "the asteroids"]

struct LedgerView: View {
    @EnvironmentObject var ledger: Ledger
    @State private var market = markets[0]
    @State private var name = ""
    @State private var quantity = ""
    @State private var money = ""
    @State private var mass = ""
    @State private var message = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(ledger.totals(at: market))
                    Picker("Market", selection: $market) {
                        ForEach(markets, id: \.self) { Text($0) }
                    }
                }
                Section("Goods") {
                    ForEach(ledger.rows(), id: \.self) { row in
                        Button { name = row[0] } label: {
                            VStack(alignment: .leading) {
                                Text(row[0]).bold()
                                ForEach(row.dropFirst(), id: \.self) { Text($0) }
                            }
                        }
                    }
                }
                Section("Trade") {
                    TextField("Good", text: $name)
                    TextField("How many", text: $quantity).keyboardType(.numberPad)
                    TextField("Cost or price", text: $money).keyboardType(.numberPad)
                    TextField("kg each (new goods)", text: $mass).keyboardType(.decimalPad)
                    HStack {
                        Button("Buy") {
                            message = ledger.act {
                                $0.buy(name, quantity: quantity, cost: money, mass: mass)
                            }
                        }
                        Spacer()
                        Button("Sell") {
                            message = ledger.act {
                                $0.sell(name, quantity: quantity, price: money)
                            }
                        }
                        Spacer()
                        Button("Price here") {
                            message = ledger.act {
                                $0.price(of: name, market: market, price: money)
                            }
                        }
                    }
                    .buttonStyle(.borderless)
                    if !message.isEmpty { Text(message).foregroundStyle(.red) }
                }
            }
            .navigationTitle("The Stone Twins' Ledger")
        }
    }
}
```

`LedgerServer` isn't an Objective-C class when Xcode links the app: it's created at run time, when LispWorks starts and evaluates `define-objc-class`.  So Swift can't refer to it by name, as it would to a class written in Objective-C, which the linker would look for and not find.  Instead, `NSClassFromString` finds the class by its name, at run time, and `init()` makes an instance.  To call its methods, Swift needs to know what they are: the protocol `LedgerServing` declares them, with each method's Objective-C selector given explicitly in `@objc(...)`, so that it matches the Lisp's exactly.  The Lisp class can't declare that it conforms to a protocol defined in Swift, so `as!` would fail; `unsafeBitCast` tells Swift to treat the object as one that does, without checking, which is safe here because every method that the protocol declares is one that the Lisp defines.  Swift's strings become `NSString`s on the way, and come back as Swift strings.

The ledger goes in the app's Application Support folder, inside its own container, which iOS backs up, and which the user doesn't see; `save-ledger` creates the folder the first time.

<!-- TODO(verify): which of two statements in LispWorks' Objective-C manual is true for a string returned with result style :lisp: Section 1.4.3.1 says that "an autoreleased NSString" is allocated, and the entry for define-objc-method says that the caller is expected to release it.  Under ARC, Swift assumes the first, for selectors that don't start with alloc, new, copy or mutableCopy, which is why none of these do; if the second is true, each call leaks one string, and the selectors should start with copy instead.  Also verify the argument style: the manual calls it "the symbol string", which this file reads as CL:STRING. -->

Build and run it in Xcode, on the Simulator or your iPhone.

##### What You Should See

The same ledger, with iOS's own look: a grouped form, a picker for the market, and iOS's own keyboards for numbers.

<!-- TODO(verify): add a screenshot of the SwiftUI app on the iOS Simulator or an iPhone, at static/img/3-05-02-ios-lispworks.png. -->

There's one more thing that iOS's rules mean for Lisp.  LispWorks for iOS Runtime has all of ANSI Common Lisp except the compiler: `compile` can't be called while the app runs, since iOS doesn't allow an app to make machine code, and since every function in the app was compiled before delivery, nothing needs it.  Nor can a library be loaded with `fli:register-module`; anything foreign that the Lisp needs has to be linked into the app, by Xcode.

#### Stage 7: Publishing

An app that works on your phone is still a long way from one in a store.  Each store wants the app signed by you, packaged its own way, with an icon, screenshots and a description, and a description of what data the app collects; and each path has licences that you have to honour.

<!-- TODO(verify): every step of this stage.  It follows Google Play's help pages on the target API level and on Play App Signing, the Android Developers page "Support 16 KB page sizes", Qt 6.12's pages on deploying to Android and on androiddeployqt, and Apple's App Store Connect documentation; and, for the licences, ECL's COPYING and LICENSE files, LQML's license.txt, and the GNU project's GPL FAQ, on the LGPL and static linking. -->

##### Google Play

New apps on Google Play have been published as Android App Bundles, `.aab` files, since August 2021, instead of APKs: Play makes an APK from the bundle for each device, and signs it with an app signing key that Play keeps for you, under Play App Signing.  You sign the bundle itself with an upload key of your own, which you make once, with the JDK's `keytool`, and keep safe:

```
$ keytool -genkeypair -v -keystore ~/keys/stone-ledger.jks -alias stoneledger \
          -keyalg RSA -keysize 2048 -validity 10000
```

For the LispWorks app, choose **Build > Generate Signed App Bundle or APK** in Android Studio, choose Android App Bundle, and give it the key.  For the LQML app, Qt's `androiddeployqt` makes a signed bundle, with the settings file that `qmake` wrote in the build folder, called `android-ledger-deployment-settings.json`:

```
$ cd ~/lqml/examples/ledger/build-android
$ androiddeployqt --input android-ledger-deployment-settings.json \
                  --output android-build --aab --release \
                  --sign ~/keys/stone-ledger.jks stoneledger
```

It asks for the keystore's password, unless you set `QT_ANDROID_KEYSTORE_STORE_PASS` and `QT_ANDROID_KEYSTORE_KEY_PASS`.  Building with `qmake`, Qt 6 makes a bundle for one architecture at a time, so build one for 64-bit ARM, which Google Play requires, before anything else.

Before you upload either bundle, three things need checking:

* **Your own package name.**  `org.qtproject.example.ledger` and `org.example.stoneledger` are placeholders, and Google Play won't accept a package under a domain that you don't own.  In Android Studio, change `applicationId` in `app/build.gradle.kts`.  For the LQML app, copy Qt's Android templates into a folder of your project, as Qt's "Deploying an Application on Android" page describes, set `ANDROID_PACKAGE_SOURCE_DIR` to that folder in `app.pro`, and set the package name, with the version name and code, in its `build.gradle`; `ANDROID_VERSION_NAME` and `ANDROID_VERSION_CODE` in `app.pro` set them too.
* **The target API level.**  From August 31, 2026, new apps and updates on Google Play have to target Android 16, API level 36.
* **16 KB pages.**  Open the bundle in Android Studio's APK Analyzer, with **Build > Analyze APK**: its Alignment column warns about any native library that isn't aligned for 16 KB pages, such as `libecl.so` or `libLispWorks.so`.  You can also check a library from the shell, with the NDK's `llvm-objdump -p`, whose `LOAD` lines should all show `align 2**14` or more.  If LispWorks' library isn't aligned, ask LispWorks Ltd, since only they can rebuild it.

<!-- TODO(verify): whether libLispWorks.so, as delivered by LispWorks 8.1.2, is aligned for 16 KB pages. -->

Then make an app in the Play Console, which needs a Google Play developer account, fill in its store listing, with an icon and screenshots, and its Data safety form, which for the ledger says that it collects no data and shares none, and upload the bundle, first to internal testing.

##### The App Store

In Xcode, set the app's icon in its asset catalog, and its bundle identifier, under a domain that you own; then choose **Product > Archive**, and in the Organizer that opens, **Distribute App**, to upload it to App Store Connect, which needs a membership of the Apple Developer Program.  Xcode signs the archive for distribution with your team's certificate as it goes.  In App Store Connect, fill in the app's description, screenshots for each size of iPhone that Apple asks for, and its App Privacy details, which for the ledger say that it collects no data, and submit it, first to TestFlight, Apple's testing service, and then for review.

##### Licences

Each path brings its own obligations, and you should read the licences themselves, not a summary, before you publish; this isn't legal advice.

* **ECL** is under the GNU Lesser General Public License, version 2.1 or later, and **Qt**'s open-source edition is under the LGPL too, version 3 for Qt 6, with some of its modules under the GPL.  The LGPL lets a program that isn't free software link with an LGPL library, if its users can replace the library with a version of their own, and relink.  On Android, `libecl.so` and Qt's libraries are shared libraries inside the APK, which can be replaced.  On iOS, everything is linked statically, so the GNU project's own reading is that you have to provide your app's object files, at least, so that a user can relink it with a changed library.  Since the ledger is open source, under the MIT licence, publishing its source meets that obligation for both platforms, together with the licences' texts, and a notice in the app that it uses ECL and Qt.  A closed-source app on iOS would have to ship its object files, or use Qt's commercial licence.
* **LQML** itself is under the BSD Zero Clause licence, which asks for nothing at all.
* **LispWorks** delivers runtimes without royalties: there's no fee for each copy of your app.  You need a licence for LispWorks for Android Runtime or LispWorks for iOS Runtime for the platform that you deliver for, and the terms of LispWorks' licence agreement say what your app may include.

##### Testing a Release Build

A release build isn't the build that you've been testing.  It's optimized, and on the LispWorks path, delivered at a higher level, which may have removed something that only Kotlin or Swift calls, and that `deliver-keep-symbols` or the `ready` function doesn't keep.  So install the release build itself on a real phone, on each platform, through Google Play's internal testing and TestFlight, and go through every part of the app before you submit it for review: start it, buy, sell, set a price, close it, and start it again.

<ul class="pager">
  <li class="previous"><a href="/book/3-05-01-lisp-on-the-phone/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-05-03-stone-twins-ledger/">Next &raquo;</a><li>
</ul>
