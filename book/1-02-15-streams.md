<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Streams</li>
</ol>

## Exercise 1.2.15

# Streams

You've seen a little bit about streams already---just enough to print to `*standard-output*`.  But streams can do a lot more than that.  Streams are, simply put, the crux of I/O in Lisp.

Streams are objects, too, just like the character, string, integer, and pathname objects you've seen so far.  A stream can be designated just for input, just for output, or both.  Typically, streams accept only characters or bytes---so when you're printing a string to a stream, you are in fact *streaming* the sequence of characters that make up a string.

The idea of a stream is pretty simple to understand---if you've ever watched a video online, you know that the service streams the video to you, so that you can start watching before the whole file has downloaded to your computer.  Streams in Lisp are no different---you send data to a stream, and whoever is listening on that stream gets the data as it becomes available.

Between bytes and characters, you can send any data you want over a stream.  Lisp makes it a cinch to read and write data for I/O.

There are a few ways to make streams of your own.  The simplest are *string streams*, which read from or write to a string.  A stream that can do both, a *bi-directional stream*, can be made by combining an existing input stream and output stream, as the last example below does; you'll also meet files opened for both directions in the next exercise.  Try out the following code to get a feel for what streams do.

### In the REPL

```lisp
(make-string-input-stream "hello?")

(read (make-string-input-stream "hello!"))

(symbol-package (read (make-string-input-stream "hello!")))

(with-input-from-string (s "It's your twin brother!")
  (list (read s) (read s) (read s) (read s) (read s)))

(with-output-to-string (out)
  (with-input-from-string (in "\"Can I ask who's calling?\"")
    (let ((io (make-two-way-stream in out)))
      (format io "~A It's your twin brother!" (read io)))))
```

### What You Should See

```lisp
* (make-string-input-stream "hello?")
#<SB-IMPL::STRING-INPUT-STREAM {1201144163}>

* (read (make-string-input-stream "hello!"))
HELLO!

* (symbol-package (read (make-string-input-stream "hello!")))
#<PACKAGE "COMMON-LISP-USER">

* (with-input-from-string (s "It's your twin brother!")
    (list (read s) (read s) (read s) (read s) (read s)))
(IT 'S YOUR TWIN BROTHER!)

* (with-output-to-string (out)
    (with-input-from-string (in "\"Can I ask who's calling?\"")
      (let ((io (make-two-way-stream in out)))
        (format io "~A It's your twin brother!" (read io)))))
"Can I ask who's calling? It's your twin brother!"
```

Here you can see that it's pretty easy to create an input stream object from a string, but on its own all you get is the object itself returned, printed in an implementation-dependent way; the address at the end will be different for you.  What do you do with that?

The next example wraps the `make-string-input-stream` in a `read` form.  You haven't seen this before, but basically it's the entry point to the *Lisp reader*, which you've met in the context of printing.  Remember printing things *readably*?  Since the input you gave it doesn't have any double quotes around it, `read` thinks it's seeing a *symbol*, and that's what you get back: the symbol `HELLO!`.  It's an ordinary symbol, too, interned in the current package, as the third example shows---the reader treats text from a stream exactly as it treats what you type at the REPL.

You can see another side of this same point in the fourth example.  The `with-input-from-string` macro does a little bit more work for you than just creating an input stream---it also binds that stream to the local variable `s` for the body of the macro.  In this case, we `read` from the stream bound to `s` five times.  Since `read` treats the text as Lisp data, the first `read` returns the symbol `IT`, which ends at the single quote; the second sees the quote and returns the quoted symbol `'S`; and the rest return `YOUR`, `TWIN`, and `BROTHER!`.

Lastly, we create a bi-directional stream, writing to it and reading from it in a really silly way just because we can.  First, we create a string output stream and bind it to a local variable `out`.  Second, we create an input stream from the string `"\"Can I ask who's calling?\""` and bind it to a local variable `in`.  Third, we make a bi-directional stream from those bound to `in` and `out`, and bind it to the local variable `io`.  Fourth, we use the `format` function to print to the bi-directional stream, feeding the data read from its input side back out its output side.  All this is then returned as a string by the outermost macro, `with-output-to-string`.  Notice how this time you got the whole string?  That's because the input stream contained the string *readably*, with its double quotes, so `read` returned a string instead of a symbol.

In the next exercise, we'll look at creating, reading, and writing to streams for files on your computer.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-14-pathnames/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-16-file-streams/">Next &raquo;</a><li>
</ul>
