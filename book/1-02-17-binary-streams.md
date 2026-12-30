<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Binary Streams</li>
</ol>

## Exercise 1.2.17

# Binary Streams

You might find the subject of binary streams a little esoteric at such an early stage in your Lisp experience, but we'll only be touching on them lightly, just to show you that they're there.

Working with binary streams in general is very similar to working with file streams.  You open an input, output, or bi-directional file stream, and you simply specify that you're working with bytes, by giving an `:element-type` such as `(unsigned-byte 8)`: integers from 0 to 255, which is to say, 8-bit bytes.  In the last exercise, we didn't specify an element type, and thus used the default, a character stream.

### In the REPL

```lisp
(with-open-file (b "binary-twins.txt" :direction :output
                                      :element-type '(unsigned-byte 8)
                                      :if-exists :supersede)
  (write-byte 84 b)
  (write-byte 119 b)
  (write-byte 105 b)
  (write-byte 110 b)
  (write-byte 115 b))

(with-open-file (s "binary-twins.txt")
  (read-line s))
```

### What You Should See

```lisp
* (with-open-file (b "binary-twins.txt" :direction :output
                                        :element-type '(unsigned-byte 8)
                                        :if-exists :supersede)
    (write-byte 84 b)
    (write-byte 119 b)
    (write-byte 105 b)
    (write-byte 110 b)
    (write-byte 115 b))
115

* (with-open-file (s "binary-twins.txt")
    (read-line s))
"Twins"
T
```

Now go to the file `binary-twins.txt` on your computer, and open it in a text editor.  What do you see?  Is it what you expected, or a complete surprise?

If all went well, you should have a file that just contains the word "Twins", and that's what reading it back as text gives you, too.  Remember, everything in a computer is really stored and run in binary---everything else is just a representation for our benefit, to make working with computers easier and friendlier.  You won't normally want to read and write text files in binary, but for many other file formats and network protocols, this is the best way to work with them.

Setting the element type of the file stream to `(unsigned-byte 8)` is what allowed you to use `write-byte` on the stream.  Each byte is just an integer, and the integers you wrote happen to be the character codes of the letters in "Twins", so when the file is read back as text, those bytes spell out the word.  You could also have written the integers in hexadecimal, octal, or binary notation, as you saw in Exercise 1.2.8.  The second value from `read-line`, `T`, means the last line ended at the end of the file instead of with a newline, because you never wrote one.

### Extra Credit

Rewrite the first example three times, using a `do` loop like the one in the previous exercise, and a list of the numbers 84, 119, 105, 110, and 115; write these integers in hexadecimal, octal, and binary notation, respectively.

If you do it right, you should only have to call the `write-byte` function once in your `do` loop.

Also write the code to read the file back into Lisp as a string, and transform it into ALL-CAPS.  Hint: you can do this either with `format` or the function `string-upcase`.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-16-file-streams/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-18-prompting-users/">Next &raquo;</a><li>
</ul>
