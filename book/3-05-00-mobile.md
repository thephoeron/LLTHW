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

<!-- Drafted by Claude (2026-12-31) from the outline approved in commit a319366.  Verified in the workspace on Ubuntu 24.04: the ledger's core and its tests on SBCL 2.7.0, with FiveAM from the 2026-12-26 Quicklisp dist, and on ECL 26.5.5, built from source; the LQML app on the desktop, with LQML at commit ed0d734 and Ubuntu's Qt 6.4.2, under Xvfb, both run with lqml and built as a program; the bridge for the LispWorks apps on SBCL; and the Extra Credit Project's CLOG page on SBCL with CLOG from Quicklisp, in Chrome, on the desktop.  Everything that needs Android, iOS, a Mac or the LispWorks mobile runtimes was written from the official documentation of each tool, and is marked TODO(verify) for the author, with the page that it follows.  Two changes from the outline: the iOS apps keep the ledger in Library (LQML's home directory there) and in Application Support (the SwiftUI app), not in Documents, which is for the user's own files; and the LispWorks iOS app calls the core through an Objective-C class implemented in Lisp, as LispWorks' iOS chapter and its Othello demo do, not through exported C functions.  Regular chapters it builds on: 1.12 and 2.29 (systems and packaging), 2.13 (persistence), 2.27 (foreign libraries), and Chapter 3.4; the Extra Credit Project also builds on Chapter 3.1. -->

<!-- Code examples take their names from The Rolling Stones (STYLE.md, Section 4): the app is the ledger of the Stone twins, Castor and Pollux, for the second-hand bicycles and other goods they carry from Luna City to Mars and the asteroids aboard the family's ship, the Rolling Stone.  To be verified by the author: the names, against the novel, and the kittens among the twins' goods. -->

Mobile devices are ubiquitous, and for a lot of people, a phone is the only computer that they use; thus, the importance of developing native applications to target mobile devices cannot be overstated.

But each mobile platform is bogged down by its own proprietary environment, toolchain, and methodology.  Maintaining separate codebases is expensive and time-consuming, and not feasible for many organizations---leaving many to develop cumbersome, neutered mobile web applications instead.  If only there was some way to target all platforms natively, with one code-base.  Oh wait, this is a book on Lisp, so *of course* there is!

There are two ways to go about it, and this chapter covers both.  On the open-source side, you can cross-compile ECL for Android and iOS, and use LQML to write your whole application in Lisp, with a user interface in Qt's own language, QML.  On the commercial side, the LispWorks runtimes for Android and iOS build your Lisp code into a library with no interface of its own, which you call from a native application written with the platform's usual tools.

In this chapter, you'll write the ledger that the Stone twins keep on their trading trip, with all of its logic in one portable core of Common Lisp, tested on your desktop first.  Then you'll put it on Android and iOS twice: once with ECL and LQML, with an interface in QML, and once as a LispWorks library inside a native app, with an interface written in each platform's own language.  Finally, you'll get it ready for each platform's store.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter uses ECL for the open-source path, because LQML is built on ECL, and LispWorks for Android Runtime and LispWorks for iOS Runtime for the commercial path. The versions used are given in the Project's Tools section.</p>
</div>

This chapter contains:

* Case Study: [Lisp on the Phone](/book/3-05-01-lisp-on-the-phone/)
* Project: [A Cross-Platform Mobile App, for iOS and Android](/book/3-05-02-cross-platform-mobile-app/)
* Example Implementation: [The Stone Twins' Ledger](/book/3-05-03-stone-twins-ledger/)
* Extra Credit Project: [A CLOG Interface on the Phone](/book/3-05-04-clog-on-the-phone/)

<ul class="pager">
  <li class="previous"><a href="/book/3-04-04-terminal-interface/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-05-01-lisp-on-the-phone/">Next &raquo;</a><li>
</ul>
