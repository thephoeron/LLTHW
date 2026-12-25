<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Aspects Elsewhere</li>
</ol>

## Exercise 2.22.17

# Aspects Elsewhere


Aspect-oriented programming was named and developed at Xerox PARC in the 1990s, by a team led by Gregor Kiczales, one of the designers of the Metaobject Protocol, and the connection isn't an accident: the MOP's idea, that a program's own machinery can be opened up and specialized, is the idea that aspects package for programmers who don't want to write metaclasses.  The team's main product was AspectJ, an extension of Java, with *pointcut expressions* that pick out method calls, field accesses and object constructions by name patterns and types, *advice* that runs before, after or around them, and a compiler that *weaves* the advice into the program's bytecode.  AspectJ is still maintained, and its ideas went into Java frameworks, such as Spring's AOP, which weave proxies around objects at run time.

Emacs Lisp has had advice for decades: `defadvice` in older versions, and since Emacs 24.4 `advice-add`, which wraps any function, by name, with advice of several kinds, `:before`, `:after`, `:around`, `:override`, `:filter-args` and `:filter-return`.  It's how Emacs users customize built-in commands without changing their source, and it works because, in Emacs Lisp as in Common Lisp, a function's name is looked up each time it's called.  Python's decorators and JavaScript's proxies do some of the same, by wrapping, without pointcuts.

The ideas this chapter used each have a name in those systems.  The table below is a Lisp list, so it can be searched.

### In the REPL

```lisp
(defparameter *correspondences*
  '((advice ":before, :after and :around methods" "before, after and around advice" "advice-add")
    (join-point "a call to a generic function" "method calls, field access and construction" "a call to a named function")
    (pointcut "a predicate on generic functions" "a pointcut expression" "the function's name")
    (weaving "adding methods at run time" "compiling the advice into the bytecode" "wrapping the function's definition")
    (aspect "an aspect object, or a mixin" "an aspect declaration" "a package of advice"))
  "Each idea of aspect-oriented programming, and what it is in this chapter, in AspectJ, and in Emacs Lisp.")

(defun correspondence (idea)
  "Return what IDEA is in this chapter, in AspectJ and in Emacs Lisp, as a list of three descriptions."
  (rest (assoc idea *correspondences*)))

(correspondence 'weaving)

(mapcar #'first *correspondences*)

(correspondence 'pointcut)
```

### What You Should See

```lisp
* (defparameter *correspondences*
    '((advice ":before, :after and :around methods" "before, after and around advice" "advice-add")
      (join-point "a call to a generic function" "method calls, field access and construction" "a call to a named function")
      (pointcut "a predicate on generic functions" "a pointcut expression" "the function's name")
      (weaving "adding methods at run time" "compiling the advice into the bytecode" "wrapping the function's definition")
      (aspect "an aspect object, or a mixin" "an aspect declaration" "a package of advice"))
    "Each idea of aspect-oriented programming, and what it is in this chapter, in AspectJ, and in Emacs Lisp.")
*CORRESPONDENCES*

* (defun correspondence (idea)
    "Return what IDEA is in this chapter, in AspectJ and in Emacs Lisp, as a list of three descriptions."
    (rest (assoc idea *correspondences*)))
CORRESPONDENCE

* (correspondence 'weaving)
("adding methods at run time" "compiling the advice into the bytecode"
 "wrapping the function's definition")

* (mapcar #'first *correspondences*)
(ADVICE JOIN-POINT POINTCUT WEAVING ASPECT)

* (correspondence 'pointcut)
("a predicate on generic functions" "a pointcut expression"
 "the function's name")
```

Each idea maps onto the others: weaving, for instance, is adding methods while the program runs here, compiling advice into bytecode in AspectJ, and wrapping a function's definition in Emacs Lisp.  The pointcut is where the systems differ most: AspectJ has a language of its own for them, with wildcards and type patterns, Emacs Lisp advises one named function at a time, and this chapter's pointcuts are Lisp predicates, which can test anything the MOP can see.

What none of them avoids is the cost of the paradigm, which the next exercise measures, and its deeper difficulty: code that runs without appearing where it runs.  AspectJ's tools answer that by marking advised code in the editor; Lisp's answer is the REPL, where `generic-function-methods` shows every method woven into a generic function, at any moment.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-16-drill/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-18-costs/">Next &raquo;</a><li>
</ul>
