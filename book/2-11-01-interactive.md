<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Interactive Programming</li>
</ol>

## Exercise 2.11.1

# Interactive Programming


In most languages, a program is text, and running it is a separate event: you edit the files, compile them, run the result, watch it, stop it, and start again.  In Lisp, the program is also the running image, the collection of functions, classes and data in memory, which you met in Chapter 1.30.  The REPL is a conversation with that image, and every `defun` you type changes it, while it runs.  *Interactive programming* is the paradigm that makes this the normal way of working: you grow the program in small steps, try each one at once, and keep it running while you change it.

### In the REPL

```lisp
(defun mike-says (line)
  "Return LINE as Mike would say it."
  (format nil "Mike: ~A" line))

(defun answer (question)
  "Return Mike's answer to QUESTION."
  (mike-says (format nil "I have no answer to ~S yet." question)))

(answer "Is the catapult working?")

(defun mike-says (line)
  "Return LINE as Mike would say it, with one of his jokes."
  (format nil "Mike: ~A Ha, ha." line))

(answer "Is the catapult working?")

(fboundp 'mike-says)

(documentation 'mike-says 'function)
```

### What You Should See

```lisp
* (defun mike-says (line)
    "Return LINE as Mike would say it."
    (format nil "Mike: ~A" line))
MIKE-SAYS

* (defun answer (question)
    "Return Mike's answer to QUESTION."
    (mike-says (format nil "I have no answer to ~S yet." question)))
ANSWER

* (answer "Is the catapult working?")
"Mike: I have no answer to \"Is the catapult working?\" yet."

* (defun mike-says (line)
    "Return LINE as Mike would say it, with one of his jokes."
    (format nil "Mike: ~A Ha, ha." line))
MIKE-SAYS

* (answer "Is the catapult working?")
"Mike: I have no answer to \"Is the catapult working?\" yet. Ha, ha."

* (fboundp 'mike-says)
#<FUNCTION MIKE-SAYS>

* (documentation 'mike-says 'function)
"Return LINE as Mike would say it, with one of his jokes."
```

`answer` wasn't touched, but it gives a different answer after `mike-says` is redefined, because it calls `mike-says` by name, and the name now refers to the new function.  Nothing was recompiled except the function that changed, and nothing was stopped.  The image even keeps the new docstring, so the running program can tell you what each of its parts is for.

That's the core of the paradigm, and the rest of this chapter takes it further: into a program that's busy doing something else in a thread of its own, from Chapter 2.9; into classes whose instances already exist; into errors that a running program can wait out while you fix them; and into the places where a change doesn't take effect the way you'd expect.  Mannie, the computer technician of *The Moon Is a Harsh Mistress*, kept Mike, the Lunar Authority's computer, running while he worked on him; that's the standard to aim for.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-00-interactive/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-02-running/">Next &raquo;</a><li>
</ul>
