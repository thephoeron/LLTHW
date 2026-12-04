<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Printing</li>
</ol>

## Exercise 1.2.8

# Printing

There are a lot of ways for a programmer to handle printing with Lisp, and the Standard defines all of them in terms of the `write` function.  You will rarely need to use `write` directly, but it is useful to know about in order to understand all the different ways you can print objects in Lisp, and where to print them to.

Since the `write` function is extremely powerful and general, it takes a *lot* of parameters.  Most of them are *keyword parameters*, however, so you can call the function without knowing or using all of them, and trust that the Standard has given them sensible defaults.

The simplest use of `write` is to call it with only one argument, what you want printed, according to the system defaults for printing that type of object.  But let's say you want to know how an integer is printed in hexadecimal, octal, or binary.  You can set the `:base` and `:radix` parameters to change the default behaviour.

### In the REPL

```lisp
(write "hello")

(write 10)

(write 'hello)

(write 10000 :base 16 :radix t)

(write 10000 :base 8 :radix t)

(write 10000 :base 2 :radix t)
```

### What You Should See

```lisp
* (write "hello")
"hello"
"hello"

* (write 10)
10
10

* (write 'hello)
HELLO
HELLO

* (write 10000 :base 16 :radix t)
#x2710
10000

* (write 10000 :base 8 :radix t)
#o23420
10000

* (write 10000 :base 2 :radix t)
#b10011100010000
10000
```

<div class="alert alert-info">
  <p>The <code>:radix</code> keyword parameter is a <em>generalized boolean</em>.  This means that any non-<code>NIL</code> value you pass to it counts as true, even if you don't supply <code>t</code> itself.  The only time it is treated as false is when you pass it <code>NIL</code>.</p>
</div>

Do you understand everything that's happening here?  Take a moment to review what you've typed, and what you've gotten back at the REPL.

With the first three examples, you probably noticed that you're getting back the same value twice.  The first is what `write` *printed*, to its default stream, `*standard-output*`; at the REPL, that's the same place the REPL prints return values, so the second is the REPL printing the value `write` *returned*.  You won't normally see this exact behaviour outside the REPL---in upcoming exercises, you'll learn more about streams and what you can do with them.

But notice how changing the defaults in the last three examples changed the way `write` *printed* the arguments, but didn't change the actual return value in any way, *i.e.*, the integer 10,000?  This is how `write` works.  First it prints the *object* you pass it, according to any changes you've made to the instructions for the Lisp printer using `write`'s keyword parameters, and then when it's done it *returns* the original object.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-07-strings-from-chars/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-09-more-printing/">Next &raquo;</a><li>
</ul>
