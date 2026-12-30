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

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

Mobile devices are ubiquitous, and for a lot of people, a phone is the only computer that they use; thus, the importance of developing native applications to target mobile devices cannot be overstated.

But each mobile platform is bogged down by its own proprietary environment, toolchain, and methodology.  Maintaining separate codebases is expensive and time-consuming, and not feasible for many organizations---leaving many to develop cumbersome, neutered mobile web applications instead.  If only there was some way to target all platforms natively, with one code-base.  Oh wait, this is a book on Lisp, so *of course* there is!

There are two ways to go about it, and this chapter covers both.  On the open-source side, you can cross-compile ECL for Android and iOS, and use LQML to write your whole application in Lisp, with a user interface in Qt's own language, QML.  On the commercial side, the LispWorks runtimes for Android and iOS build your Lisp code into a library with no interface of its own, which you call from a native application written with the platform's usual tools.

In this chapter, you'll write an application with all of its logic in Common Lisp, and run it on both platforms.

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
