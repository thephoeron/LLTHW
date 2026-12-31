<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-05-00-mobile/">Native Mobile Applications</a></li>
  <li class="active">The Stone Twins' Ledger</li>
</ol>

## Example Implementation 3.5.3

# The Stone Twins' Ledger

<!-- The desktop figures in the table were measured on 2026-12-31, on Ubuntu 24.04 with ECL 26.5.5 and Qt 6.4.2; every figure for a phone is TODO(verify), since no app has been built for one yet. -->

The finished ledger is five programs around one library.  The core, `stone-ledger`, is three files of portable Common Lisp, with ten tests, and it's exactly the same in every one of them; nothing in it was changed after Stage 1.  Around it are:

* **The LQML app,** `~/lqml/examples/ledger`, which is the core, about a hundred lines of Lisp that connect it to QML, and under a hundred lines of QML.  The same files run on the desktop, with `lqml run.lisp` or as a program of their own, on Android and on iOS; the only line that's different on a phone is the one in `ledger-file` that chooses where the ledger goes.
* **The bridge,** `ledger-bridge`, about a hundred lines of Lisp that turn the core into functions of strings, for any native interface to call.  It's tested on the desktop, like the core.
* **The Android app,** a Kotlin project with one activity in Compose, about 130 lines, and LispWorks' library, delivered from the bridge.
* **The iOS app,** an Xcode project with about 130 lines of Swift, LispWorks' object file, delivered from the bridge, and about sixty lines of Lisp that make the bridge an Objective-C class.
* **The CLOG page,** from the Extra Credit Project, about eighty lines of Lisp, which runs in LQML's web view on a phone, and in any browser on the desktop.

There's one duplication that's worth noticing: the LQML app's `main.lisp` turns a form's text into numbers itself, as the bridge does, because the bridge came later.  In a real project, the LQML app would call the bridge too, and keep only the code that's about QML.

### The Two Paths, Compared

| | ECL and LQML | LispWorks runtimes |
|---|---|---|
| Interface written in | QML, once | Kotlin and Compose on Android; Swift and SwiftUI on iOS |
| How it looks | The same everywhere, drawn by Qt in its own styles | Each platform's own: Material Design on Android, UIKit's look on iOS |
| How the core is built | Compiled to C by ECL, then by the platform's C compiler, ahead of time | Compiled by LispWorks, and delivered as a library (Android) or an object file (iOS) |
| How it's linked | ECL and Qt as shared libraries on Android; everything statically on iOS | A shared library and a heap in the APK's assets on Android; an object file linked by Xcode on iOS |
| How the interface calls Lisp | `Lisp.call()` from QML, and `q>`, `q<`, `q!` and `qjs` back | `LispCalls.callObjectV` from Kotlin; Objective-C messages to a class implemented in Lisp, from Swift |
| Changing it while it runs | Yes, through Swank, and by reloading QML | Not in a delivered app; the iOS runtime has no compiler at all |
| Desktop program | 0.9 MB, with Qt's and ECL's shared libraries installed separately | None: the interfaces are mobile-only, and the core runs in LispWorks itself |
| Size on a phone | TODO(verify): with Qt's libraries, ECL and the app | TODO(verify): LispWorks' heap is typically 5 to 10 MB for each architecture, by its manual |
| Time to build | Under ten seconds for the desktop program from scratch, with an empty cache | TODO(verify) |
| Licences | ECL and Qt under the LGPL; LQML under BSD Zero Clause | LispWorks and each mobile runtime, commercial, with no royalties |
| Computer needed | Linux or macOS for Android; macOS for iOS | Linux or macOS for Android (ARM, or through QEMU); macOS for iOS |

The table makes the Case Study's choice concrete.  The LQML path is one language for the whole app and one interface for every platform, free, and changeable while it runs.  The LispWorks path is two interfaces, written in two other languages, in return for an app that's indistinguishable from any other on each platform, and for Lisp that slips into an existing Android or iOS project as a library.

### Suggestions for Improving It

* **Syncing between the twins' phones.**  Castor and Pollux each carry a phone, and they keep one ledger.  The core can already save and load a ledger; syncing it means a server that both phones reach, as in Chapter 3.1, or a file in a cloud folder that both can read, and a way of merging two ledgers that changed at once, which belongs in the core, with tests.
* **Offline-first storage.**  On a ship between Luna City and Mars, there's no network.  A phone app should treat the network as something that comes and goes: save every change locally, as the ledger does, and queue it to send when the network comes back.
* **SQLite instead of a file.**  A file of Lisp data is fine for a few dozen goods.  LQML's `qsqlite` example uses Qt's SQLite driver, and Chapter 2.13's persistence layer could be ported to it, behind the same two functions.
* **Localization.**  The core's messages are English sentences built with `format`.  LQML has `tr`, which uses Qt's translation tools, and Android and iOS have their own; the core could return a message key and its arguments, instead of a sentence, and let each interface translate it.
* **Accessibility.**  Each platform has a screen reader, TalkBack on Android and VoiceOver on iOS, which reads an interface aloud.  Compose and SwiftUI label their controls for it automatically, from their text; QML's items need an `Accessible.name` where their text isn't enough.
* **A companion for the wrist.**  A watch can show the mass budget at a glance.  Wear OS runs Android apps, and LQML has two Wear OS examples; an Apple Watch app is written in SwiftUI, and could use the same object file as the iPhone app, if LispWorks delivers for watchOS, which its manual doesn't say.

<ul class="pager">
  <li class="previous"><a href="/book/3-05-02-cross-platform-mobile-app/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-05-04-clog-on-the-phone/">Next &raquo;</a><li>
</ul>
