<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-05-00-mobile/">Native Mobile Applications</a></li>
  <li class="active">Lisp on the Phone</li>
</ol>

## Case Study 3.5.1

# Lisp on the Phone

<!-- Sources checked on 2026-12-31: ECL 26.5.5's source (its COPYING, LICENSE and INSTALL files) and its release notes; LQML's repository at gitlab.com/eql/lqml, at commit ed0d734 (2026-01-25), for its readmes, license.txt, examples and src/lisp/ini.lisp; the LispWorks 8.1 User Guide and Reference Manual, Chapters 15 to 17, the Objective-C and Cocoa Interface manual, Section 1.4, and the Delivery User Guide, Chapter 9; LispWorks' product page for the mobile runtimes (lispworks.com/products/lw4mr.html); and Qt 6.12's "Qt for Android" page.  The descriptions of Flutter, React Native, .NET MAUI and Kotlin Multiplatform are of their design, which hasn't changed in years, and were not checked against their latest releases. -->

A phone is a computer with rules.  Android and iOS each have their own language for apps, Kotlin or Java on Android, and Swift or Objective-C on iOS; their own interface toolkits, which look and work differently; their own build tools, Gradle and Xcode; their own ideas about where an app may keep its files, and when it may run; and their own stores, each with its own review, its own signing, and its own fees.  An app that's written twice, once for each, costs twice as much to write and much more than twice as much to keep in step.  And iOS has a rule of its own that matters for Lisp in particular: an app may not make machine code while it runs.  A compiler like SBCL's, which compiles every function into memory as you define it, can't work there at all; LispWorks' manual says plainly that its iOS runtime has all of ANSI Common Lisp except the compiler, because it isn't possible to create executable code on the fly on iOS.

Other languages have found four ways around writing an app twice:

* **A web app,** or a web app in a native wrapper, such as Apache Cordova or Capacitor: one interface, in HTML, everywhere, but one that doesn't look or work like the phone's own, and that can reach the phone's features only through the wrapper's plugins.
* **A toolkit that draws its own interface,** as Flutter does with Dart, and Qt does with QML: one interface, drawn the same way on every platform, and as fast as a native one, but drawn by the toolkit, with an imitation of each platform's look.
* **A toolkit that maps onto each platform's widgets,** as React Native does with JavaScript, and .NET MAUI does with C#: one interface, made of each platform's own widgets, with the toolkit's own layer in between, and its own limits on what it can map.
* **Sharing only the business logic,** as Kotlin Multiplatform does, with a native interface written for each platform in its own language: the most native result, at the cost of two interfaces, which are usually the smaller part of an app.

Lisp can take two of these ways, and this chapter takes both, with each of the two kinds of tool that you'd choose between.

**ECL** (open source), Embeddable Common Lisp, maintained by Daniel Kochmański and Marius Gerbershagen, is a complete Common Lisp that compiles to C.  Its compiler writes C, and a C compiler, such as Clang, turns that into machine code, ahead of time; so an app for iOS can contain compiled Lisp like any other compiled code, and ECL runs on any processor that has a C compiler.  It's a library, `libecl`, which embeds in any C or C++ program, and its build system can cross-compile it, for Android with the NDK, and for iOS with Xcode; release 26.3.27 simplified that further, and added a `:target` option to `compile-file`.  The latest release is 26.5.5, from May 2026.  ECL is under the LGPL, version 2.1 or later.

**LQML** (open source), by Paul Ruetz, binds ECL to Qt's QML.  An LQML app is a Qt application with ECL inside it: the interface is QML, which Qt draws itself on the desktop, Android and iOS, and the logic is Lisp, with a handful of functions and macros between them, `Lisp.call()` one way, and `q>`, `q<`, `q!` and `qjs` the other.  It comes with a template app, and examples that include a REPL on the phone, a Swank server for connecting to a running app from Emacs, storage in SQLite, sensors, and a CLOG demo, which the Extra Credit Project builds on.  LQML is under the BSD Zero Clause licence, and its last commit was in January 2026.  It takes the second way, Qt's: one interface, in QML, everywhere.

**LispWorks for Android Runtime** and **LispWorks for iOS Runtime** (commercial) are add-ons to LispWorks 8.1, each licensed separately, with no fees for each copy of an app.  They deliver Lisp as a library with no interface of its own, since CAPI doesn't run on either platform: on Android, a dynamic library and a Lisp heap, which a Java or Kotlin app loads through LispWorks' Java classes, and calls through its Java interface; on iOS, an object file, which an Xcode project links in, and which Swift or Objective-C calls through Objective-C classes implemented in Lisp.  That's the fourth way, Kotlin Multiplatform's: the logic is shared, and each interface is the platform's own.  Delivering for Android runs in an ARM image of LispWorks, on an ARM computer or through the QEMU emulator, and delivering for iOS runs on a Mac.

There are licences on both paths, and they're different in kind.  ECL and Qt are under the LGPL, which lets an app that isn't free software use them, if its users can replace them and relink; on Android, where they're shared libraries, that's easy, and on iOS, where everything is linked statically, it means providing the app's object files at least, or its source, as the ledger in this chapter does, since it's open source anyway.  Qt also has a commercial licence, which some companies buy for exactly that reason.  LispWorks' runtimes are licensed per platform, to the developer, with no royalties.

I think the most important decision in a mobile app made this way isn't which path to take, but where to draw the line between the core and its interfaces.  Testing on a phone is slow, installing alone takes longer than a whole run of a good test suite on the desktop, and debugging is slower still; so everything that can be tested without a phone should be, which means that the core should contain everything except what the user sees.  In my experience, the line is in the right place when an interface could be rewritten in an afternoon, in another language, without touching the core, which is exactly what this chapter does, four times.

Then the choice between the paths comes down to who's writing the app, and for whom.  LQML is the better choice when one person writes the whole app, in Lisp, for both platforms and the desktop at once, and when an interface that looks the same everywhere is acceptable, or even wanted; it's free, and the whole app can be changed while it runs.  The LispWorks runtimes are the better choice when an app has to look and work exactly like each platform's own, or when it's going into an existing Android or iOS app, written by people who know Kotlin or Swift better than Lisp; then the Lisp is a library like any other, which they call, and it's the only part of the app that's written once.

<ul class="pager">
  <li class="previous"><a href="/book/3-05-00-mobile/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-05-02-cross-platform-mobile-app/">Next &raquo;</a><li>
</ul>
