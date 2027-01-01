<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-05-00-mobile/">Native Mobile Applications</a></li>
  <li class="active">A CLOG Interface on the Phone</li>
</ol>

## Extra Credit Project 3.5.4

# A CLOG Interface on the Phone

<!-- The CLOG page itself was run on 2026-12-31 with SBCL 2.7.0 and CLOG from the 2026-12-26 Quicklisp dist, in Chrome, on the desktop, which is where the two screenshots come from.  Putting it on a phone hasn't been tried: it follows the readme of LQML's clog-demo example, at commit ed0d734, and that example's files, and needs the fork of CLOG that the readme names.  TODO(verify) on an Android emulator or phone, and on iOS. -->

CLOG drives a web page from Lisp.  A page loads a small script, which opens a WebSocket back to Lisp, as the notice board in Chapter 3.1 did for its live updates, and from then on, everything that happens on the page is Lisp's business: Lisp creates the page's elements, sets their text and styles, and hears about every click, over the socket.  On the desktop, the page is in a browser, and Lisp is a server.  On a phone, LQML can put both in the app: a web view, the platform's own browser engine, for the page, and the app's own ECL, for the Lisp, with a WebSocket server in QML between them.  LQML's `clog-demo` example does exactly that, and in this Extra Credit Project, you'll put the ledger in its place.

### The Page

The page is ordinary CLOG, and runs anywhere that CLOG does.  Make the app first, by copying the demo, from `~/lqml/examples`:

```
$ cp -r clog-demo ledger-clog
```

Then create `lisp/ledger-clog.lisp` in it:

```lisp
;;;; lisp/ledger-clog.lisp

(defpackage #:ledger-clog
  (:use #:cl #:clog)
  (:export #:start))

(in-package #:ledger-clog)

(defvar *ledger* nil
  "The twins' ledger, shared by every window.")

(defvar *file* nil
  "Where the ledger is kept.")

(defun show-ledger (table totals)
  "Fill TABLE with the ledger's goods and TOTALS with its summary."
  (setf (inner-html table) "")
  (let ((head (create-table-row table)))
    (dolist (title '("Good" "Held" "Cost" "kg each" "Best price"))
      (create-table-heading head :content title)))
  (loop for (name quantity mass cost market price)
          in (stone-ledger:goods-rows *ledger*)
        do (let ((row (create-table-row table)))
             (create-table-column row :content (escape-for-html name))
             (create-table-column row :content quantity)
             (create-table-column row :content cost)
             (create-table-column row :content (format nil "~,1F" mass))
             (create-table-column row :content (if market
                                                   (format nil "~D at ~A" price market)
                                                   "none yet"))))
  (let ((summary (stone-ledger:summary *ledger*)))
    (setf (text totals)
          (format nil "Cash ~D · cargo ~,1F kg, ~,1F kg left · ~{~{~A: ~D~}~^, ~}"
                  (getf summary :cash) (getf summary :cargo-mass)
                  (getf summary :mass-left) (getf summary :profits)))))

(defun on-new-window (body)
  "Build the ledger's page in a new browser window."
  (setf (title (html-document body)) "The Stone Twins' Ledger")
  (create-section body :h2 :content "The Stone Twins' Ledger")
  (let* ((totals (create-p body))
         (table (create-table body))
         (form (create-form body))
         (name (create-form-element form :text :label (create-label form :content "Good ")))
         (quantity (create-form-element form :number
                                        :label (create-label form :content " How many ")))
         (money (create-form-element form :number
                                     :label (create-label form :content " Cost ")))
         (mass (create-form-element form :text
                                    :label (create-label form :content " kg each ")))
         (buy (create-button form :content "Buy"))
         (message (create-p body)))
    (setf (attribute table "border") "1")
    (flet ((whole (element) (ignore-errors (parse-integer (value element))))
           (tell (text) (setf (text message) text)))
      (set-on-click buy
                    (lambda (button)
                      (declare (ignore button))
                      (handler-case
                          (let ((quantity (whole quantity))
                                (cost (whole money))
                                (mass (let ((*read-eval* nil))
                                        (ignore-errors (read-from-string (value mass))))))
                            (if (or (null quantity) (null cost))
                                (tell "Give a quantity and a cost.")
                                (progn
                                  (stone-ledger:buy *ledger* (value name) quantity cost
                                                    :unit-mass (and (realp mass)
                                                                    (rational mass)))
                                  (stone-ledger:save-ledger *ledger* *file*)
                                  (tell (format nil "Bought ~D of ~A." quantity (value name)))
                                  (show-ledger table totals))))
                        (error (condition)
                          (tell (princ-to-string condition)))))))
    (show-ledger table totals)))

(defun start (file)
  "Load the ledger from FILE and start CLOG."
  (setf *file* file
        *ledger* (stone-ledger:load-ledger file))
  (when (zerop (stone-ledger:ledger-cash *ledger*))
    (setf *ledger* (stone-ledger:make-ledger :cash 3000 :mass-limit 500)))
  (initialize #'on-new-window))
```

`on-new-window` is called for every page that connects, with the page's `body`, and builds the page from it: a heading, a paragraph for the totals, a table of the goods, a form, and a paragraph for messages.  The button's handler is a Lisp closure, which CLOG calls when the button is clicked on the page, and which reads the form's fields with `value`, as a string, and turns them into numbers, as the LQML app and the bridge do.  The names of goods are typed by people, so they go into the table through `escape-for-html`, which keeps a name like `<i>tea</i>` from being taken for HTML; the totals and the message are set with `text`, which is never HTML.

Before you put it on a phone, try it on the desktop, with CLOG from Quicklisp, in an ordinary browser:

```lisp
(ql:quickload '("clog" "stone-ledger"))

(load (compile-file (merge-pathnames "lqml/examples/ledger-clog/lisp/ledger-clog.lisp" (user-homedir-pathname))))

(ledger-clog:start (merge-pathnames ".local/share/stone-ledger/ledger.sexp" (user-homedir-pathname)))
```

CLOG prints where it's listening, `0.0.0.0:8080`, and what it's serving; open `http://127.0.0.1:8080/` in your browser.

##### What You Should See

The ledger that the LQML app saved, as a web page:

<picture>![A plain web page titled "The Stone Twins' Ledger", with the line "Cash 1500 · cargo 490.0 kg, 10.0 kg left · Luna City: 4600, Mars: 0, the asteroids: 0", a bordered table with columns Good, Held, Cost, kg each and Best price, rows for bicycle (40, 35, 12.0, 150 at Luna City) and kitten (20, 5, 0.5, none yet), and a form with fields Good, How many, Cost and kg each, and a Buy button.](/static/img/3-05-04-clog-desktop.png)</picture>

Buy 4 more kittens at 5, and the table changes in place, without the page reloading, since CLOG changed it from Lisp, over the socket:

<picture>![The same page after buying: "Cash 1480 · cargo 492.0 kg, 8.0 kg left", the kitten row now held 24, the form still showing kitten, 4 and 5, and the message "Bought 4 of kitten." under it.](/static/img/3-05-04-clog-bought.png)</picture>

### On the Phone

<!-- TODO(verify): every step from here to the end, on an Android emulator or phone, and on iOS.  It follows the readme of LQML's clog-demo example and its files (app.asd, lisp/main.lisp, lisp/clog-bridge.lisp, qml/ext/Browser.qml and Server.qml, platforms/android/), at commit ed0d734. -->

The demo's readme lists what it needs, and you'll need the same:

* **CLOG for mobile.**  The demo uses a fork of CLOG, prepared for LQML, which its readme links to on GitLab, `eql/clog-for-mobile`, and which goes in `~/quicklisp/local-projects/`.  In the fork, CLOG doesn't run a web server of its own; it sends its JavaScript through a function, `clog-connection::*send-to-webview*`, which the demo's `lisp/clog-bridge.lisp` sets to call a WebSocket server in QML.  On the desktop, the fork also needs Qt WebEngine, which LQML's own `lqml.pro` leaves out until you uncomment it and rebuild `lqml`; and since the fork is different from Quicklisp's CLOG, clear ECL's cache of CLOG when you switch between them.
* **A file from mgl-pax.**  As the readme notes, CLOG needs `version.lisp-expr` from the sources of mgl-pax at run time, copied into the demo's `clog-assets/`.
* **Permission to connect.**  On Android, the page connects to the app's own WebSocket server without encryption, which Android only allows if the app says so, in `platforms/android/res/xml/network_security_config.xml`, which the demo's manifest refers to.  Change the domain in it, and the package name in its `AndroidManifest.xml`, to your own.

Then make two changes to the copy.  In `app.asd`, depend on the core, and load the ledger's page instead of the demo's:

```lisp
(defsystem :app
  :serial t
  ;; requires this CLOG fork: https://gitlab.com/eql/clog-for-mobile/-/blob/main/clog-2.2.tgz
  :depends-on (#-depends-loaded :clog "stone-ledger")
  :components ((:file "lisp/package")
               (:file "lisp/ini")
               (:file "lisp/ui-vars")
               #+mobile (:file "lisp/swank-quicklisp")
               (:file "lisp/eval")
               (:file "lisp/clog-bridge")
               (:file "lisp/ledger-clog")
               (:file "lisp/main")))
```

And replace `lisp/main.lisp`:

```lisp
(in-package :app)

(defun run-ledger ()
  "Start the ledger's CLOG interface, and show it in the web view."
  (ledger-clog:start (merge-pathnames "ledger.sexp" (user-homedir-pathname)))
  (clog:boot)
  (q> |visible| ui:*busy* nil))

(qlater 'run-ledger)
```

`clog:boot`, in the demo's `clog-bridge.lisp`, points the web view at CLOG's boot page, which loads the script that opens the WebSocket; then the busy indicator, which covers the web view while Lisp starts, is hidden.  The ledger goes in LQML's home directory, as in the LQML app, which is the app's private folder on a phone.

Build it, and install it, as you did the LQML app in Stages 3 and 4, from the copy's `build-android` folder, and on iOS from its `build-ios` folder.

### What You Should See

The same page as on the desktop, in the phone's own web view, with the demo's buttons under it: **Reload**, which loads the page again, and **log/REPL**, which shows the messages between the page and Lisp, and a REPL, on a second page that you can also swipe to.

<!-- TODO(verify): add a screenshot of the CLOG ledger on an Android emulator or phone, at static/img/3-05-04-clog-android.png. -->

### When a Web Page Is the Better Interface

The CLOG page is the plainest of the four interfaces, and the most portable: the same Lisp runs in LQML's web view on Android and iOS, and as a web server on the desktop, for any browser, so one interface serves the desktop, the web and both phones.  It has the web's whole toolkit, from CSS to a charting library, and it changes while it runs, like everything else in CLOG.  What it gives up is the phone: a web view doesn't look like the platform's own controls, unless you style it to, and the demo's readme notes two limits of the native web view inside LQML, which can't overlap QML items, and doesn't take part in QML's swiping.

So a CLOG interface on a phone makes the most sense for an app that's mostly a web app already, or that has to run in a browser too, and for tools that you write for yourself: the twins' ledger, on the twins' own phones, is exactly that kind of app.

<ul class="pager">
  <li class="previous"><a href="/book/3-05-03-stone-twins-ledger/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-06-00-cli-deployment/">Next &raquo;</a><li>
</ul>
