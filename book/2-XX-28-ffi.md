<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.28 has been written as one file per exercise, starting at <code>2-28-00-ffi.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Extra Credit: Write a Foreign Function Interface</li>
</ol>


## Chapter 2.28 --- Extra Credit

# Write a Foreign Function Interface

> "Geniuses and supergeniuses always make their own rules... they do not accept the monkey customs of their lessers."
> <footer>Robert A. Heinlein, <em>Friday</em></footer>

<!-- To be verified by the author (2026-12-24): the existing epigraph, unchanged. -->

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  Replaced: the Oculus Rift SDK as the library to bind.  Meta moved its Oculus PC and Mobile SDKs to unsupported status on 2022-08-31, requiring OpenXR for new applications, and the PC SDK only ever ran on Windows, so a binding to it can't be built or tested here, and readers couldn't get the SDK to follow along.  The GNU Scientific Library takes its place: it's on every platform, its only Lisp binding, GSLL, fails to load against GSL 2.7 (Exercise 2.27.18), and it exercises everything an FFI needs: functions, status codes, an error handler, structures, arrays, callbacks and foreign variables.  SWIG is replaced by cffi-grovel, which ships with CFFI; generated bindings appear in Extra Credit.  The old introduction said this library would be used in Chapters 3.6 and 3.7, which are now about deployment and binary analysis, and Chapter 3.24's outline still says this chapter includes an Oculus Rift binding; both are left for the author.  This chapter is Extra Credit, and builds on Chapter 2.27.  Exercises 2.28.1 to 2.28.16 are regular within it; 2.28.17 and 2.28.18 are Extra Credit, and build only on this chapter. -->

Extending on Chapter 2.27, we will now write our own Foreign Function Interface using CFFI, for the GNU Scientific Library, GSL: a large C library of numerical routines, from special functions to integration, root-finding, statistics and linear algebra, available on every platform Lisp runs on.  Lisp already has a binding to it, GSLL, but as Exercise 2.27.18 found, it no longer loads against the current GSL---which is the best reason there is to write your own, and the situation you'll most often be in when you need one.  A library this size poses some interesting challenges that will hopefully prove more generally useful to you in your career as a Lisp Hacker: reading C headers and deciding what each declaration means in Lisp, grovelling constants and structure layouts out of the headers with the C compiler, so the binding never guesses; turning C's status codes and error handler into Lisp conditions; passing Lisp arrays to C without copying them; letting C call back into Lisp; and keeping C's memory under control.

By the end of the chapter you'll have a small binding of your own, as an ASDF system with tests, and a language for writing its calls: a `gsl-call` form that describes a call's arguments and results, checks the description at macroexpansion time, and turns GSL's status codes into conditions.

<div class="alert alert-info">
  <p><strong>Before you begin:</strong> This chapter builds on Chapter 2.27, <em>Foreign Libraries in Lisp</em>.  You'll need GSL and its headers installed, the <code>libgsl-dev</code> package on Debian and Ubuntu, <code>gsl</code> from Homebrew on macOS, or MSYS2's <code>mingw-w64-x86_64-gsl</code> on Windows, and a C compiler, which cffi-grovel uses to read the headers.</p>
</div>

This chapter will cover:

* Reading a C header, and choosing CFFI types for each declaration
* Loading a library that depends on another library
* Status codes, GSL's error handler, and Lisp conditions
* Grovelling constants, enumerations and structure layouts with cffi-grovel
* Packaging a binding as an ASDF system, and why reloading a library resets it
* Lisp arrays as C arrays, without copying
* BLAS, and matrices in row-major order
* Callbacks, and Lisp closures on the far side of C
* Foreign variables
* Foreign resources and `with-` macros
* A small DSL for GSL calls, checked at macroexpansion time
* Testing a binding against known values

## Exercise 2.28.1

**Your Own Binding**

Why you'd write one, and a first function from GSL.

## Exercise 2.28.2

**Reading a C Header**

From C's declarations to CFFI's types; a library that needs another.

## Exercise 2.28.3

**Status Codes**

GSL's `_e` functions, their results, and the error handler that aborts.

## Exercise 2.28.4

**Grovelling, and a System**

Constants and structures, read from the headers by the C compiler, in an ASDF system with a grovel file.

## Exercise 2.28.5

**Grovelling Enumerations**

GSL's error codes, as keywords.

## Exercise 2.28.6

**Errors as Conditions**

An error handler written in Lisp, and a condition for GSL's errors.

## Exercise 2.28.7

**Wrapping Special Functions**

A Lisp interface over the foreign one.

## Exercise 2.28.8

**Arrays Without Copying**

Specialized Lisp arrays passed to C as they are.

## Exercise 2.28.9

**BLAS**

Dot products and matrix products, in row-major order.

## Exercise 2.28.10

**Callbacks**

Integration, with the integrand written in Lisp.

## Exercise 2.28.11

**Closures and Foreign Variables**

Root-finding, with a Lisp closure on the far side of C, and GSL's solver types.

## Exercise 2.28.12

**Foreign Resources**

Workspaces and solvers that are freed however a form exits.

## Exercise 2.28.13

**A Language for GSL Calls**

The `gsl-call` form: arguments, results and status in one description.

## Exercise 2.28.14

**Checking at Macroexpansion Time**

Mistakes in a call's description, found before it runs.

## Exercise 2.28.15

**Testing the Binding**

FiveAM tests against known values.

## Exercise 2.28.16

**The Binding in Use**

A pendulum's period, by an elliptic integral and by integration.

## Extra Credit Exercise 2.28.17

**Structures by Value**

GSL's complex numbers, through cffi-libffi.

## Extra Credit Exercise 2.28.18

**Generating Bindings**

Reading prototypes out of a header with Lisp, C's case-sensitive names, and the tools that do it in earnest.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-18-elsewhere/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-29-packaging-libs/">Next &raquo;</a><li>
</ul>
