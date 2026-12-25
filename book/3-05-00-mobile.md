<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Native Mobile Applications</li>
</ol>

## Chapter 3.5

# Native Mobile Applications

> "Progress doesn't come from early risers---progress is made by lazy men looking for easier ways to do things."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

Mobile devices are ubiquitous---there are nearly 7 Billion mobile devices in use around the world [according to the ITU](http://www.itu.int/en/ITU-D/Statistics/Documents/facts/ICTFactsFigures2014-e.pdf), which is almost as many people as there are on the planet; thus, the importance of developing native applications to target mobile devices cannot be overstated.

But each mobile platform is bogged down by its own proprietary environment, toolchain, and methodology.  Maintaining separate codebases is expensive and time-consuming, and not feasible for many organizations---leaving many to develop cumbersome, neutered mobile web applications instead.  If only there was some way to target all platforms natively, with one code-base.  Oh wait, this is a book on Lisp, so *of course* there is!

The most popular library for native mobile development in Common Lisp is [MOCL](https://wukix.com/mocl)---it currently supports Android, iOS, and OS X native apps, and support for the Apple Watch is also expected soon. [LispWorks](http://www.lispworks.com/news/news31.html) has also begun to offer support for Android, and has a demo app available [on Google Play](https://play.google.com/store/apps/developer?id=LispWorks+Ltd&hl=en).  But there are also open-source alternatives: SBCL runs natively on Android and ARM processors, Clozure CL can target iOS, ECL compiles to C code which can run on either iOS or on Android with the NDK, and there is the new implementation of Common Lisp, Clasp, which targets LLVM to interoperate with C++.  In other words, you have choices.

That being said, mobile development is primarily a commercial endeavour, so in this chapter we will emphasize the commercial solutions to native mobile Common Lisp development, with MOCL and LispWorks.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter uses ECL for the open-source path, because LQML is built on ECL, and LispWorks for Mobile Runtime for the commercial path. The versions used are given in the Tools section.</p>
</div>

This chapter contains:

* Case Study 3.5.1: Lisp on the Phone
* Project 3.5.2: A Cross-Platform Mobile App, for iOS and Android
* Example Implementation 3.5.3

## Case Study 3.5.1

**Lisp on the Phone**

* The problem: one codebase for iOS and Android apps
* Open source: ECL with LQML (QML for Qt5 and Qt6)
* Commercial: LispWorks for Android Runtime and LispWorks for iOS Runtime, which build non-GUI libraries for native apps

## Project 3.5.2

**A Cross-Platform Mobile App, for iOS and Android**

### Requirements

* Business logic in Common Lisp
* Runs on Android and iOS
* Native or QML user interface

### Tools

* Open source: ECL, LQML, Qt
* Commercial: LispWorks with the Android and iOS runtimes
* Android SDK; Xcode on macOS for iOS

### Building It

#### Cross-Compiling ECL for Android and iOS

#### Getting Started with LQML

#### Android Development with LQML

#### iOS Development with LQML

#### LispWorks for Mobile Runtime: a Lisp Library in a Native App

## Example Implementation 3.5.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-04-00-gui/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-06-00-cli-deployment/">Next &raquo;</a><li>
</ul>
