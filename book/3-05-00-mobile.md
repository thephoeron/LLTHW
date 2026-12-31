<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Native Mobile Applications</li>
</ol>

## Chapter 3.5

# Native Mobile Applications

> TODO(epigraph): <em>The Rolling Stones</em>, Ch. 16, p. 208, "Wherever there is power and mass".
> <footer>Robert A. Heinlein, <em>The Rolling Stones</em></footer>
<!-- Outline current as of 2026-12-31, in the Case Study and Project format (STYLE.md, Section 9).  Revised on 2026-12-31 (Step A): one portable core of business logic, tested on the desktop first, then run on both platforms twice, once with ECL and LQML (open source) and once with the LispWorks runtimes (commercial); a stage of its own for each platform on each path, and one for publishing, with the licence obligations of each path; Extra Credit Project 3.5.4 puts a CLOG interface on the phone, through LQML's web view. -->

<!-- Tools, checked on 2026-12-31: ECL (LGPL-2.1 or later), whose latest release is 26.5.5 (May 2026), after 26.3.27, the release that simplified cross-compiling ECL itself and added a :TARGET option to COMPILE-FILE; LQML (BSD Zero Clause), by Paul Ruetz, last commit ed0d734 (2026-01-25), which needs ECL 23.9.9 or later and Qt 5.15 or Qt 6 (LGPL for the parts it uses), and comes with examples that include a template app, a REPL, a Swank server for working on a running app, SQLite storage and a CLOG demo; LispWorks for Android Runtime and LispWorks for iOS Runtime, add-ons for LispWorks 8.1 licensed separately, with no runtime fees, which deliver a library and no interface (CAPI isn't available on either), from an ARM image on Linux or macOS, run through QEMU on Intel hosts, for Android, and on macOS for iOS.  What can be verified in the workspace: the core on SBCL and ECL, and the LQML app on the desktop with Qt 6 under Xvfb.  Building for Android needs the Android SDK and NDK from dl.google.com and Qt for Android from download.qt.io, which the workspace can't reach yet, and running an app needs an emulator, which the workspace can't run without KVM, or a phone; so the Android stages are TODO(verify) beyond building, and every iOS and LispWorks step is TODO(verify) for the author. -->

<!-- Regular chapters it builds on: 1.12 and 2.29 (systems and packaging), 2.13 (persistence, for the ledger's storage), 2.27 (foreign libraries, for calling Lisp from Java, Kotlin and Swift through C), and Chapter 3.4 (the split between a portable core and its interfaces, and LispWorks Delivery).  Extra Credit Project 3.5.4 also builds on Chapter 3.1, for WebSockets. -->

<!-- Code examples take their names from The Rolling Stones (STYLE.md, Section 4): the app is the ledger of the Stone twins, Castor and Pollux, for the second-hand bicycles and other goods they carry from Luna City to Mars and the asteroids aboard the family's ship, the Rolling Stone, with Hazel, Roger, Edith, Meade and Lowell as its other users.  To be verified by the author: the names, against the novel. -->

Mobile devices are ubiquitous, and for a lot of people, a phone is the only computer that they use; thus, the importance of developing native applications to target mobile devices cannot be overstated.

But each mobile platform is bogged down by its own proprietary environment, toolchain, and methodology.  Maintaining separate codebases is expensive and time-consuming, and not feasible for many organizations---leaving many to develop cumbersome, neutered mobile web applications instead.  If only there was some way to target all platforms natively, with one code-base.  Oh wait, this is a book on Lisp, so *of course* there is!

There are two ways to go about it, and this chapter covers both.  On the open-source side, you can cross-compile ECL for Android and iOS, and use LQML to write your whole application in Lisp, with a user interface in Qt's own language, QML.  On the commercial side, the LispWorks runtimes for Android and iOS build your Lisp code into a library with no interface of its own, which you call from a native application written with the platform's usual tools.

In this chapter, you'll write the ledger that the Stone twins keep on their trading trip, with all of its logic in one portable core of Common Lisp, tested on your desktop first.  Then you'll put it on Android and iOS twice: once with ECL and LQML, with an interface in QML, and once as a LispWorks library inside a native app, with an interface written in each platform's own language.  Finally, you'll get it ready for each platform's store.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter uses ECL for the open-source path, because LQML is built on ECL, and LispWorks for Android Runtime and LispWorks for iOS Runtime for the commercial path. The versions used are given in the Tools section.</p>
</div>

This chapter contains:

* Case Study 3.5.1: Lisp on the Phone
* Project 3.5.2: A Cross-Platform Mobile App, for iOS and Android
* Example Implementation 3.5.3: The Stone Twins' Ledger
* Extra Credit Project 3.5.4: A CLOG Interface on the Phone

## Case Study 3.5.1

**Lisp on the Phone**

* The problem: one codebase for iOS and Android apps, on two platforms that each have their own language (Kotlin or Java, and Swift or Objective-C), their own interface toolkit, their own build tools, their own rules for what an app may do (Apple's, in particular, forbid generating and running machine code at run time, which rules out a compiler like SBCL's on iOS), and their own stores, with review, signing and fees.
* How other languages solve it, briefly: web apps and wrappers around a web view; toolkits that draw their own interface, like Flutter and Qt; toolkits that map onto each platform's widgets, like React Native and .NET MAUI; and sharing only the business logic, as Kotlin Multiplatform does, with a native interface on each platform.  The last of these is the approach that this chapter takes both times, with Lisp as the shared code.
* Open source: **ECL**, which compiles Lisp to C, so that a phone's C toolchain builds it ahead of time, which is exactly what iOS demands, and which embeds in any C or C++ program; and **LQML**, which binds ECL to Qt's QML, a declarative language for interfaces that Qt draws itself on Android, iOS and the desktop.  Also mentioned: LQML's REPL app, and its Swank server, for working on an app while it runs on the phone.
* Commercial: **LispWorks for Android Runtime** and **LispWorks for iOS Runtime**, which deliver Lisp as a library with no interface of its own (no CAPI), for a native app to call: a dynamic library inside an Android project, called from Java through LispWorks' Java interface, and an object file linked into an Xcode project, called from Swift or Objective-C through C.
* Licences, labelled as they apply: ECL and Qt under the LGPL, and what that means for an app on iOS, where everything is linked statically; LQML's BSD Zero Clause licence; and the LispWorks runtimes' terms, with no runtime fees.
* In the second half, in the first person: why keeping the business logic in a core that runs on the desktop first is where expertise matters most, since testing on a phone is slow; and when each path is the better choice: LQML for one interface on both platforms, written by one person, and the LispWorks runtimes for an app that has to look and work like each platform's own.

## Project 3.5.2

**A Cross-Platform Mobile App, for iOS and Android**

### Requirements

* The Stone twins' ledger: the goods they carry, what each cost and weighs, what each sells for and where, and the ship's mass budget, which limits what they can carry
* All of the business logic in one portable core of Common Lisp, with tests that run on SBCL and ECL on the desktop
* Storage on the phone, in each platform's own place for an app's data
* An app that runs on Android and on iOS, from the same core, on each of the two paths: ECL and LQML with a QML interface, and the LispWorks runtimes with a native interface
* Ready to publish: signed, with an icon, and with each path's licence obligations met

### Tools

* Open source: **ECL** 26.5.5 (LGPL-2.1 or later), for the desktop and cross-compiled for each phone; **LQML** (BSD Zero Clause), with **Qt** 6 (LGPL), including Qt for Android and Qt for iOS; **FiveAM** (BSD), for the core's tests, which also run on SBCL.
* Commercial: **LispWorks** 8.1, with **LispWorks for Android Runtime** and **LispWorks for iOS Runtime**.
* Each platform's own tools: the **Android SDK** and **NDK**, with **Android Studio**, a JDK and Gradle, on Linux, macOS or Windows; and **Xcode** on macOS, with an Apple developer account for running on a phone and publishing.

### Building It

#### Stage 1: The Core

* The ledger as plain Lisp: goods, prices, the mass budget and the profit at each stop, with no interface and no platform in it
* Storage behind a small protocol, with a file of readable Lisp data on the desktop, as in Chapter 3.4, so that each platform can supply its own location
* Tests on SBCL and on ECL, and what ECL does differently: compiling to C, and why that matters on a phone

#### Stage 2: LQML on the Desktop

* How LQML works: an ECL image inside a Qt application, QML for the interface, and Lisp functions that QML calls, and that call back into QML to set its properties
* The ledger's interface in QML: a list of goods, a form for a new one, and the mass budget, built on the desktop with Qt 6, and changed while it runs
* Working on a running app through LQML's Swank server

#### Stage 3: Android with LQML

* Cross-compiling ECL for Android with the NDK, and building the app with Qt for Android into an APK
* Running it on an emulator or a phone, and the ledger's data in Android's own storage for the app
* What's different on a phone: touch, the screen's size and density, and the app being stopped and started by the system

#### Stage 4: iOS with LQML

* Cross-compiling ECL for iOS, where everything is linked statically, and building the app with Qt for iOS and Xcode
* Running it on the iOS Simulator and on an iPhone, with the ledger's data in the app's Documents folder

#### Stage 5: LispWorks for Android Runtime

* The core delivered as a library with `deliver-to-android-project`, from LispWorks' ARM image, and the Android project that it goes into
* A native interface in Kotlin, calling the core through LispWorks' Java interface, and the core calling back
* The same ledger, with Android's own look and its own conventions

#### Stage 6: LispWorks for iOS Runtime

* The core delivered as an object file for an Xcode project, and the C functions that it exports
* A native interface in SwiftUI, calling the core through those C functions
* The same ledger, with iOS's own look and its own conventions

#### Stage 7: Publishing

* What each store needs: signing keys and certificates, icons and screenshots, an Android App Bundle for Google Play and an archive for App Store Connect, and a privacy description
* The licence obligations of each path: what the LGPL asks of an app that links ECL and Qt, statically on iOS, and what LispWorks' runtime licences allow
* Testing a release build on real phones before it goes to review

## Example Implementation 3.5.3

**The Stone Twins' Ledger**

* A walkthrough of the finished core and of each of the four apps, with the core unchanged in all of them
* A table of the two paths on the same app: what the interface is written in, how it looks on each platform, how the core is built and linked, the size of each app, the time to build, and the licences involved
* Suggestions for improving it: syncing the ledger between the twins' two phones, offline-first storage, localization, accessibility, and an Apple Watch or Wear OS companion

## Extra Credit Project 3.5.4

**A CLOG Interface on the Phone**

* A third interface for the same core: a CLOG interface, which drives a web page from Lisp over a WebSocket, as the notice board in Chapter 3.1 pushed its live updates, run on the phone inside LQML's web view and talking to the app's own ECL image, as LQML's CLOG demo does
* What changes when the interface is a web page on a phone, and when that's the better choice: one interface for the desktop, the web and both phones

<ul class="pager">
  <li class="previous"><a href="/book/3-04-04-terminal-interface/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-06-00-cli-deployment/">Next &raquo;</a><li>
</ul>
